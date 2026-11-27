lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example (stock chart on a matrix layout)

if {[catch {package present ticklecharts}]} {package require ticklecharts}

set lastClose 50 ; # Close value of yesterday
set colorGreen "#47b262"
set colorRed   "#eb5454"
set colorGray  "#888"
set colorGreenOpacity "rgba(71, 178, 98, 0.2)"
set colorRedOpacity   "rgba(235, 84, 84, 0.2)"

set matrixMargin 10
set chartWidth   900
set chartHeight  500
set matrixWidth  [expr {$chartWidth  - $matrixMargin * 2}]
set matrixHeight [expr {$chartHeight - $matrixMargin * 2}]

proc getPriceColor {price lastClose} {
    global colorGray colorRed colorGreen
    if {$price == $lastClose} {return $colorGray}
    if {$price > $lastClose}  {return $colorRed}
    return $colorGreen
}

proc priceFormatter {value} {
    return [format "%.2f" $value]
}

proc calculateEMA {prices period} {
    set ema {}
    set k [expr {2.0 / ($period + 1)}]
    set n [llength $prices]
    if {$n >= $period} {
        # First EMA = simple moving average
        set sum 0.0
        for {set i 0} {$i < $period} {incr i} {
            set sum [expr {$sum + [lindex $prices $i 1]}]
        }
        set last [expr {$sum / $period}]
        lappend ema [list [lindex $prices [expr {$period - 1}] 0] $last]
        for {set i $period} {$i < $n} {incr i} {
            set last [expr {[lindex $prices $i 1] * $k + $last * (1 - $k)}]
            lappend ema [list [lindex $prices $i 0] $last]
        }
    }
    return $ema
}

proc getTitle {text subtext coord} {
    return [list \
        text $text subtext $subtext left 2 top 2 padding 0 \
        textStyle    {fontSize 12 fontWeight "bold" color "#444"} \
        subtextStyle {fontSize 10 color "#666"} \
        itemGap 0 coordinateSystem "matrix" coord [list $coord] \
    ]
}

proc jsStr {s} {
    return [ticklecharts::jsfunc new "function () \{return '$s';\}"]
}

proc jsName {} {
    return [ticklecharts::jsfunc new {function (params) {return params.name;}}]
}

proc markItem {x y name align valign color formatter {type ""}} {
    set d [list relativeTo "coordinate" x $x y $y name $name]
    if {$type ne ""} {lappend d type $type}
    lappend d label [list align $align verticalAlign $valign color $color formatter $formatter]
    return $d
}

proc toMs {str} {
    return [expr {[clock scan $str -format "%Y-%m-%d %H:%M:%S" -timezone UTC] * 1000}]
}
set sTime          [toMs "2025-10-16 09:30:00"]
set eTime          [toMs "2025-10-16 15:00:00"]
set breakStartTime [toMs "2025-10-16 11:30:00"]
set breakEndTime   [toMs "2025-10-16 13:00:00"]

set shortPeriod  12
set longPeriod   26
set signalPeriod 9

set priceData {} ; set volumeData {} ; set averageData {}
set sumPrice 0.0 ; set sumVolume 0.0
set t $sTime
set price 0.0
set direction 1
set maxAbs 0.0

while {$t < $eTime} {
    set volume [expr {rand() * 1000 + 500}]
    lappend volumeData [list $t $volume]
    set sumVolume [expr {$sumVolume + $volume}]

    if {$t == $sTime} {
        set direction [expr {rand() < 0.5 ? 1 : -1}]
        set price [expr {$lastClose * (1 + (rand() - 0.5) * 0.02)}]
    } else {
        set direction [expr {rand() < 0.8 ? $direction : -$direction}]
        set price [expr {round(($price + $direction * (rand() * 0.1)) * 100) / 100.0}]
    }
    lappend priceData [list $t $price]

    set sumPrice [expr {$sumPrice + $price * $volume}]
    lappend averageData [list $t [expr {$sumPrice / $sumVolume}]]
    set maxAbs [expr {max($maxAbs, abs($price - $lastClose))}]

    if {$t == $breakStartTime} {
        set t $breakEndTime
    } else {
        incr t 60000
    }
}

set macdData {}
set macdLineData {}
set signalLineData {}

if {[llength $priceData] >= $longPeriod} {
    set shortMap [dict create]
    set longMap  [dict create]
    foreach item [calculateEMA $priceData $shortPeriod] {
        dict set shortMap [lindex $item 0] [lindex $item 1]
    }
    foreach item [calculateEMA $priceData $longPeriod] {
        dict set longMap  [lindex $item 0] [lindex $item 1]
    }

    set macdLine {}
    for {set i [expr {$longPeriod - 1}]} {$i < [llength $priceData]} {incr i} {
        set ts [lindex $priceData $i 0]
        if {[dict exists $shortMap $ts] && [dict exists $longMap $ts]} {
            lappend macdLine [list $ts [expr {[dict get $shortMap $ts] - [dict get $longMap $ts]}]]
        }
    }

    set signalLine [calculateEMA $macdLine $signalPeriod]
    set signalMap [dict create]
    foreach item $signalLine {dict set signalMap [lindex $item 0] [lindex $item 1]}

    foreach item $macdLine {
        lassign $item ts macdValue
        if {![dict exists $signalMap $ts]} {continue}
        set signalValue [dict get $signalMap $ts]
        lappend macdLineData   [list $ts $macdValue]
        lappend signalLineData [list $ts $signalValue]

        set histogram [expr {$macdValue - $signalValue}]
        set color [expr {$histogram > 0 ? $colorRed : $colorGreen}]
        lappend macdData [list value [list [list $ts $histogram]] itemStyle [list color $color]]
    }
}

