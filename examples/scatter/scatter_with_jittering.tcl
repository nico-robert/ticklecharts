lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

if {[catch {package present ticklecharts}]} {package require ticklecharts}

set chartWidth 900
set gridLeft   80
set gridRight  50
set width      [expr {$chartWidth - $gridLeft - $gridRight}]

set data {}
for {set day 0} {$day < 7} {incr day} {
    for {set i 0} {$i < 1000} {incr i} {
        set y [expr {tan($i) / 2 + 7}]
        lappend data [list $day $y [expr {rand()}]]
    }
}

set chart [ticklecharts::chart new]

$chart SetOptions -title {text "Scatter with Jittering"} \
                  -grid [list left $gridLeft right $gridRight]

$chart Xaxis -type "category" \
             -jitter [expr {($width / 7.0) * 0.8}] \
             -data [list {Mon Tue Wed Thu Fri Sat Sun}]

$chart Yaxis -type "value" -max 10 -min 0

$chart Add "scatterSeries" -name "Sleeping Hours" \
                           -data $data \
                           -colorBy "data" \
                           -itemStyle {opacity 0.4}

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] \
              -title $fbasename \
              -width "${chartWidth}px"