########################################################################
#
# Copyright 2025 IHP PDK Authors
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#    https://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
########################################################################

#----------------------------------------------------------------
# Drawn capacitor routines.  There is no capacitor device in the
# SG13CMOS5L process (not counting MOScaps and varactors, which
# are not considered capacitors by the device generator scripts).
# So capacitor layouts are created by interdigitating metal
# fingers, which yields the highest capacitance per unit area
# for metals 1 to 4.  TopMetal1 (metal 5 in magic) is practically
# useless as a capacitor and is not considered.  Layouts have
# been analyzed for parasitics and an approximate equation
# obtained for the capacitance per unit area given a specific
# metal stack.
#
# "square" is enabled by default so that reading the device from
# a netlist calculates w and l from the value and produces a
# square capacitor.
#----------------------------------------------------------------

proc sg13cmos5l::cap_cmomf_defaults {} {
    return {w 2.00 l 2.00 value 9.28 class capacitor \
		mmin metal1 mmax metal4 square 1 subblock 0 \
		lmin 2.00 wmin 2.00 lmax 100.0 wmax 100.0}
}

proc sg13cmos5l::cap_cmomi_defaults {} {
    return {w 2.00 l 2.00 value 9.28 class capacitor \
		mmin metal1 mmax metal4 square 1 subblock 0 \
		feed double lmin 2.00 wmin 2.00 lmax 100.0 wmax 100.0}
}

#----------------------------------------------------------------
# Recalculate capacitor values from GUI entries.
# Recomputes W/L and Value as long as 2 of them are present
# (To be completed)
#----------------------------------------------------------------

proc sg13cmos5l::cap_momf_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [lsearch $metallist $mmin]
    set mmaxidx [lsearch $metallist $mmax]

    set areacap 0.305
    if {$mminidx == 0} {set areacap 0.372}
    for {set i [expr {$mminidx + 1}]} {$i <= $mmaxidx} {incr i} {
	set areacap [expr {$areacap + 0.305}]
    }

    switch  $field {
	value { 
	    if {$square == 1} {
		# If cap is square, then update both w and l.
		set wlval [expr {sqrt($value / $areacap)}]
		set w [format "%.3f" $wlval]
		set l [format "%.3f" $wlval]
	    } else {
		# Otherwise, keep w and update l.
		set area [expr {$value / $areacap}]
		set lval [expr {$area / $w}]
		set l [format "%.3f" $lval]
	    }
	}
	mmax -
	mmin -
	l -
	w   {
	    # Update value based on new width, length, or metal stack
	    set captotal [expr {$areacap * $w * $l}]
	    set value [format "%.3f" $captotal]
	}
    }

    # Note:  mmin and mmax never get modified automatically.
    dict set parameters value $value
    dict set parameters w $w
    dict set parameters l $l

    return $parameters
}

proc sg13cmos5l::cap_momi_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [lsearch $metallist $mmin]
    set mmaxidx [lsearch $metallist $mmax]

    # Values taken from sg13cmos5l_pycell_lib/ihp/cap_cmomi_code.py
    set areacap 0.28
    for {set i [expr {$mminidx + 1}]} {$i <= $mmaxidx} {incr i} {
	set areacap [expr {$areacap + 0.27}]
    }

    # Parameters for _model_C_fF() from cap_cmomi_code.py
    set uc_x 0.840
    set uc_y 0.890
    set t_bar 0.21

    switch  $field {
	value { 
	    # Given a new "value", calculate "w" and "l".  Reverse
	    # calculations provided by Claude Opus 5.5 based on the
	    # forward calculations.

	    if {$feed == "double"} {
		set kf 0.152
		set k0 0.0
	    } elseif {$feed == "same"} {
		set kf 0.1625
		set k0 0.0916
	    } else {
		set kf 0.0
		set k0 0.0
	    }
	    # Remove the part of the capacitance independent of L and W
	    set cnet [expr {max(0.0, $value - $k0 - 2.0 * $kf * $t_bar)}]

	    if {$square == 1} {
		# If cap is square, then update both w and l.
		set s [expr {(sqrt($kf * $kf + 4.0 * $areacap * $cnet) - $kf) \
				/ (2.0 * $areacap)}]
		set nx [expr {max(1, round($s / $uc_x))}]
		set l [expr {$nx * $uc_x}]
		# Choose ny to best hit the target, given the rounded nx
		set ny [expr {max(1, round($cnet / ($uc_y * ($areacap * $l + $kf))))}]
		set w [expr {$ny * $uc_y}]

		set w [format "%.3f" $w]
		set l [format "%.3f" $l]
	    } else {
		# Otherwise, keep l and update w.
	 	set nx [expr {max(1, int($l / $uc_x + 1e-6))}]
		set lq [expr {$nx * $uc_x}]
		set ny [expr {max(1, round($cnet / ($uc_y * ($areacap * $lq + $kf))))}]
		set w [expr {$ny * $uc_y}]

		set w [format "%.3f" $w]
	    }
	}
	feed -
	mmax -
	mmin -
	l -
	w   {
	    # Update value based on new width, length, metal stack, or feed
	    # Implements _model_C_fF() from cap_cmomi_code.py
	    set nx [expr {max(1, int($l / $uc_x + 1e-6))}]
	    set ny [expr {max(1, int($w / $uc_y + 1e-6))}]
	    set cactive [expr {$areacap * ($nx * $uc_x) * ($ny * $uc_y)}]
	    set pad_len [expr {$ny * $uc_y + 2 * $t_bar}]
	    if {$feed == "double"} {
		set value [expr {$cactive + 0.152 * $pad_len}]
	    } elseif {$feed == "same"} {
		set value [expr {$cactive + 0.1625 * $pad_len + 0.0916}]
	    } else {
		set value $cactive
	    }
	}
    }

    # Note:  mmin and mmax never get modified automatically.
    dict set parameters value [format "%.4f" $value]
    dict set parameters w $w
    dict set parameters l $l

    return $parameters
}

