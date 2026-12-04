#!/usr/bin/env tclsh
load [file join [file dirname [info script]] count.so]
set cnt [Count_New] 
puts $cnt
Count_PrintList $cnt
puts "Tcl run done!"
