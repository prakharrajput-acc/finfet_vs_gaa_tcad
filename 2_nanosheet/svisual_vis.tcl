# ---------- Plot the two nanosheet Id-Vg curves and send the results to the Workbench table ----------
#setdep @previous@

set N    @node@
set Vdd  0.7      ;# supply voltage (V)                               [Leti]
set VdL  0.05     ;# low drain voltage (V)
set Weff 0.2298   ;# gate width (um): 3 sheets x 2 x (32 nm + 6.3 nm)  [Leti sizes]
set Ith  1e-7     ;# current (A/um) that defines Vt, same as in my 28 nm project

# ---------- 1. Load the curves and plot them (current of all 3 sheets together) ----------
if {[lsearch [list_plots] Plot_IdVg] == -1} {
  create_plot -1d -name Plot_IdVg
}
select_plots Plot_IdVg

foreach {tag color label} {Lin blue "Vd = 0.05 V" Sat red "Vd = 0.7 V"} {
  load_file IdVg${tag}_n@node|sdevice@_des.plt -name PLT_${tag}($N)
  create_curve -name IdVg${tag}($N) -dataset PLT_${tag}($N) \
    -axisX "gate OuterVoltage" -axisY "drain TotalCurrent"
  set_curve_prop IdVg${tag}($N) -label $label -color $color -line_style solid -line_width 3
  set Vg($tag) [get_variable_data "gate OuterVoltage" -dataset PLT_${tag}($N)]
  # Results use current per um of gate width, so divide the device current by Weff
  set Id($tag) {}
  foreach i [get_variable_data "drain TotalCurrent" -dataset PLT_${tag}($N)] {
    lappend Id($tag) [expr {$i / $Weff}]
  }
}
set_axis_prop -axis x -title "Gate Voltage (V)" -type linear
set_axis_prop -axis y -title "Drain Current of 3 sheets (A)" -type log
set_plot_prop -title "Id-Vg, nanosheet, Lg = 16 nm" -show_grid -show_legend

# ---------- 2. Two small helpers (straight lines on a log-current plot) ----------
# Current at a given gate voltage
proc currentAt {vList iList v} {
  set last [expr {[llength $vList] - 1}]
  for {set k 0} {$k < $last} {incr k} {
    set v1 [lindex $vList $k]
    set v2 [lindex $vList [expr {$k + 1}]]
    if {$v2 > $v1 && $v >= $v1 - 1e-6 && $v <= $v2 + 1e-6} {
      set a [expr {log(abs([lindex $iList $k]) + 1e-30)}]
      set b [expr {log(abs([lindex $iList [expr {$k + 1}]]) + 1e-30)}]
      return [expr {exp($a + ($b - $a) * ($v - $v1) / ($v2 - $v1))}]
    }
  }
  return "x"
}
# Gate voltage where the current first rises through a given value
proc voltageAt {vList iList i} {
  set last [expr {[llength $vList] - 1}]
  for {set k 0} {$k < $last} {incr k} {
    set i1 [expr {abs([lindex $iList $k]) + 1e-30}]
    set i2 [expr {abs([lindex $iList [expr {$k + 1}]]) + 1e-30}]
    if {$i1 < $i && $i2 >= $i} {
      set v1 [lindex $vList $k]
      set v2 [lindex $vList [expr {$k + 1}]]
      return [expr {$v1 + ($v2 - $v1) * (log($i) - log($i1)) / (log($i2) - log($i1))}]
    }
  }
  return "x"
}
# Print one result; Workbench reads lines that start with DOE:
# If a value could not be found, x is shown instead of a wrong number
proc report {name fmt expression} {
  if {[catch {uplevel 1 [list expr $expression]} value] || [catch {format $fmt $value} text]} {
    set text "x"
  }
  puts "DOE: $name $text"
}

# ---------- 3. Extract ----------
# Swing is read between 1 and 10 nA/um, one factor of ten in current
foreach tag {Lin Sat} {
  set Vt($tag) [voltageAt $Vg($tag) $Id($tag) $Ith]
  set Va($tag) [voltageAt $Vg($tag) $Id($tag) 1e-9]
  set Vb($tag) [voltageAt $Vg($tag) $Id($tag) 1e-8]
}
set Ioff [currentAt $Vg(Sat) $Id(Sat) 0.0]
set Ion  [currentAt $Vg(Sat) $Id(Sat) $Vdd]

report VtLin_mV   %.1f {1000.0 * $Vt(Lin)}
report VtSat_mV   %.1f {1000.0 * $Vt(Sat)}
report DIBL_mV_V  %.1f {1000.0 * ($Vt(Lin) - $Vt(Sat)) / ($Vdd - $VdL)}
report SSlin      %.1f {1000.0 * ($Vb(Lin) - $Va(Lin))}
report SSsat      %.1f {1000.0 * ($Vb(Sat) - $Va(Sat))}
report Ioff_nA    %.4f {1e9 * $Ioff}
report Ion_uA     %.1f {1e6 * $Ion}
# Current of the whole device; compare it with 2 fins, which fill the same 32 nm
report IonStack_uA %.2f {1e6 * $Ion * $Weff}