#----------------------------------------------------------------
# Capacitor defaults:
#----------------------------------------------------------------
#  w        Width of drawn cap
#  l        Length of drawn cap
#  mmin	    Metal stack lowest metal
#  mmax	    Metal stack highest metal
#  value    Default cap value
#  square   Make square capacitor
#  subblock Put PWELLBLK under device
#
#  (not user-editable)
#
#  wmin   Minimum allowed width
#  lmin   Minimum allowed length
#  wmax   Maximum allowed width
#  lmax   Maximum allowed length
#----------------------------------------------------------------

#----------------------------------------------------------------
# capacitor: Conversion from SPICE netlist parameters to toolkit
#----------------------------------------------------------------

proc sg13cmos5l::cap_convert {device parameters} {
    set pdkparams [dict create]
    dict for {key dvalue} $parameters {
	switch -nocase $key {
	    l -
	    w {
		# Length and width are converted to units of microns
		set dvalue [magic::spice2float $dvalue]
		set dvalue [expr $dvalue * 1e6]
		set dvalue [magic::3digitpastdecimal $dvalue]
		dict set pdkparams [string tolower $key] $dvalue
	    }
	    value {
		# Convert SI units to fF
		set dvalue [magic::spice2float $dvalue]
		set dvalue [* $dvalue 1e15]
		dict set pdkparams [string tolower $key] $dvalue
		# Convert value back to W and L.
		set pdkparams [dict merge [sg13cmos5l::${device}_defaults] $pdkparams]
		if {${device} == "cap_cmomf"} {
		    set pdkparams [sg13cmos5l::cap_momf_recalc value $pdkparams]
		} else {
		    set pdkparams [sg13cmos5l::cap_momi_recalc value $pdkparams]
		}
	    }
	    default {
		# Allow unrecognized parameters to be passed unmodified
		dict set pdkparams $key $dvalue
	    }
	}
    }
    return $pdkparams
}

proc sg13cmos5l::cap_cmomf_convert {parameters} {
    return [cap_convert cap_cmomf $parameters]
}

proc sg13cmos5l::cap_cmomi_convert {parameters} {
    return [cap_convert cap_cmomi $parameters]
}

#----------------------------------------------------------------
# capacitor: Interactively specifies the fixed layout parameters
#----------------------------------------------------------------

proc sg13cmos5l::cap_dialog {device parameters} {
    # Editable fields:      w, l, nx, ny, val
    # Checked fields:  	    square, dummy

    magic::add_entry value "Estimated value (fF)" $parameters
    magic::add_entry l "Length (um)" $parameters
    magic::add_entry w "Width (um)" $parameters

    set sellist {metal1 metal2 metal3 metal4}
    magic::add_selectlist mmin "Bottom metal" $sellist $parameters metal1
    set sellist {metal1 metal2 metal3 metal4}
    magic::add_selectlist mmax "Top metal" $sellist $parameters metal4

    if {[dict exists $parameters square]} {
	magic::add_checkbox square "Square capacitor" $parameters
    }
    if {[dict exists $parameters subblock]} {
	magic::add_checkbox subblock "Add substrate block" $parameters
    }
    if {[dict exists $parameters feed]} {
	set sellist {double same none}
	magic::add_selectlist feed "Feedtype" $sellist $parameters double
    }

    if {$device == "cap_cmomf"} {
	magic::add_dependency sg13cmos5l::cap_momf_recalc $device sg13cmos5l l w mmin mmax value
    } else {
	magic::add_dependency sg13cmos5l::cap_momi_recalc $device sg13cmos5l l w mmin mmax feed value
    }
}

proc sg13cmos5l::cap_cmomf_dialog {parameters} {
    sg13cmos5l::cap_dialog cap_cmomf $parameters
}

proc sg13cmos5l::cap_cmomi_dialog {parameters} {
    sg13cmos5l::cap_dialog cap_cmomi $parameters
}

#----------------------------------------------------------------
# capacitor: Check device parameters for out-of-bounds values
#----------------------------------------------------------------

