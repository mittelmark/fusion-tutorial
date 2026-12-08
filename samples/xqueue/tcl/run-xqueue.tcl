#!/usr/bin/env tclsh
load [file join [file dirname [info script]] xqueue.so]
set words {the quick brown fox}
set xq [XQueue_New]
puts [XQueue_CountWords $xq $words]
puts [XQueue_Front $xq $words]
XQueue_Delete $xq
