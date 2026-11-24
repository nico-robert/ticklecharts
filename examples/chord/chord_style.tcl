lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

set currentversion $::ticklecharts::echarts_version

# Series not supported with Echarts version < 6
set ::ticklecharts::echarts_version "6.0.0"

set chart [ticklecharts::chart new]

$chart SetOptions -tooltip {} -legend {}

$chart Add "chordSeries" -padAngle 1 -center {{50% 48%}} -radius {{70% 80%}} \
    -label {show "True" position "inside" color "#fff" fontWeight "bold"} \
    -lineStyle {color "gradient" opacity 0.3} \
    -emphasis {focus "self"} \
    -itemStyle {borderRadius {{0 15}} borderWidth 2 borderColor "#fff"} \
    -dataItem {
        {name "A"}
        {name "B"}
        {name "C"}
        {name "D"}
        {name "E"}
        {name "F"}
        {name "G"}
    } \
    -links {
        {source "A" target "B" value 14 }
        {source "A" target "C" value 8 }
        {source "B" target "C" value 20 }
        {source "B" target "E" value 15 }
        {source "C" target "B" value 8 }
        {source "C" target "E" value 3 }
        {source "D" target "A" value 12 }
        {source "D" target "B" value 3 }
        {source "E" target "A" value 15 }
        {source "E" target "C" value 5 }
        {source "F" target "C" value 5 }
        {source "G" target "A" value 6 }
        {source "G" target "B" value 8 }
        {source "G" target "D" value 4 }
    }

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -title "Magic ticklEcharts..." \
              -outfile [file join $dirname $fbasename.html]

# Restore Echarts version.
set ::ticklecharts::echarts_version $currentversion
