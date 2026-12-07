#!/usr/bin/env perl
use xlist;
my $xl = xlist::XList_New();
my $y = xlist::XList_AddValue($xl, [1,2,3,4], 2);
foreach my $e (@$y) {
    print "$e\n";
}
xlist::XList_Delete($xl);
