lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example (matrix layout with one grid + line chart per cell)
# v2.0 : <n?> is not supported anymore, replace it with new estr class.

if {[catch {package present ticklecharts}]} {package require ticklecharts}

proc makeId {xidx yidx} {
    return "${xidx}|${yidx}"
}

proc generateFakeSeriesData {dayCount xidx yidx} {
    set dayStart [clock scan "2025-05-05" -format "%Y-%m-%d" -timezone UTC]
    set timeStart [clock add $dayStart $xidx days -timezone UTC]

    set cellData {}
    set lastVal [expr {round(rand() * 300)}]
    set turnCount ""
    set sign -1
    set deltaMag 50

    for {set idx 0} {$idx < $dayCount} {incr idx} {
        if {$turnCount eq "" || $idx >= $turnCount} {
            set turnCount [expr {$idx + round(($dayCount / 4.0) * ((rand() - 0.5) * 0.1))}]
            set sign [expr {-$sign}]
        }
        set delta [expr {round(rand() * $deltaMag - $deltaMag / 2.0 + ($sign * $deltaMag) / 3.0)}]
        incr lastVal $delta
        set val [expr {max(0, $lastVal)}]

        set xTime [clock add $timeStart [expr {$idx * 7}] days -timezone UTC]
        set dataXVal [clock format $xTime -format "%Y-%m-%d" -timezone UTC]
        lappend cellData [list $dataXVal $val]
    }
    return $cellData
}

set chart [ticklecharts::chart new]

set yBreakTimeIndex 2
set seriesFakeDataLength 365

set xData {Mon Tue Wed Thu Fri}
set yData [list \
    [list value {8:00\n~\n10:00}] \
    [list value {10:00\n~\n12:00}] \
    [list value {12:00\n~\n14:00} size 55] \
    [list value {14:00\n~\n16:00}] \
    [list value {16:00\n~\n18:00}] \
    [list value {18:00\n~\n20:00}] \
]

$chart SetOptions -tooltip {trigger "axis"} \
                  -matrix [list \
                        x [list \
                            data [list $xData] \
                            levelSize 40 \
                            label {fontSize 16 color "#555"} \
                        ] \
                        y [list \
                            dataItem $yData \
                            levelSize 70 \
                            label {fontSize 14 color "#777"} \
                        ] \
                        corner [list \
                            data [list [list coord [list {-1 -1}] value "Time"]] \
                            label {fontSize 16 color "#777"} \
                        ] \
                        body [list \
                            data [list \
                                [list \
                                    coord [list [list null $yBreakTimeIndex]] \
                                    coordClamp "True" \
                                    mergeCells "True" \
                                    value "Break" \
                                    label {color "#999" fontSize 16} \
                                ] \
                            ] \
                        ] \
                        top 30 bottom 80 width "90%" left "center"
                   ] \
                   -dataZoom {
                        {
                            type "slider"
                            show "True"
                            xAxisIndex "all"
                            left "10%"
                            right "10%"
                            bottom 30
                            height 30
                            throttle 120
                        }
                        {
                            type "inside"
                            xAxisIndex "all"
                            throttle 120
                        }
                   }

# Equivalent of 'eachMatrixCell'
set yidx 0
foreach yItem $yData {
    if {$yidx != $yBreakTimeIndex} {
        set yval [dict get $yItem value]
        set xidx 0
        foreach xval $xData {
            set id [makeId $xidx $yidx]
            

            $chart SetOptions -grid [list id $id \
                coordinateSystem "matrix" \
                coord [list [list $xval [new estr $yval]]] \
                top 10 bottom 10 \
                left "center" width "90%" \
                containLabel "True"
            ]

            $chart Xaxis -type "category" -id $id \
                         -gridIndex null -gridId $id -scale "False" \
                         -axisTick  {show "False"} \
                         -axisLabel {show "False"} \
                         -axisLine  {show "False"} \
                         -splitLine {show "False"}

            $chart Yaxis -id $id -gridId $id -gridIndex null \
                         -interval 9007199254740991 \
                         -scale "True" \
                         -axisLabel {showMaxLabel "True" fontSize 9} \
                         -axisLine  {show "False"} \
                         -axisTick  {show "False"}

            $chart Add "lineSeries" -xAxisId $id -yAxisId $id \
                                    -symbol "none" \
                                    -lineStyle {width 1} \
                                    -data [generateFakeSeriesData $seriesFakeDataLength $xidx $yidx]
            incr xidx
        }
    }
    incr yidx
}

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] -title $fbasename