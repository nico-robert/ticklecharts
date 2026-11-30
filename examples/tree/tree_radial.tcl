lappend auto_path [file dirname [file dirname [file dirname [file dirname [file normalize [info script]]]]]]

# v1.0 : Initial example
# v2.0 : Update example with the new 'Add' method for chart series.
# v3.0 : Load exact 'tls' package version for Tcl8.6 according to my env.

# source all.tcl
if {[catch {package present ticklecharts}]} {package require ticklecharts}

try {
    # https://wiki.tcl-lang.org/page/HTTPS
    #
    package require http 2
    if {[catch {package require -exact tls 1.7.22}]} {
        if {[catch {package require tls 2.0}]} {
            package require tls 1.7
        }
    }
    package require json

    http::register https 443 [list ::tls::socket -autoservername true]
    set token [http::geturl https://raw.githubusercontent.com/apache/echarts-examples/gh-pages/public/data/asset/data/flare.json]

    set htmldata [::http::data $token]
    set datajson [json::json2dict $htmldata]

    set chart [ticklecharts::chart new]

    $chart SetOptions -tooltip {trigger "item" triggerOn "mousemove"}
                
    $chart Add "treeSeries" -top "18%" -bottom "14%" -layout "radial" -symbol "emptyCircle" -symbolSize 7 -initialTreeDepth 3 \
                            -emphasis {focus "descendant"} \
                            -data [list $datajson]

    set fbasename [file rootname [file tail [info script]]]
    set dirname [file dirname [info script]]

    $chart Render -outfile [file join $dirname $fbasename.html] -title $fbasename -width 1500px -height 1500px

} on error {result options} {
    puts stderr "[info script] : $result"
}