proc sg13cmos5l::cap_check {devname parameters} {
    # In case wmax and/or lmax are undefined
    set lmax 0
    set wmax 0

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set l [magic::spice2float $l]
    set l [magic::3digitpastdecimal $l] 
    set w [magic::spice2float $w]
    set w [magic::3digitpastdecimal $w] 

    set value   [magic::spice2float $value]

    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [lsearch $metallist $mmin]
    set mmaxidx [lsearch $metallist $mmax]

    if {$value <= 0.0} {
	puts stderr "Capacitor value must be strictly positive!"
	# User entered a bad value;  Recalculate a sane value from W
	if {$devname == "cap_cmomf"} {
	    set parameters [sg13cmos5l::cap_momf_recalc w $parameters]
	} else {
	    set parameters [sg13cmos5l::cap_momi_recalc w $parameters]
	}
    }
    if {$mminidx < 0} {
	puts stderr "Invalid capacitor bottom metal selection!"
	set mminidx 0
	dict set parameters mmin metal1
    }
    if {$mmaxidx < 0} {
	puts stderr "Invalid capacitor top metal selection!"
	set mmaxidx 3
	dict set parameters mmax metal4
    }
    if {$mminidx > $mmaxidx} {
	puts stderr "Capacitor highest metal must be >= lowest metal"
	if {$mmaxidx == 3} {
	    set mminidx [- $mmaxidx 1]
	} else {
	    set mmaxidx [+ $mminidx 1]
	}
	dict set parameters mmax [lindex $metallist $mmaxidx]
	dict set parameters mmin [lindex $metallist $mminidx]
    }

    if {$w < $wmin} {
	puts stderr "Capacitor width must be >= $wmin"
	dict set parameters w $wmin
	set w $wmin
    } 
    if {$l < $lmin} {
	puts stderr "Capacitor length must be >= $lmin"
	dict set parameters l $lmin
	set l $lmin
    } 
    if {($wmax > 0) && ($w > $wmax)} {
	puts stderr "Capacitor width must be <= $wmax"
	dict set parameters w $wmax
	set w $wmax
    } 
    if {($lmax > 0) && ($l > $lmax)} {
	puts stderr "Capacitor length must be <= $lmax"
	dict set parameters l $lmax
	set l $lmax
    } 
    return $parameters
}

proc sg13cmos5l::cap_cmomf_check {parameters} {
    return [sg13cmos5l::cap_check cap_cmomf $parameters]
}

proc sg13cmos5l::cap_cmomi_check {parameters} {
    return [sg13cmos5l::cap_check cap_cmomi $parameters]
}

#---------------------------------------------------------
# Capacitor:  draw the device cap_cmomf
#---------------------------------------------------------

