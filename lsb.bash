#!/bin/bash

# Example Question:
# The following byte sequence has 3 bits per byte embedded in the LSB. Extract the 12 bits and
# group by 4 to get 3 hex digits. A5 B7 35 96

if [ "$#" -lt 3 ]; then
	echo "Usage: $0 <bits per byte> <total bits to extract> <hex sequence>"
	echo "EXAMPLE: ./lsb.bash 3 12 A5 B7 35 96"
	exit 1
fi

bits_per_byte=$1
total_bits=$2
# Store all arguments after total_bits into the array "bytes"
shift 2
bytes=("$@")
hex_sequence=""

# this for loop converts each byte to hex
# creates a bitmask based off of the value of bits_per_byte (i.e. 4 then mask is 1111)
# then applies a bitwise AND to isolate the LSB, converts that to binary
# then finally pads the binary string with leading zeros and appends to hex_sequence
for hex in "${bytes[@]}"; do
	dec=$((16#$hex))
	mask=$(((1 << bits_per_byte) - 1))
	LSB=$((dec & mask))
	
	to_binary=$(bc <<< "obase=2; $LSB")
   printf -v padded "%*s" "$bits_per_byte" "$to_binary"
   padded=${padded// /0}
   hex_sequence+="$padded"
done
# cuts bitstream to ensure it doesn't exceed total_bits
hex_sequence="${hex_sequence:0:total_bits}"
hex_output=""

# this for loop divides the bitstream into 4 bits and if
# the last nibble actually has fewer than 4 bits, it'll 
# pad it with zeros
for ((i=0; i<${#hex_sequence}; i+= 4)); do
	nibble="${hex_sequence:i:4}"
		while [ ${#nibble} -lt 4 ]; do
        nibble="${nibble}0"
    done
	 # final binary to hex conversion
    dec_val=$((2#$nibble))
    hex_char=$(printf "%X" "$dec_val")
    hex_output+="$hex_char "
done

echo "Extracted result: $hex_output"
