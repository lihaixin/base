package nps

import (
	"fmt"
	"net"
	"os"
	"os/exec"
	"strings"
	"syscall"
	"time"

	"github.com/lihaixin/base/internal/dns"
	"github.com/lihaixin/base/internal/logging"
)

// Start launches the ttyd web terminal and NPS client.
func Start(country, hostID, dockerFullID string, log *logging.Logger) error {
	// Fetch NPS config from DNS
	npsTxt := dns.FetchEnvDNS("npstxt.nps.15099.net", log)
	if npsTxt == "" {
		log.Error("NPS error: failed to fetch config from DNS (npstxt.nps.15099.net)")
		return fmt.Errorf("failed to fetch NPS configuration from DNS")
	}
	npsFields := dns.ParseNPSFields(npsTxt)

	// Start ttyd (symlinked as ibus-init in /usr/sbin/)
	log.Warning("7-1/9 Starting ttyd web terminal...")
	ttydLog, _ := os.OpenFile("/tmp/ttyd.log", os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0644)
	ttydCmd := exec.Command("/usr/sbin/ibus-init", "-p", "0", "login")
	ttydCmd.Stdout = ttydLog
	ttydCmd.Stderr = ttydLog
	ttydCmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := ttydCmd.Start(); err != nil {
		log.Error("NPS error: failed to start ttyd: %v", err)
		return fmt.Errorf("failed to start ttyd: %w", err)
	}

	// Wait for ttyd to start listening
	time.Sleep(2 * time.Second)

	// Find ttyd port
	ttydPort, err := findListeningPort("ibus-init")
	if err != nil {
		log.Warning("Could not detect ttyd port: %v", err)
		ttydPort = "7681" // default ttyd port
	}
	log.Warning("7-2/9 ttyd listening on port %s", ttydPort)

	// Generate NPS config
	if err := os.MkdirAll("/usr/sbin/conf", 0755); err != nil {
		return fmt.Errorf("failed to create NPS config dir: %w", err)
	}

	if country == "" {
		country = "us"
	}

	config := fmt.Sprintf(`[common]
server_addr=%s.%s:%s
conn_type=%s
vkey=%s
auto_reconnection=true
remark=%s
username=000S5
password=000S5
[ttyd]
host=%s_%s.%s
target_addr=127.0.0.1:%s
`, country, npsFields.HelpDomain, npsFields.BridgePort,
		npsFields.Mode, npsFields.PublicVKey,
		dockerFullID,
		hostID, country, npsFields.HelpDomain,
		ttydPort)

	if err := os.WriteFile("/usr/sbin/conf/npc.conf", []byte(config), 0644); err != nil {
		log.Error("NPS error: failed to write config file: %v", err)
		return fmt.Errorf("failed to write NPS config: %w", err)
	}
	log.Warning("7-3/9 NPS config written.")

	// Start NPS client (ntp is symlink to npc)
	npcLog, _ := os.OpenFile("/tmp/npc.log", os.O_CREATE|os.O_WRONLY|os.O_APPEND, 0644)
	npcCmd := exec.Command("/usr/sbin/ntp")
	npcCmd.Dir = "/usr/sbin"
	npcCmd.Stdout = npcLog
	npcCmd.Stderr = npcLog
	npcCmd.SysProcAttr = &syscall.SysProcAttr{Setsid: true}
	if err := npcCmd.Start(); err != nil {
		log.Error("NPS error: failed to start NPS client (npc): %v", err)
		return fmt.Errorf("failed to start NPS client: %w", err)
	}

	log.Warning("7-4/9 NPS server booted successfully.")
	return nil
}

// findListeningPort finds the port a process is listening on via netstat.
func findListeningPort(processName string) (string, error) {
	out, err := exec.Command("netstat", "-atunlp").Output()
	if err != nil {
		return "", err
	}

	for _, line := range strings.Split(string(out), "\n") {
		if strings.Contains(line, processName) {
			fields := strings.Fields(line)
			if len(fields) >= 4 {
				addr := fields[3]
				_, port, err := net.SplitHostPort(addr)
				if err != nil {
					// Try extracting last part after ':'
					parts := strings.Split(addr, ":")
					if len(parts) > 0 {
						return parts[len(parts)-1], nil
					}
					continue
				}
				return port, nil
			}
		}
	}
	return "", fmt.Errorf("no listening port found for %s", processName)
}
