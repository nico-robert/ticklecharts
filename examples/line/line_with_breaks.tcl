lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

if {[catch {package present ticklecharts}]} {package require ticklecharts}

set BREAK_GAP "1%"
set DATA_ZOOM_MIN_VALUE_SPAN 3600000

proc toMs {str} {
    return [expr {[clock scan $str -format "%Y-%m-%d %H:%M:%S" -timezone UTC] * 1000}]
}

proc generateData {breakGap} {
    set seriesData {}
    set breaks {}
    set dayMs 86400000

    set time    [toMs "2024-04-09 00:00:00"]
    set endTime [toMs "2024-04-12 23:59:59"]

    set dayStart  [expr {$time - $time % $dayMs}]
    set time      [expr {$dayStart + (9 * 60 + 30) * 60000}]
    set closeTime [expr {$dayStart + 16 * 3600000}]

    set valBreak 0
    set val 1669.0

    while {$time <= $endTime} {
        set k [expr {$valBreak ? 10 : 100}]
        set delta [expr {floor((rand() - 0.5) * 20 * 100) / $k}]
        set valBreak 0

        set val [expr {round(($val + $delta) * 100) / 100.0}]
        lappend seriesData [list $time $val]

        incr time 60000

        if {$time > $closeTime} {
            lappend seriesData [list $time null]
            set breakStart $closeTime

            set dayStart  [expr {$time - $time % $dayMs + $dayMs}]
            set time      [expr {$dayStart + (9 * 60 + 30) * 60000}]
            set closeTime [expr {$dayStart + 16 * 3600000}]
            set breakEnd  $time

            set valBreak 1
            lappend breaks [list start $breakStart end $breakEnd gap $breakGap]
        }
    }
    return [list $seriesData $breaks]
}

lassign [generateData $BREAK_GAP] seriesData breaks

set labelFormatter [ticklecharts::jsfunc new {
    function (timestamp, _, opt) {
        if (opt.break) {
            return echarts.time.format(timestamp, '{HH}:{mm}\n{weak|{dd}d}', true);
        }
        return echarts.time.format(timestamp, '{HH}:{mm}', true);
    }
}]

set chart [ticklecharts::chart new]

$chart SetOptions -useUTC "True" \
                  -title {text "Intraday Chart with Breaks (Multiple Days)" left "center"} \
                  -tooltip {show "True" trigger "axis"} \
                  -grid {outerBounds {top "20%" bottom "30%"}} \
                  -dataZoom [list \
                      [list type "inside" minValueSpan $DATA_ZOOM_MIN_VALUE_SPAN] \
                      [list type "slider" show "True" top "73%" minValueSpan $DATA_ZOOM_MIN_VALUE_SPAN] \
                  ]

$chart Xaxis -type "time" \
             -interval [expr {1000 * 60 * 30}] \
             -axisLabel [list \
                 showMinLabel "True" \
                 showMaxLabel "True" \
                 formatter $labelFormatter \
                 richItem [list weak {color "#999"}] \
             ] \
             -breaks $breaks \
             -breakArea {
                 expandOnClick "False"
                 zigzagAmplitude 0
                 zigzagZ 200
                 itemStyle {borderColor "null" opacity 0}
             }

$chart Yaxis -type "value" -min "dataMin"

$chart Add "lineSeries" -symbolSize 0 -areaStyle {} -data $seriesData

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] -title $fbasename