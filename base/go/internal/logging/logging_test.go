package logging

import (
	"bytes"
	"os"
	"testing"
)

func TestLevelFiltering(t *testing.T) {
	tests := []struct {
		name       string
		logLevel   int
		printLevel int
		shouldLog  bool
	}{
		{"debug prints at debug level", LevelDebug, LevelDebug, true},
		{"info skipped at warning level", LevelWarning, LevelInfo, false},
		{"error prints at info level", LevelInfo, LevelError, true},
		{"critical always prints", LevelCritical, LevelCritical, true},
		{"debug skipped at critical level", LevelCritical, LevelDebug, false},
	}

	for _, tt := range tests {
		t.Run(tt.name, func(t *testing.T) {
			// Capture stderr
			oldStderr := os.Stderr
			r, w, _ := os.Pipe()
			os.Stderr = w

			logger := NewWithLevel(tt.logLevel)
			logger.Print(tt.printLevel, "test message")

			w.Close()
			var buf bytes.Buffer
			buf.ReadFrom(r)
			os.Stderr = oldStderr

			hasOutput := buf.Len() > 0
			if hasOutput != tt.shouldLog {
				t.Errorf("logLevel=%d, printLevel=%d: expected output=%v, got output=%v",
					tt.logLevel, tt.printLevel, tt.shouldLog, hasOutput)
			}
		})
	}
}

func TestLevelNames(t *testing.T) {
	expected := map[int]string{
		0: "DEBUG",
		1: "INFO",
		2: "WARNING",
		3: "ERROR",
		4: "CRITICAL",
	}
	for level, name := range expected {
		if levelNames[level] != name {
			t.Errorf("level %d: expected %q, got %q", level, name, levelNames[level])
		}
	}
}
