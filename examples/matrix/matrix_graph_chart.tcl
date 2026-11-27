lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example (graph on matrix coordinate system)

if {[catch {package present ticklecharts}]} {package require ticklecharts}

set chart [ticklecharts::chart new]

set width  600
set height 400
set margin [list 60 100 20 20]
set pi     [expr {acos(-1)}]

lassign $margin mTop mLeft
set m0 $mTop
set m1 $mLeft

#   matrix: {
#     x: {
#       data: ['Data Analysis', 'Programming', 'Algorithms']
#     },
#     y: {
#       data: ['1st Year', '2nd Year', '3rd Year', '4th Year']
#     },
#     left: margin[1],
#     right: margin[1],
#     top: margin[0],
#     bottom: margin[0]
#   },

$chart SetOptions \
        -title [list text "Course Prerequisites"] \
        -matrix [list \
            x [list data {{"Data Analysis" "Programming" "Algorithms"}}] \
            y [list data {{"1st Year" "2nd Year" "3rd Year" "4th Year"}}] \
            left $m1 \
            right $m1 \
            top $m0 \
            bottom $m0 \
        ]

$chart Add "graphSeries" -coordinateSystem "matrix" \
                         -edgeSymbol [list {none arrow}] \
                         -symbolSize 15 \
                         -links [list \
                             {source 1 target 0} \
                             {source 2 target 0} \
                             {source 3 target 0} \
                             {source 4 target 3} \
                             {source 4 target 2} \
                             {source 5 target 1} \
                             {source 6 target 3} \
                         ] \
                         -data [list \
                             [list "Programming"   "1st Year" 1 "Intro to Computer Science"] \
                             [list "Data Analysis" "2nd Year" 1 "Intro to Data Analysis"] \
                             [list "Algorithms"    "2nd Year" 1 "Intro to Algorithms"] \
                             [list "Programming"   "2nd Year" 1 "Advanced Programming"] \
                             [list "Algorithms"    "4th Year" 1 "Data Structures\nand Algorithms"] \
                             [list "Data Analysis" "3rd Year" 1 "Statistics for Data Analysis"] \
                             [list "Programming"   "3rd Year" 1 "Software Development"] \
                         ] \
                         -label [list \
                             show "True" \
                             formatter [ticklecharts::jsfunc new {function (params) {return params.data[3];}}] \
                             color "#555" \
                             borderWidth 0 \
                             fontSize 15 \
                             fontWeight "bold" \
                             offset [list {0 -15}] \
                             verticalAlign "bottom" \
                         ] \
                         -lineStyle {color "#9af" width 2 opacity 1}

$chart Add "graphic" -elements [list \
    [list \
        type text \
        x [expr {($width / 4.0) * 2.5 + $m1}] \
        y [expr {$m0 - 15}] \
        style {
            text "Course Categories"
            textAlign "center"
            textVerticalAlign "bottom"
            fontSize 18
            fontWeight "bold"
            fill "#333"
        } \
    ] \
    [list \
        type text \
        x [expr {$m1 - 15}] \
        y [expr {($height / 5.0) * 3 + $m0}] \
        rotation [expr {$pi / 2}] \
        style {
            text "Course Categories"
            textAlign "center"
            textVerticalAlign "bottom"
            fontSize 18
            fontWeight "bold"
            fill "#333"
        } \
    ] \
]

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -outfile [file join $dirname $fbasename.html] -title $fbasename