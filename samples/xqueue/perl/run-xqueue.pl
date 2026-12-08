#!/usr/bin/env perl
use xqueue;
my $xq = xqueue::XQueue_New();
my $q = ["the", "quick", "brown", "fox"];
print xqueue::XQueue_CountWords($xq, $q), "\n";
print xqueue::XQueue_Front($xq, $q), "\n";
xqueue::XQueue_Delete($xq);
