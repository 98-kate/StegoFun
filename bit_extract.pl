#!/usr/bin/env perl
use strict;
use warnings;

# This script is to calculate questions where you're given a byte sequence
# and you must extract X amount of bits.

# Example:
# The following byte sequence has 2 bits ber byte embedded in the LSB. Extract
# the 8 hex digits (4 bytes) where the bits extracted start in the MSB 
# position of the extracted data. What are the resulting 4 bytes in hex?
# 36 24 2A 43  27 3B 20 2C  18 24 3F 25  39 1D 2C 39

print "\nEnter the sequence in HEX: ";
chomp(my $sequence = <STDIN>);
# hex($_) converts a hex string stored in default var $_
# split(/\s+/, ..) separates string into a list wherever there are spaces
# Ex: "1A 2B FF" -> @bytes contains: 26, 43, 255
my @bytes = map {hex($_)} split(/\s+/, $sequence);

print "\nBits to extract from each byte: ";
chomp(my $bits_per_byte = <STDIN>);
my $mask = (1 << $bits_per_byte) - 1;

print "\nNumber of bytes to show: ";
chomp(my $result_bytes = <STDIN>);
# ---------------------- End of User Input

my $bitstream = "";
foreach my $b (@bytes) {
	my $extracted = $b & $mask;
	# .= is the string concatenation assignment operator -- append a new str to existing
	$bitstream .= sprintf("%0*b", $bits_per_byte, $extracted);
}

my @output = ();
for (my $i = 0; $i < $result_bytes; $i++) {
	my $chunk = substr($bitstream, $i * 8, 8);
	# "last" similar to break in C -> if (expression) then break
	last if length($chunk) < 8;
	push @output, oct("0b" . $chunk);
}
print "\nResulting bytes in HEX:\n";
printf "%02X " x @output . "\n", @output;
