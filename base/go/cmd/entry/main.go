package main

import (
	"crypto/rand"
	"fmt"
	"os"
	"os/exec"
	"strconv"
	"strings"

	"github.com/lihaixin/base/internal/dns"
	"github.com/lihaixin/base/internal/license"
	"github.com/lihaixin/base/internal/logging"
	"github.com/lihaixin/base/internal/module"
	"github.com/lihaixin/base/internal/network"
	"github.com/lihaixin/base/internal/nps"
)

func main() {
	log := logging.New()
	os.Setenv("TERM", "xterm-256color")

	// Kill old processes
	exec.Command("pkill", "-9", "ibus-init").Run()
	exec.Command("pkill", "-9", "ntp").Run()

	// ======= Step 1: Environment Variables =======
	log.Critical(" Preparing to BOOT online ENV SERVER")
	dockerID := envDefault("DOCKER_ID", "base")
	log.Warning("1-1/9 Preparing to get container environment variables")

	dockerIDEnv := dns.FetchEnvDNS(dockerID+".nps.15099.net", log)
	if dockerIDEnv == "" {
		dockerIDEnv = dns.FetchEnvDNS("base.nps.15099.net", log)
	}

	var envFields *dns.EnvFields
	var gitURL string
	if dockerIDEnv != "" {
		envFields = dns.ParseEnvFields(dockerIDEnv)
		writeFile("/tmp/npsnotice", envFields.Notice)
		writeFile("/etc/helpqq", envFields.HelpQQ)
		gitURL = envFields.GitURL()
		log.Warning("1-2/9 Successfully fetched environment variables for %s", dockerID)
	} else {
		log.Error("Failed to fetch environment variables from DNS.")
		envFields = &dns.EnvFields{}
	}

	// ======= Step 2: NO / Git Variables =======
	log.Warning("2-1/9 Preparing to get %s container's GIT variables", dockerID)
	no := os.Getenv("NO")
	if no == "" {
		no = envFields.SN
	}

	// Extract UserID for DNS override lookup
	if len(no) >= 4 {
		userID := no[:4]
		writeFile("/etc/userid", userID)
		userIDEnv := dns.FetchEnvDNS(userID+".nps.15099.net", log)
		if userIDEnv != "" {
			no = userIDEnv
			log.Warning("NO updated from DNS: %s", no)
		}
	}
	os.Setenv("NO", no)
	log.Warning("2-2/9 Success get %s container's GIT variables", dockerID)

	// ======= Step 3: Geographic Location =======
	log.Warning("3-1/9 Preparing to get the container's geographic location variables.")
	country := getOrCreateCountry(log)
	log.Warning("3-2/9 Success get the container's geographic location variables.")

	// ======= Step 4: License Validation =======
	log.Critical(" Preparing to BOOT docker NO SERVER")
	lic, err := license.Parse(no)
	if err != nil {
		log.Error("Error: %v (NO=%s)", err, no)
		os.Exit(1)
	}
	log.Error("License NO is valid: %s", no)
	log.Error("User ID: %s | Expiry: %s | Device Auth ID: %d",
		lic.UserID, lic.ExpireDate.Format("2006-01-02"), lic.DeviceAuthID)

	writeFile("/etc/userid", lic.UserID)
	writeFile("/etc/device_flag", boolToStr(lic.DeviceFlag))
	writeFile("/etc/tty", boolToStr(lic.TTYFlag))
	writeFile("/etc/device_auth_id", strconv.Itoa(lic.DeviceAuthID))
	writeFile("/etc/expire_date", lic.ExpireDate.Format("2006-01-02"))

	os.Setenv("USER_ID", lic.UserID)
	os.Setenv("DEVICE_AUTH_ID", strconv.Itoa(lic.DeviceAuthID))
	os.Setenv("EXPIRE_DATE", lic.ExpireDate.Format("2006-01-02"))

	persistEnv("/etc/envfile")
	persistEnv("/etc/envfile.base")

	// ======= Step 5: Container ID =======
	log.Warning("5-1/9 Preparing to generating the container ID variable.")
	hostID, dockerFullID := getOrCreateContainerID(dockerID, country, lic.UserID, log)
	log.Warning("5-2/9 Success generating the container ID variable.")

	// ======= Step 6: Device Authorization =======
	log.Critical(" Preparing to BOOT Device auth")
	if lic.DeviceFlag {
		if err := network.DeviceAuth(lic.DeviceAuthID, log); err != nil {
			log.Error("Device authorization failed!")
			os.Exit(1)
		}
		writeFile("/etc/device_auth_status", "1")
	} else {
		writeFile("/etc/device_auth_status", "0")
	}

	// ======= Step 7: TTY/VIP Logic =======
	if lic.TTYFlag {
		addVIPQQ(lic.UserID, log)
	} else {
		os.Remove("/etc/tty")
	}

	// ======= Step 8: Expiry Check =======
	if lic.IsExpired() {
		log.Error("Error: License NO has EXPIRED (%s).", lic.ExpireDate.Format("2006-01-02"))
		os.Exit(1)
	}

	// ======= Step 9: NPS =======
	if lic.NPSFlag {
		if err := nps.Start(country, hostID, dockerFullID, log); err != nil {
			log.Error("NPS start failed: %v", err)
		}
	}

	// ======= Step 10: Module Update =======
	if os.Getenv("UPDATE") == "1" && gitURL != "" {
		ghBranch := envFields.GHBranch
		if err := module.Update(dockerID, lic.UserID, country, gitURL, ghBranch, log); err != nil {
			log.Error("Module update failed: %v", err)
		}
	}

	// ======= Cleanup =======
	// Unset sensitive variables
	for _, key := range []string{"GIT_URL", "GHPROXY", "GHUSER", "GHPASSWORD", "GHREPO", "GHBRANCH"} {
		os.Unsetenv(key)
	}

	// Persist environment
	persistEnv("/etc/envfile")
	persistEnv("/etc/envfile.base")
	log.Critical("entry process finished successfully")
}

