lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

proc collectData {} {
    set xCnt 8
    set yCnt $xCnt
    set xData {}
    set yData {}

    for {set i 0} {$i < $xCnt} {incr i} {
        lappend xData [list value "X[expr {$i + 1}]"]
    }

    for {set i 0} {$i < $yCnt} {incr i} {
        lappend yData [list value "Y[expr {$i + 1}]"]
    }

    set data {}
    for {set i 1} {$i <= $xCnt} {incr i} {
        for {set j 1} {$j <= $yCnt} {incr j} {
            if {$i >= $j} {
                lappend data [list "X$i" "Y$j" [expr {$i == $j ? 1 : rand() * 2 - 1}]]
            }
        }
    }

    return [list $xData $yData $data]
}

set chart [ticklecharts::chart new]

lassign [collectData] xData yData data

$chart SetOptions -tooltip {position top} \
                  -visualMap {
                    type "continuous"
                    min -1
                    max 1
                    dimension 2
                    orient "horizontal"
                    top 5
                    calculable "True"
                    left "center"
                } \
                -matrix [list \
                    x [list dataItem $xData] \
                    y [list dataItem $yData] \
                    top 80 \
                ]

set js [ticklecharts::jsfunc new {(params) => params.value[2].toFixed(2)}]

$chart Add "heatmapSeries" -name "Punch Card" \
                           -data $data \
                           -label [list show true formatter $js] \
                           -coordinateSystem "matrix"

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -title "Magic ticklEcharts..." \
              -outfile [file join $dirname $fbasename.html]