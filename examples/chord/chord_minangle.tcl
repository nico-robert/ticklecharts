lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

set currentversion $::ticklecharts::echarts_version

# Series not supported with Echarts version < 6
set ::ticklecharts::echarts_version "6.0.0"

set chart [ticklecharts::chart new]

$chart SetOptions -tooltip {} -legend {}

$chart Add "chordSeries"  \
    -label {show "True"}  \
    -minAngle 30 \
    -dataItem {
        {name "A"}
        {name "B"}
        {name "C"}
        {name "D"}
        {name "E"}
        {name "F"}
    } \
    -links {
        {source "A" target "B" value 40}
        {source "B" target "C" value 20}
        {source "E" target "A" value 5}
    }

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -title "Magic ticklEcharts..." \
              -outfile [file join $dirname $fbasename.html]

# Restore Echarts version.
set ::ticklecharts::echarts_version $currentversion
