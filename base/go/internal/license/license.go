package license

import (
	"fmt"
	"math/big"
	"strings"
	"time"
)

// License represents the parsed fields from a 19-digit authorization code (NO).
type License struct {
	Raw          string // original 19-digit NO
	UserID       string // positions 1-4
	ExpireDate   time.Time
	DeviceAuthID int    // positions 13-15 (leading zeros stripped)
	DeviceFlag   bool   // position 16: '1' = enabled
	NPSFlag      bool   // position 17: '1' = enabled
	TTYFlag      bool   // position 18: '1' = enabled
}

// Parse validates and parses a 19-digit authorization code.
func Parse(no string) (*License, error) {
	if len(no) != 19 {
		return nil, fmt.Errorf("NO must be 19 digits, got %d characters", len(no))
	}

	// Verify all characters are digits
	for _, c := range no {
		if c < '0' || c > '9' {
			return nil, fmt.Errorf("NO must contain only digits, found '%c'", c)
		}
	}

	// Checksum verification: last digit == first 18 digits mod 9
	checksumDigit := int(no[18] - '0')
	partial := no[:18]

	// Use big.Int for the mod operation to avoid overflow on 18-digit numbers
	n := new(big.Int)
	n.SetString(strings.TrimLeft(partial, "0"), 10)
	mod := new(big.Int)
	mod.Mod(n, big.NewInt(9))
	calculated := int(mod.Int64())

	if calculated != checksumDigit {
		return nil, fmt.Errorf("checksum mismatch: calculated %d, expected %d", calculated, checksumDigit)
	}

	// Parse date
	year := partial[4:8]
	month := partial[8:10]
	day := partial[10:12]
	var expDate time.Time
	if year != "0000" || month != "00" || day != "00" {
		dateStr := fmt.Sprintf("%s-%s-%s", year, month, day)
		var err error
		expDate, err = time.Parse("2006-01-02", dateStr)
		if err != nil {
			return nil, fmt.Errorf("invalid date in NO: %s", dateStr)
		}
	}

	// Parse device auth ID (strip leading zeros)
	deviceAuthStr := strings.TrimLeft(partial[12:15], "0")
	deviceAuthID := 0
	if deviceAuthStr != "" {
		for _, c := range deviceAuthStr {
			deviceAuthID = deviceAuthID*10 + int(c-'0')
		}
	}

	return &License{
		Raw:          no,
		UserID:       partial[0:4],
		ExpireDate:   expDate,
		DeviceAuthID: deviceAuthID,
		DeviceFlag:   partial[15] == '1',
		NPSFlag:      partial[16] == '1',
		TTYFlag:      partial[17] == '1',
	}, nil
}

// IsExpired returns true if the license has expired.
func (l *License) IsExpired() bool {
	now := time.Now()
	// Compare date only (not time)
	today := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC)
	expire := time.Date(l.ExpireDate.Year(), l.ExpireDate.Month(), l.ExpireDate.Day(), 0, 0, 0, 0, time.UTC)
	return today.After(expire)
}

// GenerateChecksum calculates the checksum digit for an 18-digit partial NO.
func GenerateChecksum(partial string) (int, error) {
	if len(partial) != 18 {
		return 0, fmt.Errorf("partial NO must be 18 digits, got %d", len(partial))
	}
	for _, c := range partial {
		if c < '0' || c > '9' {
			return 0, fmt.Errorf("partial NO must contain only digits")
		}
	}

	trimmed := strings.TrimLeft(partial, "0")
	if trimmed == "" {
		return 0, nil // all zeros → 0 mod 9 = 0
	}

	n := new(big.Int)
	n.SetString(trimmed, 10)
	mod := new(big.Int)
	mod.Mod(n, big.NewInt(9))
	return int(mod.Int64()), nil
}

// GenerateNO creates a full 19-digit NO from an 18-digit partial.
func GenerateNO(partial string) (string, error) {
	checksum, err := GenerateChecksum(partial)
	if err != nil {
		return "", err
	}
	return fmt.Sprintf("%s%d", partial, checksum), nil
}
