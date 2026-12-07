#!/usr/bin/env tclsh
load [file join [file dirname [info script]] xlist.so]
set v {1 2 3 4}
set xl [XList_New]
set y [XList_AddValue $xl $v 2]
foreach e $y {
    puts $e
}
set flags {true false true true}
foreach e [XList_Which $xl $flags] {
    puts $e
}
# {1.0 NaN 4.0} - Tcl 9 refuses NaN in expr, the typemap parses it with
# strtod instead; mean skips it, countMissing counts it
puts [XList_Mean $xl {1.0 NaN 4.0}]
puts [XList_CountMissing $xl {1.0 NaN 4.0}]
XList_Delete $xl
