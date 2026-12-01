# ticklEcharts

Tcl wrapper around [Apache ECharts](https://echarts.apache.org/en/index.html).

![Chart gallery](images/all.svg)

## Dependencies

`huddle` package from [Tcllib](https://core.tcl-lang.org/tcllib/doc/trunk/embedded/index.md)

### Optional packages
- _critcl_: speeds up **huddle/ehuddle** procedures with C code (see [Performance](#performance))
- _websocket_: required by `SnapShot` to capture an image (see [Image](#image))
- _tsb_: displays charts in **Taygete Scrap Book** with `RenderTsb` (see [Demo](examples\tsb\README.md))
- _tcljupyter_: displays charts in **Jupyter Notebook** with `RenderJupyter` (see [Demo](examples\notebook\README.md))

## Quick Start

```tcl
package require ticklecharts

set chart [ticklecharts::chart new]

$chart Xaxis -data [list {Mon Tue Wed Thu Fri Sat Sun}]
$chart Yaxis
$chart Add "lineSeries" -data [list {150 230 224 218 135 147 260}]

$chart Render
```
![Basic line chart](images/line_basic_chart.svg)

Step by step:

```tcl
# Initializes a new 2D Chart Class
set chart [ticklecharts::chart new]
```
### Chart arguments
| args     | Description | Default value
| ------   | ------      | ------
| _-theme_ | Theme name  | `custom` (possible values: vintage, westeros, wonderland, dark, v5)

```tcl
# Adds the X axis with its values.
$chart Xaxis -data [list {Mon Tue Wed Thu Fri Sat Sun}]

# Adds the Y axis.
$chart Yaxis

# Adds data for line series.
$chart Add "lineSeries" -data [list {150 230 224 218 135 147 260}]
```
> [!IMPORTANT]
> `-data` _property_ should be a list of lists `[list {...}]`

```tcl
# Export chart to HTML file
$chart Render
```
### Render arguments
| args           | Description             | Default value
| ------         | ------                  | ------
| _-title_       | HTML title page         | `"ticklEcharts !!!"`
| _-width_       | Container's width       | `"900px"`
| _-height_      | Container's height      | `"500px"`
| _-renderer_    | canvas or svg           | `"canvas"`
| _-jschartvar_  | Variable name chart     | `chart_[uuid]`
| _-divid_       | Name container's ID     | `id_[uuid]`
| _-outfile_     | Full path HTML file     | `'./render.html'`
| _-jsecharts_   | Script echarts.js       | `https://cdn.jsdelivr.net/...`
| _-jsvar_       | Variable name option    | `option_[uuid]`
| _-script_      | Extra JS script         | `'null'` (see `Add script` section)
| _-class_       | Specify container's CSS | `"chart-container"`
| _-style_       | Inline style            | `"width:'-width'; height:'-height'"`
| _-template_    | File or string template | `'file'` (template.tmpl)

```tcl
# Example properties:
$chart Render -width "1200px" -height "800px" -renderer "svg"
```
## Data series

`-data` (y values only):
```tcl
# Example for lineSeries
$chart Add "lineSeries" -data [list {150 230 224 218 135 147 260}]
$chart Yaxis
```
`-data` (x, y):
```tcl
# Example for lineSeries
$chart Add "lineSeries" -data [list {Mon 150} {Tue 230} {Wed 224} {... ...}]
# Mon = X category
# 150 = Y value
# Please note: X data is not included.
$chart Xaxis
$chart Yaxis
```
`-dataItem`:
```tcl
# Example for lineSeries
# Additional options are supported, see ticklecharts::lineItem in options.tcl
$chart Add "lineSeries" -dataItem {
    {name "Mon" value 150}
    {name "Tue" value 230}
    {name "Wed" value 224}
    {name "Thu" value 218}
    {name "Fri" value 135}
    {name "Sat" value 147}
    {name "Sun" value 260}
}
```
`-dataset`:
```tcl
set data(0) {
    {"Day" "Mon" "Tue" "Wed" "Thu" "Fri" "Sat" "Sun"}
    {"value" 150 230 224 218 135 147 260}
}

# Init dataset class.
# Note: Starting from version '2.6', it is possible
# to add several 'items' like this:
# > [list [list source $data(0) sourceHeader "True"] [list source $data(1) ...]]
set obj [ticklecharts::dataset new [list source $data(0) sourceHeader "True"]]

# Add '$obj' to dataset property.
$chart SetOptions -dataset $obj
# Add line series.
$chart Xaxis
$chart Yaxis
$chart Add "lineSeries" -seriesLayoutBy "row"
```
## Useful methods

1. Get default _options_ according to a `key` (name of procedure):
```tcl
# e.g. for series:
$chart getOptions -series lineSeries
# e.g. for axis:
$chart getOptions -axis X
# e.g. for global options:
$chart getOptions -globalOptions ; # no value required
# Get all options for 'title':
$chart getOptions -option title
# output:
 id                -minversion 5  -validvalue {}                      -type str|null    -default "nothing"
 show              -minversion 5  -validvalue {}                      -type bool        -default "True"
 text              -minversion 5  -validvalue {}                      -type str|null    -default "nothing"
 link              -minversion 5  -validvalue {}                      -type str|null    -default "nothing"
 target            -minversion 5  -validvalue formatTarget            -type str         -default "blank"
 textStyle         -minversion 5  -validvalue {}                      -type dict|null
   color                -minversion 5  -validvalue formatColor          -type str.t|jsfunc|null -default $color
   fontStyle            -minversion 5  -validvalue formatFontStyle      -type str               -default "normal"
   fontWeight           -minversion 5  -validvalue formatFontWeight     -type str.t|num.t|null  -default $fontWeight
   fontFamily           -minversion 5  -validvalue {}                   -type str               -default "sans-serif"
   fontSize             -minversion 5  -validvalue {}                   -type num.t|null        -default $fontSize
   # (...)
   textShadowColor      -minversion 5  -validvalue formatColor          -type str               -default "transparent"
   textShadowBlur       -minversion 5  -validvalue {}                   -type num               -default 0
   textShadowOffsetX    -minversion 5  -validvalue {}                   -type num               -default 0
   textShadowOffsetY    -minversion 5  -validvalue {}                   -type num               -default 0
   overflow             -minversion 5  -validvalue formatOverflow       -type str|null          -default "null"
   ellipsis             -minversion 5  -validvalue {}                   -type str               -default "..."
   # ...
 subtext           -minversion 5  -validvalue {}                      -type str|null    -default "nothing"
 sublink           -minversion 5  -validvalue {}                      -type str|null    -default "nothing"
# Remaining options omitted for brevity.
```
2. Delete _series_ by index:
```tcl
$chart Add "lineSeries" -data [list {1 2 3 4}]
$chart Add "barSeries"  -data [list {5 6 7 8}]

# Delete bar series:
$chart deleteSeries 1
```
3. Get _JSON_ data:
```tcl
$chart toJSON
```
4. Export _chart_ as HTML fragment:
```tcl
$chart toHTML ?-template ?...
```
5. Add JSON structure:
```tcl
$chart AddJSON $struct ?-parent ?... ; # See '## Structure' section
```
6. Capture an image:
```tcl
$chart SnapShot ?-outfile ?... ; # See '## Image' section
```
7. Display _chart_ in _Jupyter Notebook_:
```tcl
$chart RenderJupyter ?-renderer ?... ; # See examples/notebook/README.md
```
8. Display _chart_ in _Taygete Scrap Book_:
```tcl
$chart RenderTsb ?-renderer ?... ; # See examples/tsb/README.md
```

## Add extra JS script, variable, etc.

**Add a JavaScript function:**

The `ticklecharts::jsfunc` class lets you insert a function directly into the `JSON` data:

```tcl
# Initializes a new jsfunc class and inserts
# a 'JS function' as argument:
set js [ticklecharts::jsfunc new {
        function (value, index) {
            return value + ' (C°)';
        }
    }
]

# Add $js variable to 'formatter' property.
$chart Xaxis -axisLabel [subst {
    show "True"
    margin 8
    formatter $js
    showMinLabel "null"
    # ...
}]
$chart toJSON
```
**Output:**
```js
"axisLabel": {
  "show": true,
  "margin": 8,
  "formatter": function (value, index) {
    return value + ' (C°)';
  },
  "showMinLabel": null,
  // ...
}
```
> [!NOTE]
> In most cases `formatter` accepts a _JavaScript function_, but in some cases it supports a
> [string template](https://echarts.apache.org/en/option.html#grid.tooltip.formatter) such as `'{b0}: {c0}<br />{b1}: {c1}'`.

There are two ways to write a string template:

- Encapsulate the string with braces and quotes: `{"{b0}: {c0}<br />{b1}: {c1}"}`
- Use the `ticklecharts::eString` _class_: `new estr "{b0}: {c0}<br />{b1}: {c1}"`

**Add script, variable, etc.:**

Combined with the `Render` method and the `-script` property, you can add JavaScript elements to the HTML template file.
Depending on where you want to insert them, three optional arguments are supported:

- `-start`: To place your element at the beginning of the file.
- `-end`: To place your element at the end of the file.
- `-header`: To place your element in the file header.

```tcl
# Adds a variable at the start:
set var [ticklecharts::jsfunc new {
        var maskImage = new Image();
        maskImage.src = './logo.png';
    } -start
]

# Adds a header script:
set header [ticklecharts::jsfunc new {
        <script type="text/javascript" src="tcl.js"></script>
    } -header
]
# Note: Inserting a script, variable, etc. in the HTML file is
# based on a search for a string in the template. If this string
# is not found, an error is generated.
$chart Render -title "Example jsfunc class" -script [list [list $var $header]]
```
**Output:**
```html
<!DOCTYPE html>
<html>
  <head>
    <meta charset="UTF-8">
    <title>Example jsfunc class</title>
    <script type="text/javascript" src="echarts.min.js"></script>
    <!-- -header <script>...</script> -->
    <script type="text/javascript" src="tcl.js"></script>
  </head>
  <body>
    <div id="main" class="chart-container" style="width:900px; height:500px;"></div>
    <script>
        var chart = echarts.init(document.getElementById('main'), null, {renderer: 'canvas'});
        // -start script...
        var maskImage = new Image();
        maskImage.src = './logo.png';
        var option = {
            "backgroundColor": "rgba(0,0,0,0)",
            "color": [
              // ...
            ],
            "maskImage": maskImage,
            // ...
        }
    </script>
  </body>
</html>
```

## Performance

Since version **2**, some _huddle/ehuddle_ procedures can be replaced by functions written in C with the help of [critcl](https://andreas-kupries.github.io/critcl/).

The `critcl` package must be available, and the `ticklecharts::eHuddleCritcl` command must be called with a valid Tcl boolean value.
If you are processing large amounts of data and want to gain speed, this command can be useful. Here is how to use it:
```tcl
package require ticklecharts

# Load critcl package
# Note: A warning message may be displayed on your console
# if there was a problem compiling or loading critcl package
ticklecharts::eHuddleCritcl True
```
> [!NOTE]
> There is no advantage to using this command with small data sets.
> With Tcl 9, `critcl` version 3.3 or higher is required.

## Type substitution

Since version **3.1**, two new classes have been introduced. They allow string and list values to be substituted.
In some cases, it is difficult to find the type of a variable, since everything is considered to be a string in `Tcl`.
These two classes get around the problem (partly):
 - `ticklecharts::eString`
 - `ticklecharts::eList`

_See [line_eList.tcl](examples/line/line_eList.tcl) and the `line and bar mixed` demo to understand why these classes were implemented for certain cases_.

Since version **3.2.3**, when the default type is `list.d`, it can be replaced by the `list.s` or `list.n` ehuddle type.
This improves performance by avoiding the need to scan the list to find the type of data. For example, the default type
for `Xaxis.data` is `list.d`, so this property can be written as follows:
```tcl
# Note: If you are sure that the X data is of type 'string', you can replace
# -data [list {...}] property by:
$chart Xaxis -data [new elist.s {...}]
```
## Structure

Since version **3.2.4**, it is possible to construct your own `JSON`, and a new `eStruct` class has been added
for this purpose. The idea is to give the user the choice of building their own structure.

```tcl
# The keys must be typed (str, struct, bool...).
# Be careful, input data is not verified, you have control.
new estruct myStruct {
    key1:num    "number value"
    key2:str    "string value"
    key3:list.n "list of numbers"
    key4:bool   "boolean value"
    key5:...    "..."
}
# Optional argument to 'AddJSON' method:
# '-parent' (with or without index).
# With this optional argument, we can add our structure to a specific location.
$chart AddJSON $myStruct ?-parent ?key1(?index).?key2(?index)
```
_See [line_build_your_own_JSON.tcl](examples/line/line_build_your_own_JSON.tcl) for a more detailed example_.

## Image

Since version **3.2.4**, if `Chromium` (web browser) is installed, it is possible to capture an image
via the `Chrome DevTools Protocol`. The returned image is either a `*.(png|svg)` file or data in `base64` format.

_Dependencies_: `websocket` package from [Tcllib](https://core.tcl-lang.org/tcllib/doc/trunk/embedded/index.md)

### SnapShot arguments
| args                 | Description                  | Default value
| ------               | ------                       | ------
| _-address_           | Local address                | `"127.0.0.1"`
| _-exe_               | Full path executable         | `"/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"`
| _-html_              | HTML fragment                | `"nothing"`
| _-renderer_          | base64, png or svg           | `"png"`
| _-outfile_           | Full path file               | `"./render.(png\|svg)"`
| _-excludecomponents_ | Excluded components          | `"nothing"` (List e.g. `['toolbox', 'title', '...']`)
| _-timeout_           | Time to execute JS function  | `400` (milliseconds)

```tcl
# Note: Animations must be disabled, which is not the case by default.
$chart SetOptions -animation "False"
# ...
$chart SnapShot -timeout 600 ; # Returns full path '*.png' file

# Example with 'html' fragment on Windows:
#
# Export '$chart' as HTML fragment.
set html [$chart toHTML]
# Note: A full path should be specified if 'msedge.exe' is not included in 'env(PATH)'.
$chart SnapShot -exe "msedge.exe" -html $html -renderer "base64"

# For 'svg' renderer it's important to set the '-renderer' property
# to 'svg' in 'toHTML' method.
set html [$chart toHTML -renderer "svg"]
$chart SnapShot -renderer "svg" -html $html
# ...
```
> [!NOTE]
> - A temporary file is created when the command is executed (this may change in future versions of `ticklEcharts`).
> - The `SnapShot` method is not compatible with the `chart3D` class.
> - Highly unstable: it depends on the installed version of `Chromium`.
> - Since version **3.2.8**, an effort has been made to improve the debugging process and
>   to take advantage of the `Chrome DevTools Protocol` with the `websocket` package.

## Global variables

```tcl
package require ticklecharts

# Set theme with global variable
# Or with class: ticklecharts::(Gridlayout|chart|timeline|chart3D) new -theme "vintage"
set ::ticklecharts::theme "vintage" ; # default "custom"

# Minimum properties:
# Only write values that are defined in the *.tcl file. (Benefit: performance + minifying your HTML files)
# Be careful, properties in the *.tcl file must be implicitly marked.
set ::ticklecharts::minProperties "True" ; # default "False"

# Output 'render.html' full path to stdout.
set ::ticklecharts::htmlstdout "False" ; # default "True"

# Google API Key
# Note: To use the Google map API 'gmap' a valid key is required.
set ::ticklecharts::keyGMAPI "??" ; # Please replace '??' with your own API key.

# Set versions for JS scripts.
# Note: The version number (@X.X.X) should be present in the JS path.
# If no pattern matches, the script path is left unchanged.
set ::ticklecharts::echarts_version "X.X.X" ; # Echarts version
set ::ticklecharts::gl_version      "X.X.X" ; # Echarts GL version
set ::ticklecharts::gmap_version    "X.X.X" ; # gmap version
set ::ticklecharts::wc_version      "X.X.X" ; # wordcloud version

# Verify if a URL exists when Echarts version changed.
set ::ticklecharts::checkURL "True" ; # default "False"
```
_All the above variables can be modified in the `ticklecharts.tcl` file_.

## Examples

See the **[examples](/examples)** folder for all demos (from [Apache Echarts examples](https://echarts.apache.org/examples/en/index.html)).

![line and bar mixed](images/line_and_bar_mixed.svg)
```tcl
# line + bar on same canvas.
package require ticklecharts

# Initializes a new 2D Chart Class.
set chart [ticklecharts::chart new]

# Set options
$chart SetOptions -tooltip {show True trigger "axis" axisPointer {type "cross" crossStyle {color "#999"}}} \
                  -grid {left "3%" right "4%" bottom "3%" containLabel "True"} \
                  -legend {}

$chart Xaxis -data [list {"Mon" "Tue" "Wed" "Thu" "Fri" "Sat" "Sun"}] \
             -axisPointer {type "shadow"}

# Encapsulates the string with braces + quotes or use 'ticklecharts::eString'
# class for 'formatter' property (See '## Add extra JS script, variable, etc.' section).
$chart Yaxis -name "Precipitation" -position "left" -min 0 -max 250 -interval 50 \
                                   -axisLabel {formatter {"{value} ml"}}
$chart Yaxis -name "Temperature"   -position "right" -min 0 -max 25  -interval 5 \
                                   -axisLabel [list formatter [new estr "{value} °C"]]

# Add bars series.
$chart Add "barSeries" -name "Evaporation" \
                       -data [list {2.0 4.9 7.0 23.2 25.6 76.7 135.6 162.2 32.6 20.0 6.4 3.3}]

$chart Add "barSeries" -name "Precipitation" \
                       -data [list {2.6 5.9 9.0 26.4 28.7 70.7 175.6 182.2 48.7 18.8 6.0 2.3}]

# Add line series.
$chart Add "lineSeries" -name "Temperature" \
                        -yAxisIndex 1 \
                        -data [list {2.0 2.2 3.3 4.5 6.3 10.2 20.3 23.4 23.0 16.5 12.0 6.2}]

# Output
$chart Render
```
![line, bar and pie layout](images/line_bar_pie_layout.svg)
```tcl
# Layout: bar + line + pie charts in a single page
package require ticklecharts

# Shared color palette (indigo, teal, amber, rose, violet)
set palette [list {"#5470c6" "#2ec4b6" "#ffb84d" "#ef6f8b" "#9b7ede"}]

# Y-axis / label formatter : 120 -> "120k"
set js [ticklecharts::jsfunc new {function (value, index) { return value + 'k'; }}]

# Vertical gradients for the line areas
set grad1 [ticklecharts::jsfunc new {new echarts.graphic.LinearGradient(0, 0, 0, 1, [
    {offset: 0, color: "rgba(84, 112, 198, 0.55)"},
    {offset: 1, color: "rgba(84, 112, 198, 0.02)"}])}]
set grad2 [ticklecharts::jsfunc new {new echarts.graphic.LinearGradient(0, 0, 0, 1, [
    {offset: 0, color: "rgba(46, 196, 182, 0.45)"},
    {offset: 1, color: "rgba(46, 196, 182, 0.02)"}])}]

set months {Jan Feb Mar Apr May Jun Jul}
set revenue {120 132 101 154 190 230 255}
set profit  {40 55 38 70 92 120 138}

# --- Line chart (bottom left)
set line [ticklecharts::chart new]
$line SetOptions -title   {text "Monthly performance" left "5%" top "54%"} \
                 -tooltip {trigger "axis"} \
                 -legend  [list data [list {Revenue Profit}] top "56%" left "30%"] \
                 -color   $palette
$line Xaxis -data [list $months] -boundaryGap "False"
$line Yaxis -axisLabel [list formatter $js] -splitLine {lineStyle {type "dashed"}}
$line Add "lineSeries" -name "Revenue" -data [list $revenue] \
                       -smooth "True" -symbolSize 7 \
                       -itemStyle [list color "#5470c6"] \
                       -lineStyle [list width 3 color "#5470c6"] \
                       -areaStyle [list color $grad1]
$line Add "lineSeries" -name "Profit" -data [list $profit] \
                       -smooth "True" -symbolSize 7 \
                       -itemStyle [list color "#2ec4b6"] \
                       -lineStyle [list width 3 color "#2ec4b6"] \
                       -areaStyle [list color $grad2]

# --- Bar chart (top left)
set bar [ticklecharts::chart new]
$bar SetOptions -title   {text "Sales by product" left "5%" top "2%"} \
                -tooltip {trigger "axis" axisPointer {type "shadow"}} \
                -legend  [list data [list {"Last year" "This year"}] top "2%" left "30%"] \
                -color   $palette
$bar Xaxis -data [list {"Product A" "Product B" "Product C" "Product D" "Product E"}]
$bar Yaxis -axisLabel [list formatter $js] -splitLine {lineStyle {type "dashed"}}

$bar Add "barSeries" -name "Last year" -data [list {50 62 80 120 30}] \
                     -itemStyle [list color "#5470c6" borderWidth 0 borderRadius [list {5 5 0 0}]] -barWidth "28%"
$bar Add "barSeries" -name "This year" -data [list {68 85 95 140 52}] \
                     -itemStyle [list color "#2ec4b6" borderWidth 0 borderRadius [list {5 5 0 0}]] -barWidth "28%"

# --- Pie chart (right)
set pie [ticklecharts::chart new]
$pie SetOptions -title   {text "Programming languages" left "75%" top "2%" textAlign "center"} \
                -tooltip {trigger "item"} \
                -legend  {bottom "4%" left "62%"} \
                -color   $palette
$pie Add "pieSeries" -name "Usage" -radius [list {"45%" "70%"}] \
                     -itemStyle {borderRadius 10 borderColor "#fff" borderWidth 3} \
                     -label     {show "False" position "center"} \
                     -emphasis  {label {show "True" fontSize 22 fontWeight "bold"}} \
                     -labelLine {show "False"} \
                     -dataItem {
                        {value 1048 name "C++"} 
                        {value 735 name "Tcl"} 
                        {value 580 name "Javascript"} 
                        {value 484 name "Python"} 
                        {value 300 name "C"}
                    }

# --- Layout
set layout [ticklecharts::Gridlayout new]
$layout Add $bar  -top "12%" -bottom "58%" -width "40%" -left "5%"
$layout Add $line -top "64%" -bottom "8%" -width "40%" -left "5%"
$layout Add $pie  -center [list {75% 50%}]

$layout Render
```

## Supported charts and options

**Global options:**
- [x] title
- [x] legend
- [x] grid
- [x] grid3D
- [x] xaxis
- [x] xaxis3D
- [x] yaxis
- [x] yaxis3D
- [x] zaxis3D
- [x] polar
- [x] radiusAxis
- [x] angleAxis
- [x] radar
- [x] dataZoom
- [x] visualMap
- [x] tooltip
- [x] axisPointer
- [x] toolbox
- [x] brush
- [x] geo
- [x] parallel
- [x] parallelAxis
- [x] singleAxis
- [x] timeline
- [x] graphic
- [x] calendar
- [x] dataset
- [x] aria
- [x] globe
- [x] matrix (v6+)

**Series:**
- [x] line
- [x] line3D
- [x] lines3D
- [x] bar
- [x] bar3D
- [x] pie
- [x] scatter
- [x] scatter3D
- [x] effectScatter
- [x] radar
- [x] tree
- [x] treemap
- [x] sunburst
- [x] boxplot
- [x] candlestick
- [x] heatmap
- [x] map
- [x] parallel
- [x] lines
- [x] graph
- [x] sankey
- [x] surface (3D)
- [x] funnel
- [x] gauge
- [x] pictorialBar
- [x] themeRiver
- [ ] custom (see note below)
- [x] wordCloud
- [x] chord (v6+)

> [!NOTE]
> The _custom_ series contains a lot of JavaScript code, and I don't think it is worth implementing in this package.
> If you are interested, please open an issue on the GitHub issue tracker.

## License

[MIT](LICENSE).

## Change log

See detailed [changes](CHANGELOG.md) for each release.