set orderData {}
set orderCount 10
set orderPrice [expr {$price - (0.01 * $orderCount) / 2}]
for {set i 0} {$i < $orderCount} {incr i} {
    if {$price == $orderPrice} {continue}
    set orderPrice [expr {$orderPrice + 0.01}]
    set amount  [expr {round(rand() * 200) + 10}]
    set isLower [expr {$orderPrice < $price}]
    set side    [expr {$isLower ? "Bid" : "Ask"}]
    set cname   [expr {$isLower ? "green" : "red"}]
    set fmt "\{name|$side\} \{$cname|[priceFormatter $orderPrice]\} \{amount|($amount)\}"

    lappend orderData [list \
        value $amount \
        itemStyle [list color [expr {$isLower ? $colorGreenOpacity : $colorRedOpacity}]] \
        label [list \
            formatter [jsStr $fmt] \
            richItem [list \
                red    [list color $colorRed] \
                green  [list color $colorGreen] \
                amount {color "#666"} \
                name   {fontWeight "bold" color "#444"} \
            ] \
        ] \
    ]
}

set depthCount 20
set depthHighData [lrepeat [expr {$depthCount * 2}] null]
set depthLowData  [lrepeat [expr {$depthCount * 2}] null]
set cumH 0 ; set cumL 0
for {set i 0} {$i < $depthCount} {incr i} {
    lset depthHighData [expr {$depthCount + $i}] $cumH
    incr cumH [expr {round(rand() * 1000)}]
    lset depthLowData [expr {$depthCount - $i - 1}] $cumL
    incr cumL [expr {round(rand() * 1000)}]
}
set depthCats {}
for {set i 0} {$i < $depthCount * 2} {incr i} {lappend depthCats $i}

set chart [ticklecharts::chart new]

$chart SetOptions -title [getTitle "Volume" "[expr {round($sumVolume / 1000)}]B" {0 5}]
$chart SetOptions -title [getTitle "MACD" "" {0 4}]
$chart SetOptions -title [getTitle "Order Book" "" {4 0}]
$chart SetOptions -title [getTitle "Depth" "" {4 5}]

set bodyData [list \
    [list coord {{0 3} {0 3}} mergeCells "True"] \
    [list coord {{0 3} {5 5}} mergeCells "True"] \
    [list coord {{0 3} {4 4}} mergeCells "True"] \
    [list coord {{4 4} {0 3}} mergeCells "True"] \
    [list coord {{4 4} {4 5}} mergeCells "True"] \
]
$chart SetOptions -matrix [list \
    left $matrixMargin right $matrixMargin top $matrixMargin bottom $matrixMargin \
    x [list show "False" data [list [lrepeat 5 null]]] \
    y [list show "False" data [list [lrepeat 6 null]]] \
    body [list data $bodyData] \
]

# Grids (index 0..4)
$chart SetOptions -grid [list coordinateSystem "matrix" coord [list {0 0}] top 0  bottom 0 left 0 right 0]
$chart SetOptions -grid [list coordinateSystem "matrix" coord [list {0 5}] top 20 bottom 0 left 0 right 0]
$chart SetOptions -grid [list coordinateSystem "matrix" coord [list {0 4}] top 20 bottom 0 left 0 right 0]
$chart SetOptions -grid [list coordinateSystem "matrix" coord [list {4 0}] top 15 bottom 2 left 2 right 2]
$chart SetOptions -grid [list coordinateSystem "matrix" coord [list {4 4}] top 15 bottom 0 left 0 right 0]

# X axes
set breaks [list [list start $breakStartTime end $breakEndTime gap 0]]
$chart Xaxis -type "time"     -gridIndex 0 -show "False" -breaks $breaks
$chart Xaxis -type "time"     -gridIndex 1 -show "False" -breaks $breaks
$chart Xaxis -type "time"     -gridIndex 2 -show "False" -breaks $breaks
$chart Xaxis -type "value"    -gridIndex 3 -show "False" -max "dataMax"
$chart Xaxis -type "category" -gridIndex 4 -show "False" -boundaryGap "False" -data [list $depthCats]

# Y axes (value should be symmetric around lastClose for the first one)
$chart Yaxis -type "value"    -gridIndex 0 -show "False" -realtimeSort "False" \
             -min [expr {$lastClose - $maxAbs}] -max [expr {$lastClose + $maxAbs}]
$chart Yaxis -type "value"    -gridIndex 1 -show "False" -realtimeSort "False"
$chart Yaxis -type "value"    -gridIndex 2 -show "False" -realtimeSort "False"
$chart Yaxis -type "category" -gridIndex 3 -show "False" -realtimeSort "False"
$chart Yaxis -type "value"    -gridIndex 4 -show "False" -realtimeSort "False" -max "dataMax" -min "dataMin"

