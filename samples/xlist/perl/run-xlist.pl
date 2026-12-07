#!/usr/bin/env perl
use xlist;
my $xl = xlist::XList_New();
my $y = xlist::XList_AddValue($xl, [1,2,3,4], 2);
foreach my $e (@$y) {
    print "$e\n";
}
my $idx = xlist::XList_Which($xl, [1, 0, 1, 1]);
foreach my $e (@$idx) {
    print "$e\n";
}
# undef is Perl's missing value marker - mean skips it, countMissing counts it
print xlist::XList_Mean($xl, [1.0, undef, 4.0]), "\n";
print xlist::XList_CountMissing($xl, [1.0, undef, 4.0]), "\n";
xlist::XList_Delete($xl);
