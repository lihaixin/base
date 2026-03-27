package main

import (
	"bufio"
	"fmt"
	"os"
	"strings"

	"github.com/lihaixin/base/internal/license"
)

func main() {
	reader := bufio.NewReader(os.Stdin)

	fmt.Print("Please enter the first 18 digits: ")
	input, err := reader.ReadString('\n')
	if err != nil {
		fmt.Fprintln(os.Stderr, "Error reading input:", err)
		os.Exit(1)
	}
	input = strings.TrimSpace(input)

	// Also support piped input (e.g., gen_no <<< "000921001230128011")
	if input == "" {
		fmt.Fprintln(os.Stderr, "Input must be 18 digits!")
		os.Exit(1)
	}

	no, err := license.GenerateNO(input)
	if err != nil {
		fmt.Fprintln(os.Stderr, err)
		os.Exit(1)
	}

	fmt.Printf("Valid 19-digit NO: %s\n", no)
}