proc sg13cmos5l::cap_cmomf_device {parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set curunits [units]
    units microns 
    tech unlock *

    # Main parameters used for calculating the layout (other than the input
    # arguments):
    # 
    # edgel:  Width of left edge.  Determined by the size of contacts.
    #		Extra width given to metal4 for the larger via4.
    # edger:  Width of right edge.  Determined by the size of contacts.
    #		via4 does not contact on this side.
    # edget:  Width of top edge.  Determined by the size of contacts.
    #		Extra width given to metal4 for the larger via4.
    # edgeb:  Width of bottom edge.  Determined by the size of contacts.
    #		via4 does not contact on this side.
    # mw:     Minimum metal width.  Fingers will be this wide.
    # ms:     Minimum metal space.  Fingers will be separated by this
    #		amount unless run-length rules require extra space.
    # msxl:    Extra spacing required to satisfy run-length rules (left side)
    # msxr:    Extra spacing required to satisfy run-length rules (right side)
    # msxt:    Extra spacing required to satisfy run-length rules (top side)
    # msxb:    Extra spacing required to satisfy run-length rules (bottom side)
    # viaw:   Width of a via contacting to the metal layer above.
    # viabe:  Minimum bottom metal enclosure of via (only applies to via1).
    # m:      The metal layer index of the current metal layer
    # m1:     The metal layer index one less than m
    # viaw1:  The via width of the via between m1 and m
    # viabe1: Minimum bottom metal enclosure of the via between m1 and m
    #		(only relevant for via1).
    # viate1: Minimum top metal enclosure of the via between m1 and m
    #		(only relevant for via4).
    #
    # General topology:
    # 1. Fingers alternate in direction between metal layers.
    # 2. The bottom-most metal layer always has vertical fingers.
    # 3. The bottom-most metal layer and every other layer above it connects
    #    on the bottom and left sides.  All other layers connect on the top
    #    and right side.
    # 4. All but the outermost fingers connect to alternating sides.
    # 5. The outermost fingers connect to the side appropriate for the via
    #    stack.  This may break the fingering pattern by being the same
    #    terminal as the finger next to it.
    # 6. If the (thick) top metal is used, then it connects only on the top
    #	 and left sides.  It keeps a regular pattern of fingers.
    # 7. If the (thick) top metal is used, then the metal 4 edges are widened
    #	 on the top and left sides to accomodate the via4 contact.

    # Parameters:
    # mminidx:  Bottom metal (1 to 4)
    # mmaxidx:  Top metal (1 to 4)
    # w:        Width of capacitor layout
    # l:        Length (height) of capacitor layout
    # subblock: Add PWELLBLK under the device (disallows devices under the cap)

    # Add 1 to the list index so that the value is equal to the metal number
    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    set orient 0
    for {set m $mminidx} {$m <= $mmaxidx} {incr m} {
	set metal m$m
	set mw [tech drc width $metal]
	set ms [tech drc spacing $metal]
	# Extra metal space gets adjusted later as needed.
	set msxl 0.0
	set msxr 0.0
	set msxt 0.0
	set msxb 0.0
	if {$m == 1} {
	    set viabe 0.005
	} else {
	    set viabe 0
	}

	# Wide metal for run-length rule is 0.3 for m1, 0.39 for other metals.
	if {$m == 1} {
	    set widem 0.3
	    set extras 0.04
	} else {
	    set widem 0.39
	    set extras 0.03
	}

	# Values for the metal layer below the current one
	# (When m = 1 these values are not used.)

	set m1 [- $m 1]
	set viaw1 [tech drc width via3]
	set viate1 0
	if {$m == 2} {
	    set viabe1 0.005
	} else {
	    set viabe1 0
	}

	# Regular pitch of fingers, not including the ends
	set pitch [+ $mw $ms]

	# For most metals, the metal width on the edge is the via size
	# Use via3 as representative (they're all the same)
	set viaw [tech drc width via3]

	# Determine the width of edges.  For most metals this is independent
	# of orientation.
	if {$m == 1} {
	    set edgeb $mw	;# default is metal width only if no metal 2
	    if {$mmaxidx >= 2} {
		# Edge must be wide enough for a contact + metal 1 surround
		set edgeb [+ $viaw [* 2 $viabe]]
	    }
	    set edget $edgeb
	    set edger $edgeb
	    set edgel $edgeb
	} elseif {$m == 2} {
	    set edgeb $viaw	;# default is metal width only if no metal 1
	    if {$mminidx == 1} {
		set edgeb [+ $mw $viabe1]	;# because via1 is offset by $viabe
	    }
	    set edget $edgeb
	    set edger $edgeb
	    set edgel $edgeb
	} else {
	    set edgeb $viaw
	    set edget $edgeb
	    set edger $edgeb
	    set edgel $edgeb
	}

	# Now determine how many fingers will fit in the layer's orientation.
	# If the width does not match an integer number of fingers exactly,
	# then the extra amount is added to the edges.  For metal 4 when
	# metal 5 is present, the top and left sides have wide enough metal 4
	# to trigger a run-length width rule, so incorporate the extra space.
	
	if {$orient == 0} {	;# Vertical fingers
	    set wbase [+ $edgel $edger]
            # nfxi = number of interior fingers (not counting the edges)
	    set nfxi [int [/ [- $w [+ $wbase $ms]] $pitch]]

	    # Find the remainder of area to distribute to the edges
	    set xdelta [/ [- $w [+ [* $nfxi $pitch] $ms $wbase]] 2.0]
	    set edgel [+ $edgel $xdelta]
	    set edger [+ $edger $xdelta]


	    # If edges are wider than $widem then reduce by $extras
	    if {$edgel > $widem} {
		set msxl $extras
		set edgel [- $edgel $msxl]
	    }
	    if {$edger > $widem} {
		set msxr $extras
		set edger [- $edger $msxr]
	    }

	} else {	;# orient == 1,  Horizontal fingers
	    set lbase [+ $edget $edgeb]
            # nfyi = number of interior fingers (not counting the edges)
	    set nfyi [int [/ [- $l [+ $lbase $ms]] $pitch]]

	    # Find the remainder of area to distribute to the edges
	    set ydelta [/ [- $l [+ [* $nfyi $pitch] $ms $lbase]] 2.0]
	    set edget [+ $edget $ydelta]
	    set edgeb [+ $edgeb $ydelta]

	    # If edges are wider than 0.39um then reduce by $extras
	    if {$edget > $widem} {
		set msxt $extras
		set edget [- $edget $msxt]
	    }
	    if {$edgeb > $widem} {
		set msxb $extras
		set edgeb [- $edgeb $msxb]
	    }
	}

	# Paint the contacts based on the values for the metal on *top* of
	# the contact.

	if {$m > $mminidx} {
	    # Get the maximum value of the edge widths for both the top metal
	    # and the bottom metal of the contact.
	    set maxedgel [max $edgel $lastedgel]
	    set maxedger [max $edger $lastedger]
	    set maxedgeb [max $edgeb $lastedgeb]
	    set maxedget [max $edget $lastedget]

	    # Contact bottom side
	    set bbox_llx [+ $maxedgel $pitch]
	    set bbox_urx [- $w [+ $maxedger $pitch]]
	    set bbox_lly $viabe1
	    set bbox_ury [+ $bbox_lly $viaw1]
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint via$m1

	    # Contact left side
	    set bbox_lly [+ $maxedgeb $ms]
	    set bbox_ury [- $l [+ $maxedget $pitch]]
	    set bbox_llx [+ $viabe1 $viate1]
	    set bbox_urx [+ $bbox_llx $viaw1]
	    if {[- $bbox_ury $bbox_lly] < $viaw1} {
		set bbox_ury [+ $bbox_lly $viaw1]
	    }
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint via$m1

	    # Contact right side (except for via4)
	    set bbox_lly [+ $maxedgeb $pitch]
	    set bbox_ury [- $l [+ $maxedget $ms]]
	    set bbox_urx [- $w $viabe1]
	    set bbox_llx [- $bbox_urx $viaw1]
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint via$m1

	    # Contact top side
	    set bbox_ury [- $l [+ $viabe1 $viate1]]
	    set bbox_lly [- $bbox_ury $viaw1]
	    set bbox_llx [+ $maxedgel $pitch]
	    set bbox_urx [- $w [+ $maxedger $ms]]
	    if {[- $bbox_urx $bbox_llx] < $viaw1} {
		set bbox_urx [+ $bbox_llx $viaw1]
	    }
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint via$m1
	}
	
	# Now paint the fingers 
	set bbox_llx 0
	set bbox_lly 0
	set bbox_urx 0
	set bbox_ury 0

	if {$orient == 0} {	;# Vertical fingers
	    # Draw the left edge
	    set bbox_llx 0
	    set bbox_urx $edgel
	    set bbox_lly 0
	    set bbox_ury $l
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the interior fingers
	    for {set x 0} {$x < $nfxi} {incr x} {
		set bbox_llx [+ [* $x $pitch] $edgel $msxl $ms]
		set bbox_urx [+ $bbox_llx $mw]
		set bbox_lly 0
		set bbox_ury $l

		box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
		if {[% $x 2] == 0} {
		    set inset [+ $edget $ms $msxt $viabe1]
		    box grow n -$inset
		} else {
		    set inset [+ $edgeb $ms $msxb $viabe1]
		    box grow s -$inset
		}
		paint $metal
	    }

	    # Draw the right edge
	    set bbox_llx [+ [* $nfxi $pitch] $edgel $msxl $msxr $ms]
	    set bbox_urx $w	;# should = $bbox_llx + $edger
	    set bbox_lly 0
	    set bbox_ury $l
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the bottom edge
	    set bbox_llx 0
	    set bbox_lly 0
	    set bbox_ury $edgeb
	    set bbox_urx [- $w [+ $edger $ms $msxr]]
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the top edge
	    set bbox_llx [+ $edgel $ms $msxl]
	    set bbox_lly [- $l $edget]
	    set bbox_ury $l
	    set bbox_urx $w
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	} else {	;# orient == 1;  Horizontal fingers
	    # Draw the bottom edge
	    set bbox_llx 0
	    set bbox_urx $w
	    set bbox_lly 0
	    set bbox_ury $edgeb
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the interior fingers
	    for {set y 0} {$y < $nfyi} {incr y} {
		set bbox_llx 0
		set bbox_urx $w
		set bbox_lly [+ [* $y $pitch] $edgeb $ms $msxb]
		set bbox_ury [+ $bbox_lly $mw]

		box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
		if {[% $y 2] == 0} {
		    set inset [+ $edgel $ms $msxl $viabe1]
		    box grow w -$inset
		} else {
		    set inset [+ $edger $ms $msxr $viabe1]
		    box grow e -$inset
		}
		paint $metal
	    }

	    # Draw the top edge
	    set bbox_llx 0
	    set bbox_urx $w
	    set bbox_lly [+ [* $nfyi $pitch] $edgeb $ms $msxb $msxt]
	    set bbox_ury $l	;# should = $bbox_lly + $edget
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the left edge
	    set bbox_llx 0
	    set bbox_lly 0
	    set bbox_urx $edgel
	    set bbox_ury [- $l [+ $edget $ms $msxt]]
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal

	    # Draw the right edge
	    set bbox_llx [- $w $edger]
	    set bbox_lly [+ $edgeb $ms $msxb]
	    set bbox_urx $w
	    set bbox_ury $l
	    box values $bbox_llx $bbox_lly $bbox_urx $bbox_ury
	    paint $metal
	}

	# Save the edge sizes for proper placement of contacts on the
	# next loop.
	set lastedgel $edgel
	set lastedger $edger
	set lastedget $edget
	set lastedgeb $edgeb

	set orient [- 1 $orient]
    }

    # Final touches:
    # 1. Paint pwell ring around the device.
    # 2. Paint PWELLBLK under the device to minimize parasitic cap to
    #    the substrate.
    # 3. Mark this area as the device area
    # 4. Create ports and labels
    #
    # The pwell ring is 0.31um larger than the PWELLBLK so that abutting
    # devices leaves sufficient space between PWELLBLK areas.

    box values 0 0 $w $l
    if {$subblock != 0} {
	box grow c 0.31
	paint pwell
    }
    paint fillblock
    property FIXED_BBOX [box values]
    property MASKHINTS_CMOMF [box values]

    if {$subblock != 0} {
	box grow c -0.31
	paint pblock

	# On the bottom pwell, make a "sub!" substrate connection pin
	box position [/ $w 2.0] -0.155
	box size 0 0
	label sub! c pwell
	port make
    }

    # On the top metal, make labels for terminals c1 (left) and c2 (top)
    box size 0 0
    box position 0.01 [/ $l 2.0]
    box grow n 0.09
    box grow s 0.09
    box grow e 0.18
    label c1 c m$mmaxidx
    port make
    box size 0 0
    box position [/ $w 2.0] [- $l 0.01]
    box grow e 0.09
    box grow w 0.09
    box grow s 0.18
    label c2 c m$mmaxidx
    port make

    # Set a property on this cell so that the entire cell extracts as a
    # modeled capacitor component using the IHP device model.  Note that
    # handling the capacitor this way loses the parasitic to substrate,
    # since the device model is a 2-terminal device.

    if {$value != 0} {
	set propstr "csubckt cap_cmomf 0 0 1 1 "
	append propstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d subblock=%d " \
		$w $l $mminidx $mmaxidx $subblock]
	append propstr "mm_ok=1 c1 0 0 c2 0 0"
	property string device $propstr
    }

    # Restore units used prior to calling this procedure
    units {*}$curunits
    tech revert
}

