package main

import (
	"fmt"
	"strings"

	"github.com/lihaixin/base/internal/logging"
	"github.com/lihaixin/base/internal/network"
)

func main() {
	log := logging.NewWithLevel(logging.LevelInfo)

	fmt.Println("======= Current Machine Identity =======")

	// 1. WAN IP last octet
	wanIP, err := network.GetWANIP(log)
	if err != nil {
		fmt.Printf("WAN IP: Error (%v)\n", err)
	} else {
		parts := strings.Split(wanIP, ".")
		if len(parts) == 4 {
			fmt.Printf("WAN IP: %s (Last Octet: %s)\n", wanIP, parts[3])
		} else {
			fmt.Printf("WAN IP: %s (Unexpected format)\n", wanIP)
		}
	}

	// 2. Gateway MAC decimal
	macDecimal, err := network.GetGatewayMAC(log)
	if err != nil {
		fmt.Printf("Gateway MAC Decimal: Error (%v)\n", err)
	} else {
		fmt.Printf("Gateway MAC Decimal: %s\n", macDecimal)
	}

	fmt.Println("========================================")
	fmt.Println("You can use either the 'Last Octet' or 'MAC Decimal' value")
	fmt.Println("as the DeviceAuthID (digits 13-15) in your NO code.")
}
