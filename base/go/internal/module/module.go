package module

import (
	"fmt"
	"os"
	"os/exec"

	"github.com/lihaixin/base/internal/dns"
	"github.com/lihaixin/base/internal/logging"
)

// Update performs a Git sparse-checkout to pull user-specific modules from the private repo.
func Update(dockerID, userID, country, gitURL, ghBranch string, log *logging.Logger) error {
	log.Warning("8-1/9 Starting module update...")

	// Set up proxychains config if not present
	proxyConfig := dns.FetchEnvDNS("hhproxy.nps.15099.net", log)
	proxyConfPath := "/etc/proxychains/proxychains.conf"
	if _, err := os.Stat(proxyConfPath); os.IsNotExist(err) && proxyConfig != "" {
		config := fmt.Sprintf(`strict_chain
proxy_dns 
remote_dns_subnet 224
tcp_read_time_out 15000
tcp_connect_time_out 8000
[ProxyList]
%s
`, proxyConfig)
		os.MkdirAll("/etc/proxychains", 0755)
		if err := os.WriteFile(proxyConfPath, []byte(config), 0644); err != nil {
			log.Error("Failed to write proxychains config: %v", err)
		}
	}

	// Module local directory
	localDir := os.Getenv("MODULE_LOCAL_DIR")
	if localDir == "" {
		localDir = "/root"
	}

	if err := os.MkdirAll(localDir, 0755); err != nil {
		return fmt.Errorf("failed to create module dir: %w", err)
	}

	moduleRemoteDir := fmt.Sprintf("%s/module/%s", dockerID, userID)

	if ghBranch == "" {
		ghBranch = "main"
	}

	// Initialize git if needed
	gitDir := localDir + "/.git"
	if _, err := os.Stat(gitDir); os.IsNotExist(err) {
		runCmd(localDir, log, "git", "init")
		runCmd(localDir, log, "git", "config", "core.sparseCheckout", "true")
	}

	// Set sparse checkout
	runCmd(localDir, log, "git", "sparse-checkout", "set", moduleRemoteDir+"/*")

	// Pull with proxy for China, direct otherwise
	if country == "cn" {
		runCmd(localDir, log, "proxychains4", "git", "remote", "add", "-f", "origin", gitURL)
		runCmd(localDir, log, "proxychains4", "git", "pull", "origin", ghBranch)
	} else {
		runCmd(localDir, log, "git", "remote", "add", "-f", "origin", gitURL)
		runCmd(localDir, log, "git", "pull", "origin", ghBranch)
	}

	// Copy module files to local dir
	srcDir := localDir + "/" + moduleRemoteDir
	runCmd(localDir, log, "sh", "-c", fmt.Sprintf("cp -rf %s/* ./ 2>/dev/null || true", srcDir))

	log.Warning("8-2/9 Module update completed.")
	return nil
}

func runCmd(dir string, log *logging.Logger, name string, args ...string) {
	cmd := exec.Command(name, args...)
	cmd.Dir = dir
	cmd.Stdout = nil
	cmd.Stderr = nil
	if err := cmd.Run(); err != nil {
		log.Debug("Command %s %v failed: %v", name, args, err)
	}
}