// ======= Helper Functions =======

func envDefault(key, defaultVal string) string {
	if v := os.Getenv(key); v != "" {
		return v
	}
	return defaultVal
}

func writeFile(path, content string) {
	os.WriteFile(path, []byte(content), 0644)
}

func boolToStr(b bool) string {
	if b {
		return "1"
	}
	return "0"
}

func getOrCreateCountry(log *logging.Logger) string {
	if data, err := os.ReadFile("/etc/country"); err == nil {
		return strings.TrimSpace(string(data))
	}
	country := os.Getenv("COUNTRY")
	if country == "" {
		country = network.GetCountry(log)
	}
	writeFile("/etc/country", country)
	os.Setenv("COUNTRY", country)
	return country
}

func getOrCreateContainerID(dockerID, country, userID string, log *logging.Logger) (string, string) {
	if data, err := os.ReadFile("/etc/hostid"); err == nil {
		hostID := strings.TrimSpace(string(data))
		dockerFullID := ""
		if data2, err := os.ReadFile("/etc/dockerid"); err == nil {
			dockerFullID = strings.TrimSpace(string(data2))
		}
		return hostID, dockerFullID
	}

	// Get gateway MAC decimal
	decimal, err := network.GetGatewayMAC(log)
	if err != nil {
		log.Debug("Could not get gateway MAC: %v", err)
		decimal = "0"
	}
	writeFile("/etc/decimal", decimal)

	// Generate host ID (UUID first 8 chars)
	hostID := generateShortUUID()
	writeFile("/etc/hostid", hostID)

	// Set root password to hostID
	cmd := exec.Command("chpasswd")
	cmd.Stdin = strings.NewReader(fmt.Sprintf("root:%s", hostID))
	cmd.Run()

	// Build full container ID
	hostname, _ := os.Hostname()
	dockerFullID := fmt.Sprintf("%s-%s-%s-%s-%s-%s", dockerID, country, userID, hostID, hostname, decimal)
	writeFile("/etc/dockerid", dockerFullID)

	return hostID, dockerFullID
}

func generateShortUUID() string {
	b := make([]byte, 4)
	rand.Read(b)
	return fmt.Sprintf("%x", b)
}

func addVIPQQ(userID string, log *logging.Logger) {
	hostIDBytes, err := os.ReadFile("/etc/hostid")
	if err != nil {
		return
	}
	hostID := strings.TrimSpace(string(hostIDBytes))

	// Extract digits from hostID
	var digits []byte
	for _, c := range []byte(hostID) {
		if c >= '0' && c <= '9' {
			digits = append(digits, c)
		}
	}

	combined := string(digits) + userID
	if len(combined) > 6 {
		combined = combined[:6]
	}

	writeFile("/tmp/auto_qq.txt", combined)
	log.Warning("9-1/9 Success set vipqq.")
}

func persistEnv(path string) {
	var lines []string
	for _, env := range os.Environ() {
		lines = append(lines, env)
	}
	content := strings.Join(lines, "\n") + "\n"
	os.WriteFile(path, []byte(content), 0644)
}