# Series 0 : price + markPoints
set pct [priceFormatter [expr {($maxAbs / $lastClose) * 100}]]
set markData [list \
    [markItem 0 0 "max" "left" "top" [getPriceColor [expr {$lastClose + $maxAbs}] $lastClose] [jsStr [priceFormatter [expr {$lastClose + $maxAbs}]]] "max"] \
    [markItem 0 "50%"  "close" "left" "middle" [getPriceColor $lastClose $lastClose] [jsStr [priceFormatter $lastClose]]] \
    [markItem 0 "100%" "min" "left" "bottom" [getPriceColor [expr {$lastClose - $maxAbs}] $lastClose] [jsStr [priceFormatter [expr {$lastClose - $maxAbs}]]] "min"] \
    [markItem "100%" 0 "$pct%"  "right" "top" $colorRed [jsName]] \
    [markItem "100%" "50%" "0%" "right" "middle" $colorGray  [jsName]] \
    [markItem "100%" "100%" "-$pct%" "right" "bottom" $colorGreen [jsName]] \
]
$chart Add "lineSeries" -symbolSize 0 -data $priceData \
                        -showAllSymbol "null" \
                        -markPoint [list symbolSize 0 symbol "circle" data $markData]

# Series 1 : volume weighted average price
$chart Add "lineSeries" -symbolSize 0 -xAxisIndex 0 -yAxisIndex 0 -data $averageData \
                        -showAllSymbol "null" \
                        -lineStyle {color "#FFC458" width 1}

# Series 2 : volume (color from price direction)
set volItems {}
set idx 0
foreach item $volumeData {
    set color $colorGray
    if {$idx > 0} {
        if {[lindex $priceData $idx 1] > [lindex $priceData [expr {$idx - 1}] 1]} {
            set color $colorRed
        } else {
            set color $colorGreen
        }
    }
    lappend volItems [list value [list $item] itemStyle [list color $color]]
    incr idx
}
$chart Add "barSeries" -name "Volume" -xAxisIndex 1 -yAxisIndex 1 -dataItem $volItems

# Series 3 : MACD histogram + DIF + DEA
$chart Add "barSeries"  -name "MACD" -xAxisIndex 2 -yAxisIndex 2 -dataItem $macdData -barWidth "70%"
$chart Add "lineSeries" -name "DIF"  -xAxisIndex 2 -yAxisIndex 2 -data $macdLineData \
                        -showAllSymbol "null" \
                        -lineStyle {color "#FFC458" width 1} -symbol "none"
$chart Add "lineSeries" -name "DEA"  -xAxisIndex 2 -yAxisIndex 2 -data $signalLineData \
                        -showAllSymbol "null" \
                        -lineStyle {color "#333" width 1} -symbol "none"

# # Series 4 : order book
$chart Add "barSeries" -name "Order Book" -xAxisIndex 3 -yAxisIndex 3 \
                       -dataItem $orderData -barWidth "90%" \
                       -label {show "True" position "insideLeft"}

# Series 5 : depth
$chart Add "lineSeries" -name "Depth High" -xAxisIndex 4 -yAxisIndex 4 \
                        -data [list $depthHighData] -step "end" -symbol "none" \
                        -showAllSymbol "null" \
                        -lineStyle [list color $colorRed width 2] \
                        -areaStyle [list color $colorRedOpacity opacity 1]
$chart Add "lineSeries" -name "Depth Low" -xAxisIndex 4 -yAxisIndex 4 \
                        -data [list $depthLowData] -step "end" -symbol "none" \
                        -showAllSymbol "null" \
                        -lineStyle [list color $colorGreen width 2] \
                        -areaStyle [list color $colorGreenOpacity opacity 1]

# Separator lines (graphic)
set elements {}
set lineWidth 1
for {set i 0} {$i < 3} {incr i} {
    set y [expr {($matrixHeight / 6.0) * ($i + 1)}]
    lappend elements [list \
        type line \
        shape [list x1 [expr {$matrixMargin + $lineWidth}] y1 $y \
                    x2 [expr {($matrixWidth / 5.0) * 4 + $matrixMargin}] y2 $y] \
        style [list stroke [expr {$i == 1 ? "#bbb" : "#eee"}] lineWidth $lineWidth \
                    lineDash [expr {$i == 1 ? "dashed" : "solid"}]] \
    ]
}
for {set i 0} {$i < 3} {incr i} {
    set x [expr {($matrixWidth / 5.0) * ($i + 1) + $matrixMargin}]
    lappend elements [list \
        type line \
        shape [list x1 $x y1 [expr {$matrixMargin + $lineWidth}] x2 $x y2 [expr {$chartHeight - $matrixMargin}]] \
        style [list stroke "#eee" lineWidth $lineWidth lineDash "solid"] \
    ]
}
$chart Add "graphic" -elements $elements

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] \
              -title $fbasename \
              -width "${chartWidth}px" \
              -height "${chartHeight}px"