lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

if {[catch {package present ticklecharts}]} {package require ticklecharts}

set currentAxisBreaks [list \
    [list start 5000   end 100000  gap "1.5%"] \
    [list start 105000 end 3100000 gap "1.5%"] \
]

set chart [ticklecharts::chart new]

$chart SetOptions -title [list \
                      text "Bar Chart with Axis Breaks" \
                      subtext "Click the break area to expand it" \
                      left "center" \
                      textStyle    {fontSize 20} \
                      subtextStyle {color "#175ce5" fontSize 15 fontWeight "bold"} \
                  ] \
                  -tooltip {trigger "axis" axisPointer {type "shadow"}} \
                  -grid {top 120}

$chart Xaxis -type "category" -data [list {Mon Tue Wed Thu Fri Sat Sun}]

$chart Yaxis -type "value" \
             -breaks $currentAxisBreaks \
             -breakArea {itemStyle {opacity 1} zigzagZ 200}

$chart Add "barSeries" -name "Data A" -emphasis {focus "series"} \
                       -data [list {1500 2032 2001 3154 2190 4330 2410}]

$chart Add "barSeries" -name "Data B" -emphasis {focus "series"} \
                       -data [list {1200 1320 1010 1340 900 2300 2100}]

$chart Add "barSeries" -name "Data C" -emphasis {focus "series"} \
                       -data [list {103200 100320 103010 102340 103900 103300 103200}]

$chart Add "barSeries" -name "Data D" -emphasis {focus "series"} \
                       -data [list {3106212 3102118 3102643 3104631 3106679 3100130 3107022}]

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] -title $fbasename