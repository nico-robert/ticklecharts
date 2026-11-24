lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

set currentversion $::ticklecharts::echarts_version

# Series not supported with Echarts version < 6
set ::ticklecharts::echarts_version "6.0.0"

set data {{name A} {name B} {name C} {name D}}

set links {
    {source A target B value 30}
    {source A target C value 20}
    {source B target D value 10}
    {source C target A value 15}
    {source D target A value 25}
}

set layout [ticklecharts::Gridlayout new]

set chord0 [ticklecharts::chart new]

$chord0 SetOptions -title [list text "source" left [expr {((0 * 2 + 1) / 6.0) * 100}]% top "25%" textAlign "center" padding 0]
$chord0 Add "chordSeries" -label {show "True"} -radius {{28% 32%}} -dataItem $data -links $links -lineStyle {color "source"}
$chord0 Add "chordSeries" -label {show "True"} -radius {{28% 32%}} -dataItem $data -links $links -lineStyle {color "source"}

set chord1 [ticklecharts::chart new]

$chord1 SetOptions -title [list text "target" left [expr {((1 * 2 + 1) / 6.0) * 100}]% top "25%" textAlign "center" padding 0]
$chord1 Add "chordSeries" -label {show "True"} -radius {{28% 32%}} -dataItem $data -links $links -lineStyle {color "target"}

set chord2 [ticklecharts::chart new]

$chord2 SetOptions -title [list text "gradient" left [expr {((2 * 2 + 1) / 6.0) * 100}]% top "25%" textAlign "center" padding 0]
$chord2 Add "chordSeries" -label {show "True"} -radius {{28% 32%}} -dataItem $data -links $links -lineStyle {color "gradient"}

$layout Add $chord0  -center [list [list [expr {((0 * 2 + 1) / 6.0) * 100}]% 50%]]
$layout Add $chord1  -center [list [list [expr {((1 * 2 + 1) / 6.0) * 100}]% 50%]]
$layout Add $chord2  -center [list [list [expr {((2 * 2 + 1) / 6.0) * 100}]% 50%]]

$layout SetGlobalOptions -legend {} -tooltip {} -title {text "lineStyle.color" textStyle {fontSize 24}}

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$layout Render -outfile [file join $dirname $fbasename.html] -title $fbasename

$layout destroy

# Restore Echarts version.
set ::ticklecharts::echarts_version $currentversion