#---------------------------------------------------------
# Capacitor:  draw the device cap_cmomi
#---------------------------------------------------------

proc sg13cmos5l::cap_cmomi_device {parameters} {

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set curunits [units]
    units microns 
    tech unlock *

    # General topology:
    # 1. Fingers are in the same direction on all layers
    # 2. Stubs extend from the fingers in a comb pattern
    # 3. All layers are contacted with via stacks at both comb ends
    # 4. Comb length is minimized to fit exactly two contacts

    # Parameters:
    # mminidx:  Bottom metal (1 to 4)
    # mmaxidx:  Top metal (1 to 4)
    # w:        Width of capacitor layout
    # l:        Length (height) of capacitor layout
    # subblock: Add PWELLBLK under the device (disallows devices under the cap)
    # feed:	"double":  Fingers are tied together on top and bottom with rails
    #		"same":  Fingers are tied together on bottom with double rail
    #		"none":  Fingers are left unconnected

    # Add 1 to the list index so that the value is equal to the metal number
    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    # These values are effectively fixed for all capacitor types
    set mw 0.21		;# metal finger width
    set ms 0.21		;# metal finger spacing
    set fpitch 0.89	;# metal finger pitch

    # Number of fingers
    set nf [expr {max(2, int($w / $fpitch + 1e-6)) + 1}]

    # Number of comb extensions
    # Each side gets half of the extensions, which must be integer
    set ncs [expr {max(1, int($l / (2 * ($mw + $ms)) + 1e-6))}]
    set cpitch [expr {2 * ($mw + $ms)}]

    # Final height and width are based on the integer number of fingers and
    # comb fingers, respectively, not the specified height
    set nw [expr {$fpitch * ($nf - 1) + $mw}]
    set nh [expr {$cpitch * $ncs + $ms}]

    # Create fingers (note that this design was based off of a rotated
    # element, so all of the drawing commands swap X and Y)

    box values 0 0 0 0
    set xpos 0
    for {set x 0} {$x < (2 * ($nf - 1))} {incr x} {
	set ypos 0
	set odd [expr {$x % 2}]
	box position $ypos $xpos
	box width $nh
	box height $mw
	for {set m $mminidx} {$m <= $mmaxidx} {incr m} {paint m$m}
	# Create comb extensions
	set ypos $ms
	if {$odd} {set ypos [expr {$ypos + $mw + $ms}]} 
	for {set y 0} {$y < $ncs} {incr y} {
	    box position $ypos $xpos
	    box height [expr {$fpitch - $ms}]
	    if {$odd} {box move s [expr {$fpitch - $ms - $mw}]}
	    box width ${mw}
	    for {set m $mminidx} {$m <= $mmaxidx} {incr m} {paint m$m}
	    pushbox
	    box grow c -0.005
	    if {$odd} {box move n 0.060}
	    box height 0.2
	    for {set m $mminidx} {$m < $mmaxidx} {incr m} {paint via$m}
	    box move n 0.41
	    for {set m $mminidx} {$m < $mmaxidx} {incr m} {paint via$m}
	    popbox
	    set ypos [expr {$ypos + $cpitch}]
	}
	if {!($odd)} {set xpos [expr {$xpos + $fpitch}]}
    }

    # Set initial bounding box using the capacitor fingers
    set cext "0 0 $nh $nw"

    # Extensions depend on the feed type.  If feed is "none" then we're
    # done.

    if {$feed == "double"} {
	# Extend out by one metal spacing rule plus a 0.6um wide feed
	set xpos 0
	for {set x 0} {$x < $nf} {incr x} {
	    set ypos 0
	    set odd [expr {$x % 2}]
	    box position $ypos $xpos
	    box width $nh
	    box height $mw
	    set fext [expr {$ms + 0.6}]
	    if {$odd} {
		box grow e $fext
	    } else {
		box grow w $fext
	    }
	    for {set m $mminidx} {$m <= $mmaxidx} {incr m} {paint m$m}
	    pushbox
	    if {$odd} {
		box move e $nh
		box move e $fext
		box move w 0.41
		box width 0.22
	    } else {
		box move e 0.19
		box width 0.22
	    }
	    for {set m $mminidx} {$m < $mmaxidx} {incr m} {paint via$m}
	    box grow c 0.055
	    # The klayout pcell has 0.6um overlap of the edge contacts
	    for {set m $mminidx} {$m <= $mmaxidx} {incr m} {paint m$m}
	    popbox
	    set xpos [expr {$xpos + $fpitch}]
	}
	box position 0 -$ms
	box width 0.6
	box height [expr {$nw + 2 * $ms}]
	box move w $fext
	set m $mmaxidx
	paint m$m
	set cext [sg13cmos5l::unionbox $cext [sg13cmos5l::getbox]]
	box position $nh -$ms
	box move e $ms
	paint m$m
	set cext [sg13cmos5l::unionbox $cext [sg13cmos5l::getbox]]

	# On the top metal, make labels for terminals c1 (bottom) and c2 (top)
	set hw [expr $nw / 2]
	box size 0.2 0.2 
	box position 0.3 $hw
	box move w $fext
	box move sw 0.1
	label c1 c m$mmaxidx
	port make
	box position $nh $hw
	box move e 0.3
	box move e $ms
	box move sw 0.1
	label c2 c m$mmaxidx
	port make

    } elseif {$feed == "same"} {
	# Extend out by one metal spacing rule plus a 0.9um wide feed
	set xpos 0
	for {set x 0} {$x < $nf} {incr x} {
	    set ypos 0
	    set odd [expr {$x % 2}]
	    box position $ypos $xpos
	    box width $nh
	    box height $mw
	    set fext [expr {$ms + 0.9}]
	    box grow e $fext
	    if {$odd} {
		set m $mmaxidx
		paint m$m
	    } elseif {$mmaxidx > $mminidx} {
		set m [expr {$mmaxidx - 1}]
		paint m$m
	    }
	    set xpos [expr {$xpos + $fpitch}]
	}
	set msh [expr {$ms / 2}]
	box position $nh -$msh
	box width 0.9
	box move w 0.9
	box height [expr {$nw + $ms}]
	box move e $fext
	if {$mmaxidx > $mminidx} {
	    set m [expr {$mmaxidx - 1}]
	    paint m$m
	}
	set m $mmaxidx
	paint m$m
	set cext [sg13cmos5l::unionbox $cext [sg13cmos5l::getbox]]

	# On the top metal, make labels for terminals c1 (bottom) and c2 (top)
	set hw [expr {$nw / 2}]
	box size 0.2 0.2 
	box position $nh $hw
	box move e 0.45
	box move se 0.1
	label c1 c m$mmaxidx
	port make
	if {$mmaxidx > $mminidx} {
	    set m [expr {$mmaxidx - 1}]
	    label c2 c m$m
	    port make
	}
    } else {
	# feed = "none".  The metal fingers are all separate, so they must
	# all be labeled with the same terminal name or else extraction
	# will be wrong.

	set xpos [expr {$mw / 2}]
	set hl [expr {$nh / 2}]
	set ypos $hl
	box size 0 0
	box position $ypos $xpos
	for {set x 0} {$x < $nf} {incr x} {
	    set odd [expr {$x % 2}]
	    if {$odd} {
		label c2 c m$mminidx
		port make 1
	    } else {
		label c1 c m$mminidx
		port make 2
	    }
	    box move n $fpitch
	}
    }

    # Final touches:
    # 1. Paint pwell ring around the device.
    # 2. Paint PWELLBLK under the device to minimize parasitic cap to
    #    the substrate.
    # 3. Mark this area as the device area
    #
    # The pwell ring is 0.31um larger than the PWELLBLK so that abutting
    # devices leaves sufficient space between PWELLBLK areas.

    if {$subblock != 0} {
	box values {*}$cext
	box grow c 0.31
	paint pwell
	box grow c -0.31
	paint pblock

	# On the bottom pwell, make a "sub!" substrate connection pin
	box size 0 0
	box move se 0.05
	label sub! c pwell
	port make
    }
    box values {*}$cext
    paint fillblock
    property FIXED_BBOX $cext

    # Correct for slight differences in the way klayout draws the layout
    # to generate the cap identifier layer, which klayout uses to calculate
    # the cap size.

    if {$feed == "double"} {
	box grow e -0.015
	box grow w -0.015
	box grow n 0.005
	box grow s 0.005
    } elseif {$feed == "same"} {
	box grow e -0.035
	box grow w -0.035
    } else {
	box grow c -0.055
	box grow n -0.05
	box grow s -0.05
    }
    property MASKHINTS_CMOMI [sg13cmos5l::getbox]

    # Set a property on this cell so that the entire cell extracts as a
    # modeled capacitor component using the IHP device model.  Note that
    # handling the capacitor this way loses the parasitic to substrate,
    # since the device model is a 2-terminal device.

    if {$value != 0} {
	set propstr "csubckt cap_cmomi 0 0 1 1 "
	append propstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d feed=%s subblock=%d " \
		$w $l $mminidx $mmaxidx $feed $subblock]
	append propstr "mm_ok=1 c1 0 0 c2 0 0"
	property string device $propstr
    }

    # Restore units used prior to calling this procedure
    units {*}$curunits
    tech revert
}

