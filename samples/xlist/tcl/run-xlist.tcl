#!/usr/bin/env tclsh
load [file join [file dirname [info script]] xlist.so]
set v {1 2 3 4}
set xl [XList_New]
set y [XList_AddValue $xl $v 2]
foreach e $y {
    puts $e
}
XList_Delete $xl
