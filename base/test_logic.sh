#!/bin/sh
# Test script for base logic

# Mock variables
NO="0001202603041231110" # Valid 19-digit NO
# Parts:
# USER_ID: 0001
# year: 2026, month: 03, day: 04 -> EXPIRE_DATE: 2026-03-04
# DEVICE_AUTH_ID: 123 (from 123)
# DEVICE_FLAG: 1
# NPS_FLAG: 1
# TTY_FLAG: 1
# Checksum: 000120260304123111 % 9 = ?
# Sum of digits: 0+0+0+1+2+0+2+6+0+3+0+4+1+2+3+1+1+1 = 27. 27 % 9 = 0.
# So NO="0001202603041231110" is valid.

echo "Testing NO: $NO"

# Extract logic from entry.sh
CHECKSUM=$(echo "$NO" | cut -c19)
NO_PARTIAL=$(echo "$NO" | cut -c1-18)
NO_VAL=$(echo "$NO_PARTIAL" | sed 's/^0*//')
CALCULATED_CHECKSUM=$(( ${NO_VAL:-0} % 9 ))

echo "Calculated Checksum: $CALCULATED_CHECKSUM (Expected: $CHECKSUM)"

if [ "$CALCULATED_CHECKSUM" -ne "$CHECKSUM" ]; then
    echo "FAIL: Checksum mismatch"
    exit 1
fi

USER_ID=$(echo "$NO_PARTIAL" | cut -c1-4)
year=$(echo "$NO_PARTIAL" | cut -c5-8)
month=$(echo "$NO_PARTIAL" | cut -c9-10)
day=$(echo "$NO_PARTIAL" | cut -c11-12)
EXPIRE_DATE="${year}-${month}-${day}"
DEVICE_AUTH_ID=$(echo "$NO_PARTIAL" | cut -c13-15 | sed 's/^0*//')
DEVICE_FLAG=$(echo "$NO_PARTIAL" | cut -c16)
NPS_FLAG=$(echo "$NO_PARTIAL" | cut -c17)
TTY_FLAG=$(echo "$NO_PARTIAL" | cut -c18)

echo "USER_ID: $USER_ID (Expected: 0001)"
echo "EXPIRE_DATE: $EXPIRE_DATE (Expected: 2026-03-04)"
echo "DEVICE_AUTH_ID: $DEVICE_AUTH_ID (Expected: 123)"
echo "DEVICE_FLAG: $DEVICE_FLAG (Expected: 1)"
echo "NPS_FLAG: $NPS_FLAG (Expected: 1)"
echo "TTY_FLAG: $TTY_FLAG (Expected: 1)"

# Basic assertions
[ "$USER_ID" = "0001" ] || exit 1
[ "$EXPIRE_DATE" = "2026-03-04" ] || exit 1
[ "$DEVICE_AUTH_ID" = "123" ] || exit 1
[ "$DEVICE_FLAG" = "1" ] || exit 1
[ "$NPS_FLAG" = "1" ] || exit 1
[ "$TTY_FLAG" = "1" ] || exit 1

echo "SUCCESS: Logic test passed!"
