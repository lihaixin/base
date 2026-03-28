package dns

import (
	"context"
	"fmt"
	"net"
	"strings"
	"time"

	"github.com/lihaixin/base/internal/logging"
)

// FetchEnvDNS queries a DNS TXT record across multiple resolvers in parallel and returns the first success.
func FetchEnvDNS(domain string, log *logging.Logger) string {
	resolvers := []string{
		"223.5.5.5:53",    // AliDNS (Domestic)
		"119.29.29.29:53", // DNSPod (Domestic)
		"8.8.8.8:53",      // Google (International)
		"1.1.1.1:53",      // Cloudflare (International)
	}

	type result struct {
		records  []string
		err      error
		resolver string
	}

	ctx, cancel := context.WithTimeout(context.Background(), 10*time.Second)
	defer cancel()

	resChan := make(chan result, len(resolvers))

	for _, addr := range resolvers {
		go func(address string) {
			r := &net.Resolver{
				PreferGo: true,
				Dial: func(ctx context.Context, network, _ string) (net.Conn, error) {
					d := net.Dialer{Timeout: 3 * time.Second}
					return d.DialContext(ctx, "udp", address)
				},
			}
			records, err := r.LookupTXT(ctx, domain)
			resChan <- result{records: records, err: err, resolver: address}
		}(addr)
	}

	var lastErr error
	for i := 0; i < len(resolvers); i++ {
		select {
		case res := <-resChan:
			if res.err == nil && len(res.records) > 0 {
				log.Info("DNS lookup for %s succeeded via %s", domain, res.resolver)
				fullResult := strings.Join(res.records, "")
				return strings.Trim(fullResult, "\"")
			}
			if res.err != nil {
				lastErr = res.err
			}
		case <-ctx.Done():
			log.Debug("Parallel DNS lookup for %s timed out", domain)
			return ""
		}
	}

	log.Debug("All parallel DNS lookups failed for %s. Last error: %v", domain, lastErr)
	return ""
}

// ParseEnvFields splits a space-separated DNS TXT value into named fields.
// Returns the fields in order: NOTICE, SN, HELPQQ, GHPROXY, GHUSER, GHPASSWORD, GHREPO, GHBRANCH
type EnvFields struct {
	Notice     string
	SN         string
	HelpQQ     string
	GHProxy    string
	GHUser     string
	GHPassword string
	GHRepo     string
	GHBranch   string
}

// ParseEnvFields parses the DNS TXT value into structured fields.
func ParseEnvFields(data string) *EnvFields {
	fields := strings.Fields(data)
	env := &EnvFields{}
	if len(fields) > 0 {
		env.Notice = fields[0]
	}
	if len(fields) > 1 {
		env.SN = fields[1]
	}
	if len(fields) > 2 {
		env.HelpQQ = fields[2]
	}
	if len(fields) > 3 {
		env.GHProxy = fields[3]
	}
	if len(fields) > 4 {
		env.GHUser = fields[4]
	}
	if len(fields) > 5 {
		env.GHPassword = fields[5]
	}
	if len(fields) > 6 {
		env.GHRepo = fields[6]
	}
	if len(fields) > 7 {
		env.GHBranch = fields[7]
	}
	return env
}

// GitURL constructs the authenticated Git URL from environment fields.
func (e *EnvFields) GitURL() string {
	if e.GHUser == "" || e.GHRepo == "" {
		return ""
	}
	return fmt.Sprintf("https://%s:%s@github.com/%s/%s.git", e.GHUser, e.GHPassword, e.GHUser, e.GHRepo)
}

// NPSFields holds the NPS server configuration from DNS.
type NPSFields struct {
	HelpDomain string
	BridgePort string
	Mode       string
	PublicVKey string
}

// ParseNPSFields parses the NPS DNS TXT value.
func ParseNPSFields(data string) *NPSFields {
	fields := strings.Fields(data)
	nps := &NPSFields{}
	if len(fields) > 0 {
		nps.HelpDomain = fields[0]
	}
	if len(fields) > 1 {
		nps.BridgePort = fields[1]
	}
	if len(fields) > 2 {
		nps.Mode = fields[2]
	}
	if len(fields) > 3 {
		nps.PublicVKey = fields[3]
	}
	return nps
}