#----------------------------------------------------------------

proc sg13cmos5l::cap_cmomf_draw {parameters} {
    set drawdict [dict merge $sg13cmos5l::ruleset $parameters]
    return [sg13cmos5l::cap_cmomf_device $drawdict]
}

proc sg13cmos5l::cap_cmomi_draw {parameters} {
    set drawdict [dict merge $sg13cmos5l::ruleset $parameters]
    return [sg13cmos5l::cap_cmomi_device $drawdict]
}

#----------------------------------------------------------------
# Extraction methods (magic version 8.3.720 and up;  for earlier
# versions, the "property device" method works)
#----------------------------------------------------------------

proc sg13cmos5l::cap_cmomf_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    set extstr "csubckt cap_cmomf 0 0 1 1 "
    append extstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d subblock=%d " \
		$w $l $mminidx $mmaxidx $subblock]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

proc sg13cmos5l::cap_cmomi_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    set extstr "csubckt cap_cmomi 0 0 1 1 "
    append extstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d subblock=%d feed=%s " \
		$w $l $mminidx $mmaxidx $subblock $feed]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

#-----------------------------------------------------------------------
# Additional support for klayout cap_momi and cap_momf pcells.
# Only the "_extract" and "_import" procedures are required to get
# correct extraction from KLayout pcells.  Additional support can be
# provided by adding the other gencell routines.  The _extract
# procedure works only with magic version 8.3.720 or later.
#-----------------------------------------------------------------------

