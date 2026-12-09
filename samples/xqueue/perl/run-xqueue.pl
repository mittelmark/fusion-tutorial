#!/usr/bin/env perl
use xqueue;
my $xq = xqueue::XQueue_New();
my $q = ["the", "quick", "brown", "fox"];
print xqueue::XQueue_CountWords($xq, $q), "\n";
print xqueue::XQueue_Front($xq, $q), "\n";
# the iq/bq/dq in-typemaps build the queues from these array refs
print xqueue::XQueue_SumInt($xq, [1,2,3,4]), "\n";
# Perl has no strict booleans - the bq typemap uses plain truthiness
print xqueue::XQueue_CountTrue($xq, [1, 0, 1, 1]), "\n";
# undef is Perl's missing value marker - mean skips it
print xqueue::XQueue_MeanDouble($xq, [1.0, undef, 4.0]), "\n";
xqueue::XQueue_Delete($xq);
