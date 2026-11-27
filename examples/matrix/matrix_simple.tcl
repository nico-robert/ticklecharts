lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

set chart [ticklecharts::chart new]

$chart SetOptions -tooltip {position top} \
                  -visualMap {
                    type "continuous"
                    min 0
                    max 80
                    top "middle"
                    dimension 2
                    calculable "True"
                } \
                -matrix {
                    x {
                        dataItem {
                            {
                                value "A"
                                children {
                                    "A1"
                                    "A2"
                                    {
                                        value "A3"
                                        children {"A31" "A32"}
                                    }
                                }
                            }
                        }
                    }
                    y {
                        data {{U V}}
                    }
                    top 150
                    bottom 150
                }

$chart Add "heatmapSeries" -name "Punch Card" \
                           -data {
                                {A1 U 10}
                                {A1 V 20}
                                {A2 U 30}
                                {A2 V 40}
                                {A31 U 50}
                                {A3 V 60}
                            } \
                           -label {show true} \
                           -coordinateSystem "matrix"

set fbasename [file rootname [file tail [info script]]]
set dirname [file dirname [info script]]

$chart Render -title "Magic ticklEcharts..." \
              -outfile [file join $dirname $fbasename.html]