proc SG13_dev::cap_cmomi_import {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set curunits [units]
    units microns 

    select top cell
    set h [box height]
    set hh [expr {$h / 2}]
    set w [box width]
    set hw [expr {$w / 2}]

    # The KLayout pcell has no pin labels, so add them.
    if {$feed == "double"} {
	box size 0.1 0.1
	box position -$hw 0
	box move e 0.3
	label c1 c m$mmax
	port make
	box position $hw 0
	box move w 0.3
	label c2 c m$mmax
	port make
    } elseif {$feed == "same"} {
	box size 0.1 0.1
	box position -$hw 0
	box move e 0.3
	label c1 c m$mmax
	port make
	label c2 c m[expr {$mmax - 1}] 
	port make
    } else {
	# This one is inherently problematic because the layout has as many
	# nets as there are fingers, while the model only takes two pins.
	# Potentially could recompute the finger pitch and place labels on
	# each finger.
	box size 0.05 0.05
	box position 0 -$hh
	box move n 0.1
	label c1 c m$mmax
	port make
	box position 0 $hh
	box move s 0.3
	label c2 c m$mmax
	port make
    }
    units {*}$curunits
}

proc SG13_dev::cap_cmomi_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # The "subblock" parameter is defined true/false but the model uses 1/0
    set subblocklist {false true}
    set subblockint [lsearch $subblocklist $subblock]

    set extstr "csubckt cap_cmomi 0 0 1 1 "
    append extstr [format "w=%s l=%s mmin=%s mmax=%s subblock=%d feed=%s " \
		$w $l $mmin $mmax $subblockint $feed]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

proc SG13_dev::cap_cmomf_import {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set curunits [units]
    units microns 

    select top cell
    lassign [box values] llx lly urx ury
    set cx [expr {($llx + $urx) / 2}]
    set cy [expr {($lly + $ury) / 2}]

    # The KLayout pcell has no pin labels.  Its origin is the lower
    # left corner, PLUS is the left edge, and MINUS is the top edge
    # on the top metal.
    box size 0.05 0.05
    box position [expr {$llx + 0.05}] $cy
    label c1 c m$mmax
    port make
    box position $cx [expr {$ury - 0.1}]
    label c2 c m$mmax
    port make

    units {*}$curunits
}

proc SG13_dev::cap_cmomf_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set extstr "csubckt cap_cmomf 0 0 1 1 "
    append extstr [format "w=%s l=%s mmin=%s mmax=%s subblock=%d " \
		$w $l $mmin $mmax $subblock]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}
