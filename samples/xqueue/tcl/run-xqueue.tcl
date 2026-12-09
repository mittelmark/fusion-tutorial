#!/usr/bin/env tclsh
load [file join [file dirname [info script]] xqueue.so]
set words {the quick brown fox}
set xq [XQueue_New]
puts [XQueue_CountWords $xq $words]
puts [XQueue_Front $xq $words]
# the iq/bq/dq in-typemaps build the queues from these lists
puts [XQueue_SumInt $xq {1 2 3 4}]
puts [XQueue_CountTrue $xq {true false true true}]
# {1.0 NaN 4.0} - Tcl 9 refuses NaN in expr, the typemap parses it with
# strtod instead; mean skips it, like R's mean(xs, na.rm = TRUE)
puts [XQueue_MeanDouble $xq {1.0 NaN 4.0}]
XQueue_Delete $xq
