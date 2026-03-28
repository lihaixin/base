package logging

import (
	"fmt"
	"os"
	"strconv"
	"time"
)

// Log levels (standard ascending order)
const (
	LevelDebug    = 0
	LevelInfo     = 1
	LevelWarning  = 2
	LevelError    = 3
	LevelCritical = 4
	LevelNone     = 5
)

var levelNames = map[int]string{
	LevelDebug:    "DEBUG",
	LevelInfo:     "INFO",
	LevelWarning:  "WARNING",
	LevelError:    "ERROR",
	LevelCritical: "CRITICAL",
	LevelNone:     "NONE",
}

var levelColors = map[int]string{
	LevelDebug:    "\033[0;37m", // white
	LevelInfo:     "\033[0;36m", // cyan
	LevelWarning:  "\033[1;33m", // yellow
	LevelError:    "\033[1;31m", // red
	LevelCritical: "\033[1;35m", // magenta
	LevelNone:     "",           // no color
}

const colorReset = "\033[0m"

// Logger provides leveled logging with colored output.
type Logger struct {
	Level int
}

// New creates a new Logger. It reads the DEBUG env var to set the level.
// If DEBUG is not set, defaults to LevelInfo.
func New() *Logger {
	level := LevelNone
	debugEnv := os.Getenv("DEBUG")
	if debugEnv != "" {
		if n, err := strconv.Atoi(debugEnv); err == nil && n >= LevelDebug && n <= LevelNone {
			level = n
		}
	}
	return &Logger{Level: level}
}

// NewWithLevel creates a Logger with a specific level.
func NewWithLevel(level int) *Logger {
	return &Logger{Level: level}
}

// timeFormat returns the current timestamp in the expected format.
func timeFormat() string {
	return fmt.Sprintf("[%s]", time.Now().Format("2006-01-02 15:04"))
}

// Print logs a message if the given level is >= the logger's level.
func (l *Logger) Print(level int, format string, args ...interface{}) {
	if level < l.Level {
		return
	}
	color := levelColors[level]
	name := levelNames[level]
	if name == "" {
		name = "LOG"
		color = colorReset
	}
	msg := fmt.Sprintf(format, args...)
	fmt.Fprintf(os.Stderr, "%s%s %s %s%s\n", color, timeFormat(), name, msg, colorReset)
}

// Convenience methods
func (l *Logger) Debug(format string, args ...interface{})    { l.Print(LevelDebug, format, args...) }
func (l *Logger) Info(format string, args ...interface{})     { l.Print(LevelInfo, format, args...) }
func (l *Logger) Warning(format string, args ...interface{})  { l.Print(LevelWarning, format, args...) }
func (l *Logger) Error(format string, args ...interface{})    { l.Print(LevelError, format, args...) }
func (l *Logger) Critical(format string, args ...interface{}) { l.Print(LevelCritical, format, args...) }
