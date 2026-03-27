package license

import (
	"testing"
	"time"
)

func TestParse_ValidNO(t *testing.T) {
	// NO: 0001202603041231110
	// UserID=0001, Expire=2026-03-04, DeviceAuthID=123, Device=1, NPS=1, TTY=1, Checksum=0
	lic, err := Parse("0001202603041231110")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if lic.UserID != "0001" {
		t.Errorf("UserID: got %q, want %q", lic.UserID, "0001")
	}
	expectedDate := time.Date(2026, 3, 4, 0, 0, 0, 0, time.UTC)
	if !lic.ExpireDate.Equal(expectedDate) {
		t.Errorf("ExpireDate: got %v, want %v", lic.ExpireDate, expectedDate)
	}
	if lic.DeviceAuthID != 123 {
		t.Errorf("DeviceAuthID: got %d, want %d", lic.DeviceAuthID, 123)
	}
	if !lic.DeviceFlag {
		t.Error("DeviceFlag: expected true")
	}
	if !lic.NPSFlag {
		t.Error("NPSFlag: expected true")
	}
	if !lic.TTYFlag {
		t.Error("TTYFlag: expected true")
	}
}

func TestParse_AllFlagsOff(t *testing.T) {
	// 000120260304123000X where X=checksum
	partial := "000120260304123000"
	no, err := GenerateNO(partial)
	if err != nil {
		t.Fatalf("GenerateNO error: %v", err)
	}
	lic, err := Parse(no)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if lic.DeviceFlag {
		t.Error("DeviceFlag: expected false")
	}
	if lic.NPSFlag {
		t.Error("NPSFlag: expected false")
	}
	if lic.TTYFlag {
		t.Error("TTYFlag: expected false")
	}
}

func TestParse_InvalidLength(t *testing.T) {
	_, err := Parse("12345")
	if err == nil {
		t.Error("expected error for short NO")
	}
}

func TestParse_NonDigits(t *testing.T) {
	_, err := Parse("000120260304123111a")
	if err == nil {
		t.Error("expected error for non-digit character")
	}
}

func TestParse_ChecksumMismatch(t *testing.T) {
	// Valid NO is 0001202603041231110, change last digit
	_, err := Parse("0001202603041231115")
	if err == nil {
		t.Error("expected checksum mismatch error")
	}
}

func TestParse_AllZeros(t *testing.T) {
	// 000000000000000000 → mod 9 = 0 → NO = 0000000000000000000
	no := "0000000000000000000"
	lic, err := Parse(no)
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if lic.UserID != "0000" {
		t.Errorf("UserID: got %q, want %q", lic.UserID, "0000")
	}
	if lic.DeviceAuthID != 0 {
		t.Errorf("DeviceAuthID: got %d, want 0", lic.DeviceAuthID)
	}
}

func TestIsExpired(t *testing.T) {
	// Past date
	past := &License{ExpireDate: time.Date(2020, 1, 1, 0, 0, 0, 0, time.UTC)}
	if !past.IsExpired() {
		t.Error("expected past date to be expired")
	}

	// Far future date
	future := &License{ExpireDate: time.Date(2099, 12, 31, 0, 0, 0, 0, time.UTC)}
	if future.IsExpired() {
		t.Error("expected future date to not be expired")
	}
}

func TestGenerateChecksum(t *testing.T) {
	tests := []struct {
		partial  string
		expected int
	}{
		{"000120260304123111", 0}, // sum of digits = 27, 27%9 = 0
		{"000000000000000000", 0}, // all zeros
	}
	for _, tt := range tests {
		cs, err := GenerateChecksum(tt.partial)
		if err != nil {
			t.Fatalf("GenerateChecksum(%q) error: %v", tt.partial, err)
		}
		if cs != tt.expected {
			t.Errorf("GenerateChecksum(%q): got %d, want %d", tt.partial, cs, tt.expected)
		}
	}
}

func TestGenerateNO(t *testing.T) {
	no, err := GenerateNO("000120260304123111")
	if err != nil {
		t.Fatalf("unexpected error: %v", err)
	}
	if no != "0001202603041231110" {
		t.Errorf("GenerateNO: got %q, want %q", no, "0001202603041231110")
	}

	// Round-trip: generate then parse
	lic, err := Parse(no)
	if err != nil {
		t.Fatalf("Parse failed after GenerateNO: %v", err)
	}
	if lic.UserID != "0001" {
		t.Errorf("round-trip UserID: got %q, want %q", lic.UserID, "0001")
	}
}

func TestGenerateChecksum_InvalidInput(t *testing.T) {
	_, err := GenerateChecksum("12345")
	if err == nil {
		t.Error("expected error for short input")
	}
	_, err = GenerateChecksum("00012026030412311a")
	if err == nil {
		t.Error("expected error for non-digit input")
	}
}
