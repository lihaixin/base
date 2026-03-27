package network

import (
	"fmt"
	"io"
	"math"
	"net/http"
	"os/exec"
	"strings"
	"time"

	"github.com/lihaixin/base/internal/logging"
)

const (
	maxRetries     = 3
	initialBackoff = 2 * time.Second
)

// GetWANIP retrieves the public IP address with retry and exponential backoff.
func GetWANIP(log *logging.Logger) (string, error) {
	urls := []string{
		"https://ipinfo.io/ip",
		"https://api.ipify.org",
		"https://icanhazip.com",
	}

	var lastErr error
	for attempt := 0; attempt < maxRetries; attempt++ {
		if attempt > 0 {
			backoff := time.Duration(math.Pow(2, float64(attempt-1))) * initialBackoff
			log.Warning("WAN IP fetch attempt %d/%d failed, retrying in %v...", attempt, maxRetries, backoff)
			time.Sleep(backoff)
		}

		for _, url := range urls {
			ip, err := fetchURL(url, 5*time.Second)
			if err != nil {
				lastErr = err
				log.Debug("Failed to get WAN IP from %s: %v", url, err)
				continue
			}
			ip = strings.TrimSpace(ip)
			if ip != "" {
				log.Info("WAN IP: %s", ip)
				return ip, nil
			}
		}
	}
	return "", fmt.Errorf("failed to get WAN IP after %d attempts: %w", maxRetries, lastErr)
}

// GetCountry retrieves the country code for the current IP.
func GetCountry(log *logging.Logger) string {
	urls := []string{
		"https://ipinfo.io/country",
		"https://ipapi.co/country",
	}

	for _, url := range urls {
		country, err := fetchURL(url, 5*time.Second)
		if err != nil {
			log.Debug("Failed to get country from %s: %v", url, err)
			continue
		}
		country = strings.TrimSpace(strings.ToLower(country))
		if country != "" {
			return country
		}
	}
	return "unknown"
}

// GetGatewayMAC retrieves the last byte (decimal) of the gateway's MAC address.
func GetGatewayMAC(log *logging.Logger) (string, error) {
	// Get default gateway IP
	out, err := exec.Command("ip", "route", "show", "default").Output()
	if err != nil {
		return "", fmt.Errorf("failed to get default route: %w", err)
	}

	lines := strings.Split(string(out), "\n")
	var gatewayIP string
	for _, line := range lines {
		fields := strings.Fields(line)
		for i, f := range fields {
			if f == "via" && i+1 < len(fields) {
				gatewayIP = fields[i+1]
				break
			}
		}
		if gatewayIP != "" {
			break
		}
	}
	if gatewayIP == "" {
		return "", fmt.Errorf("no default gateway found")
	}

	// Ping gateway to populate ARP table
	exec.Command("ping", "-c", "1", gatewayIP).Run()

	// Get MAC from ARP table
	arpOut, err := exec.Command("ip", "neigh", "show").Output()
	if err != nil {
		return "", fmt.Errorf("failed to get ARP table: %w", err)
	}

	for _, line := range strings.Split(string(arpOut), "\n") {
		if strings.HasPrefix(line, gatewayIP+" ") {
			fields := strings.Fields(line)
			if len(fields) >= 5 {
				mac := fields[4]
				parts := strings.Split(mac, ":")
				if len(parts) >= 6 {
					lastHex := strings.ToUpper(parts[5])
					// Convert hex to decimal
					var decimal int
					fmt.Sscanf(lastHex, "%X", &decimal)
					return fmt.Sprintf("%d", decimal), nil
				}
			}
		}
	}
	return "", fmt.Errorf("MAC address not found for gateway %s", gatewayIP)
}

// DeviceAuth checks if the WAN IP last octet or gateway MAC decimal matches the device auth ID.
func DeviceAuth(deviceAuthID int, log *logging.Logger) error {
	wanIP, err := GetWANIP(log)
	if err != nil {
		return fmt.Errorf("device auth failed: %w", err)
	}

	// Check WAN IP last octet
	parts := strings.Split(wanIP, ".")
	if len(parts) == 4 {
		var lastOctet int
		fmt.Sscanf(parts[3], "%d", &lastOctet)
		if lastOctet == deviceAuthID {
			log.Info("Device authorized by WAN IP last octet (%d)", lastOctet)
			return nil
		}
	}

	// Check gateway MAC decimal
	decimal, err := GetGatewayMAC(log)
	if err == nil {
		var decVal int
		fmt.Sscanf(decimal, "%d", &decVal)
		if decVal == deviceAuthID {
			log.Info("Device authorized by gateway MAC decimal (%d)", decVal)
			return nil
		}
	}

	return fmt.Errorf("device authorization failed: neither WAN IP last octet nor MAC decimal matches %d", deviceAuthID)
}

func fetchURL(url string, timeout time.Duration) (string, error) {
	client := &http.Client{Timeout: timeout}
	resp, err := client.Get(url)
	if err != nil {
		return "", err
	}
	defer resp.Body.Close()

	body, err := io.ReadAll(resp.Body)
	if err != nil {
		return "", err
	}
	return string(body), nil
}
