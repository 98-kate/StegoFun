#!/usr/bin/perl

# chomp() removes the last trailing newline from the input string
print "Enter the sequence: ";
chomp(my $sequence = <STDIN>);
$sequence =~s/\s//g;

print "Enter the number of bits for each symbol: ";
chomp(my $bitSymbol = <STDIN>);
print "Enter the number of bits for the count: ";
chomp(my $bitCount = <STDIN>);

print "\nYou entered: $sequence\n";
print "You entered $bitSymbol bits for each symbol, and $bitCount bits for the count.\n";
print "\n +------------------------------------------------------------------------------+ \n";


my $maxCount = (1 << $bitCount) - 1;
print "Maximum count that can be represented using $bitCount bits: $maxCount\n";

# calculates total uncompressed bits: # of symbols (length) * num of bits for each symbol
my $uncompressedBits = length($sequence) * $bitSymbol;

my @chunks;
my $compressedBits = 0;

while ($sequence =~ /((.)\2*)/g) {
	# example: given AAAA AAAA AAAA AAAA A, $char = "A", $count = 17
	my ($char, $count) = ($2, length($1));
	# 17/15 (given maxCount = 15 in this scenario) == 1.133..
	# we need one 0000 (count of zero)
	my $maxCountPlus = int($count/$maxCount);
	# 17 % 15 = 2 == leftover count in its own binary nibble
	my $leftover = $count % $maxCount;

	if ($leftover == 0 && $maxCountPlus > 0) {
		$maxCountPlus--;
		$leftover = $maxCount;
	}

	my @binaryFields = (
		(map {sprintf("%0${bitCount}b", 0) } 1 .. $maxCountPlus),
		($leftover ? sprintf("%0${bitCount}b", $leftover) : ()));

	$compressedBits += $bitSymbol + ($bitCount * @binaryFields);
	push @chunks, "$char, @binaryFields";
}

print join ("; ", @chunks) . ";\n\n";
print "Total bits uncompressed: $uncompressedBits \n";
print "Total bits compressed: $compressedBits \n";
