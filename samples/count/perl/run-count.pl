#!/usr/bin/env perl
use count;
my $obj = count::Count_New();
die "Count_New failed\n" unless $obj;

count::Count_PrintList($obj);
count::Count_Delete($obj);
