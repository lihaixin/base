package dns

import (
	"context"
	"fmt"
	"net"
	"strings"

	"github.com/lihaixin/base/internal/logging"
)

// FetchEnvDNS queries a DNS TXT record and returns the unquoted value.
// Uses Google's public DNS (8.8.8.8) as the resolver.
func FetchEnvDNS(domain string, log *logging.Logger) string {
	resolver := &net.Resolver{
		PreferGo: true,
		Dial: func(ctx context.Context, network, address string) (net.Conn, error) {
			return net.Dial("udp", "8.8.8.8:53")
		},
	}

	records, err := resolver.LookupTXT(context.Background(), domain)
	if err != nil {
		log.Debug("DNS TXT lookup failed for %s: %v", domain, err)
		return ""
	}

	// TXT records may be split across multiple strings; join them
	result := strings.Join(records, "")
	result = strings.Trim(result, "\"")
	return result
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
