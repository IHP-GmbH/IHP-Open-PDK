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
# Drawn capacitor routines
# NOTE:  Work in progress.  These values need to be corrected.
#----------------------------------------------------------------

proc sg13g2::cap_cmim_defaults {} {
    return {w 2.00 l 2.00 val 6.0 carea 1.50 cperi 0.19 class capacitor \
		compatible {cap_cmim cap_rfcmim} \
		nx 1 ny 1 dummy 0 square 0 lmin 2.00 wmin 2.00 \
		lmax 30.0 wmax 30.0 dc 0 tabwidth 1.0 \
		upcontact 0 bconnect 1 tconnect 1 \
		ccov 100 doports 1}
}

proc sg13g2::cap_rfcmim_defaults {} {
    return {w 7.00 l 7.00 val 73.5 carea 1.50 cperi 0.19 class capacitor \
		compatible {cap_cmim cap_rfcmim} \
		nx 1 ny 1 dummy 0 square 0 lmin 7.00 wmin 7.00 \
		lmax 75.0 wmax 75.0 dc 0 tabwidth 3.0 \
		upcontact 0 bconnect 1 tconnect 1 \
		ccov 100 doports 1}
}

#----------------------------------------------------------------
# Recalculate capacitor values from GUI entries.
# Recomputes W/L and Value as long as 2 of them are present
# (To be completed)
#----------------------------------------------------------------

proc sg13g2::cap_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    switch  $field {
	val { puts stdout "value changed" }
	w   { puts stdout "width changed" }
	l   { puts stdout "length changed" }
    }
    dict set parameters val $val
    dict set parameters w $w
    dict set parameters l $l
}

#----------------------------------------------------------------
# Capacitor defaults:
#----------------------------------------------------------------
#  w      Width of drawn cap
#  l      Length of drawn cap
#  nx     Number of devices in X
#  ny     Number of devices in Y
#  val    Default cap value
#  carea  Area
#  cperi  Perimeter
#  dummy  Add dummy cap
#  square Make square capacitor
#  tabwidth  Width of tabs on bottom plate
#
#  (not user-editable)
#
#  wmin   Minimum allowed width
#  lmin   Minimum allowed length
#  dc     Area to remove to calculated area 
#----------------------------------------------------------------

#----------------------------------------------------------------
# capacitor: Conversion from SPICE netlist parameters to toolkit
#----------------------------------------------------------------

proc sg13g2::cap_convert {parameters} {
    set pdkparams [dict create]
    dict for {key value} $parameters {
	switch -nocase $key {
	    l -
	    w {
		# Length and width are converted to units of microns
		set value [magic::spice2float $value]
		set value [expr $value * 1e6]
		set value [magic::3digitpastdecimal $value]
		dict set pdkparams [string tolower $key] $value
	    }
	    m {
                # Convert m to ny
		dict set pdkparams ny $value
	    }
	    default {
		# Allow unrecognized parameters to be passed unmodified
		dict set pdkparams $key $value
	    }
	}
    }
    return $pdkparams
}

proc sg13g2::cap_cmim_convert {parameters} {
    return [cap_convert $parameters]
}

proc sg13g2::cap_rfcmim_convert {parameters} {
    return [cap_convert $parameters]
}

#----------------------------------------------------------------
# capacitor: Interactively specifies the fixed layout parameters
#----------------------------------------------------------------

proc sg13g2::cap_dialog {device parameters} {
    # Editable fields:      w, l, nx, ny, val
    # Checked fields:  	    square, dummy

    magic::add_entry val "Value (fF)" $parameters
    sg13g2::compute_ctot $parameters
    magic::add_message ctot "Total capacitance (pF)" $parameters
    magic::add_entry l "Length (um)" $parameters
    magic::add_entry w "Width (um)" $parameters
    magic::add_entry nx "X Repeat" $parameters
    magic::add_entry ny "Y Repeat" $parameters

    if {[dict exists $parameters compatible]} {
	set sellist [dict get $parameters compatible]
	magic::add_selectlist gencell "Device type" $sellist $parameters $device
    }

    if {[dict exists $parameters square]} {
	magic::add_checkbox square "Square capacitor" $parameters
    }
    if {[dict exists $parameters upcontact]} {
	magic::add_checkbox upcontact "Create bottom plate contact" $parameters
    }
    if {[dict exists $parameters tabwidth]} {
	magic::add_entry tabwidth "Width of bottom plate tab" $parameters
    }
    if {[dict exists $parameters bconnect]} {
	magic::add_checkbox bconnect "Connect bottom plates in array" $parameters
    }
    if {[dict exists $parameters tconnect]} {
	magic::add_checkbox tconnect "Connect top plates in array" $parameters
    }
    if {[dict exists $parameters ccov]} {
    	magic::add_entry ccov "Capacitor contact coverage \[+/-\](%)" $parameters
    }
    if {[dict exists $parameters guard]} {
	magic::add_checkbox guard "Add guard ring" $parameters
    }

    magic::add_dependency sg13g2::cap_recalc $device sg13g2 l w val

    if {[dict exists $parameters doports]} {
	magic::add_checkbox doports "Add ports" $parameters
    }

    # magic::add_checkbox dummy "Add dummy" $parameters
}

proc sg13g2::cap_cmim_dialog {parameters} {
    sg13g2::cap_dialog cap_cmim $parameters
}

proc sg13g2::cap_rfcmim_dialog {parameters} {
    sg13g2::cap_dialog cap_rfcmim $parameters
}

#----------------------------------------------------------------
# Capacitor total capacitance computation
#----------------------------------------------------------------

proc sg13g2::compute_ctot {parameters} {
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }
    set val [magic::spice2float $val]
    set val [magic::3digitpastdecimal $val]

    # Compute total capacitance (and convert fF to pF)
    catch {set magic::ctot_val [expr (0.001 * $val * $nx * $ny)]}
}

#----------------------------------------------------------------
# Capacitor: Draw a single device
#----------------------------------------------------------------

proc sg13g2::cap_device {parameters} {
    # Epsilon for avoiding round-off errors
    set eps  0.0005

    # Set local default values if they are not in parameters
    set doports 0	;# no port labels by default
    set cap_surround 0
    set bot_surround 0
    set top_surround 0
    set top_spacing 0
    set upcontact 0	;# create bottom plate contact (disabled)
    set bconnect 0	;# bottom plates are connected in array (disabled)
    set cap_spacing 0	;# cap spacing in array
    set top_space 0   	;# top metal spacing (if larger than cap spacing)
    set top_width 0   	;# top metal minimum width
    set top_contact_size 0  ;# cap contact minimum size
    set ccov 100	    ;# amount of contact coverage

    set term_t ""
    set term_b ""

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    if {![dict exists $parameters top_space]} {
	set top_space $metal_spacing
    }

    # Draw the device
    pushbox
    box size 0 0

    pushbox
    set hw [/ $w 2.0]
    set hl [/ $l 2.0]
    box grow e ${hw}um
    box grow w ${hw}um
    box grow n ${hl}um
    box grow s ${hl}um
    paint ${cap_type}
    pushbox

    # Find contact width if ccov is other than 100
    set cmaxw [- $w [* $cap_surround 2]]
    set cw [* $cmaxw [/ [expr abs($ccov)] 100.0]]
    # Contact width must meet minimum
    if {$cw < $top_contact_size} {set cw $top_contact_size}
    # Max contact width must also meet minimum
    if {$cmaxw < $top_contact_size} {set cmaxw $top_contact_size}

    # Difference between maximum contact width and actual contact width
    set cdif [- $cmaxw $cw]

    # Reduce the box to the maximum contact area
    box grow n -${cap_surround}um
    box grow s -${cap_surround}um
    box grow e -${cap_surround}um
    box grow w -${cap_surround}um

    set anchor [string index $ccov 0]
    if {$anchor == "+"} {
	box grow e -${cdif}um
    } elseif {$anchor == "-"} {
	box grow w -${cdif}um
    } else {
        set cdif [/ ${cdif} 2.0]
	box grow w -${cdif}um
	box grow e -${cdif}um
    }
    paint ${cap_contact_type}

    pushbox
    box grow n ${top_surround}um
    box grow s ${top_surround}um
    box grow e ${top_surround}um
    box grow w ${top_surround}um

    # If the contact size does not meet the minimum top metal
    # width requirement, then add more top metal.
    set cext [sg13g2::getbox]
    set cwid [- [lindex $cext 2] [lindex $cext 0]]
    set chgt [- [lindex $cext 3] [lindex $cext 1]]
    set hcwid 0
    if {$cwid < $top_width} {
	set cdif [- $top_width $cwid]
	set hcwid [/ $cdif 2.0]
	box grow e ${hcwid}um
	box grow w ${hcwid}um
    }
    if {$chgt < $top_width} {
	set cdif [- $top_width $chgt]
	set hchgt [/ $cdif 2.0]
	box grow n ${hchgt}um
	box grow s ${hchgt}um
    }

    paint ${top_type}
    set cext [sg13g2::getbox]
    # Save the area of the top metal
    set topmetbox $cext
    # puts stdout "Diagnostic:  cext is $cext"
    popbox
    popbox
    pushbox
    box grow n ${bot_surround}um
    box grow s ${bot_surround}um
    box grow e ${bot_surround}um
    box grow w ${bot_surround}um

    paint ${bot_type}
    # Create boundary using properties
    property FIXED_BBOX [box values]
    set botmetbox [sg13g2::getbox]
    set cext [sg13g2::unionbox $cext $botmetbox]

    popbox
    popbox

    if {$upcontact == 1} {
	# Extend bottom metal under contact to right
	pushbox
	box values [lindex $botmetbox 0]um [lindex $botmetbox 1]um \
		[lindex $topmetbox 2]um [lindex $botmetbox 3]um
	box grow e ${top_spacing}um
	box grow e ${metal_surround}um
	box grow e ${top_contact_size}um
	paint ${bot_type}
	popbox

	# Draw contact to right.  Reduce contact extent if devices are not
	# wired together and the top metal spacing rule limits the distance
	set lcont $l
	if {($bconnect == 0) && ($ny > 1)} {
	    set cspace [- [+ [* [- $bot_surround $cap_surround] 2.0] $cap_spacing] \
			[* $metal_surround 2.0]]
	    set cdiff [- $top_spacing $cspace]
	    if {$cdiff > 0} {
		set lcont [- $l $cdiff]
	    }
	}

	pushbox
        # Measure from top metal edge 
	set tmw [/ [- [lindex $topmetbox 2] [lindex $topmetbox 0]] 2.0]
	box move e ${tmw}um
	box move e ${top_spacing}um
	box move e ${metal_surround}um
	box move e [/ $top_contact_size 2.0]um

	# cl shrinks top and bottom to accomodate larger bottom metal
	# surround rule for contacts near a MiM cap.  This should be its
	# own variable, but metal_surround is sufficient.
	# set cl [- [+ ${lcont} [* ${bot_surround} 2.0]] [* ${end_surround} 2.0]]
	# set cl [- ${cl} ${metal_surround}]
	# if {$bconnect == 0} {set cl [- ${cl} ${top_spacing}]}
	
	set cext [sg13g2::unionbox $cext [sg13g2::draw_contact 0 ${lcont} \
		${end_surround} ${metal_surround} \
		${top_contact_size} ${bot_type} ${top_contact_type} \
		${top_type} full]]
	pushbox
	# A top contact + top metal surround doesn't meet minimum top metal
	# width, so extend the top metal over the contact to the right to
	# meet minimum width.
	set hcl [/ $lcont 2.0]
	box grow n ${hcl}um
	box grow n ${metal_surround}um
	box grow s ${hcl}um
	box grow s ${metal_surround}um
	box move w [/ $top_contact_size 2.0]um
	box move w ${metal_surround}um
	box width ${top_width}um
	paint ${top_type}
	set cext [sg13g2::unionbox $cext [sg13g2::getbox]]
	popbox
	# Bottom plate port label
	if {$term_b != ""} {
	    label $term_b c $bot_type
	    select area label
	    port make
	}
	popbox
    }
    popbox

    # Top plate port label
    if {$term_t != ""} {
	label $term_t c $top_type
	select area label
	port make
    }

    # Bottom plate port label (in absence of bottom plate contact)
    if {($term_b != "") && ($upcontact == 0)} {
	pushbox
	box move e ${hw}um
	box move e 0.1um
	label $term_b c $bot_type
	select area label
	port make
	popbox
    } 

    return [list {*}$cext $hcwid]
}

#----------------------------------------------------------------
# Capacitor: Draw the tiled device
#----------------------------------------------------------------

proc sg13g2::cap_draw {parameters} {
    tech unlock *
    set curunits [units]
    units internal

    # Set defaults if they are not in parameters
    set coverlap 0	;# overlap capacitors at contacts
    set guard 0		;# draw a guard ring
    set sandwich 0	;# this is not a plate sandwich capacitor
    set cap_spacing 0	;# abutted caps if spacing is zero
    set cap_diff_spacing 0
    set top_spacing 0
    set end_surround 0
    set bot_surround 0
    set top_width 0
    set end_spacing 0
    set bconnect 0	;# connect bottom plates in array
    set tconnect 0	;# connect top plates in array
    set top_type ""
    set doports 0
    set tabwidth 0

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set w [magic::spice2float $w]
    set l [magic::spice2float $l]

    pushbox
    box values 0 0 0 0

    # Determine the base device dimensions by drawing one device
    # while all layers are locked (nothing drawn).  This allows the
    # base drawing routine to do complicated geometry without having
    # to duplicate it here with calculations.

    tech lock *
    if {$sandwich == 1} {
	set bbox [sg13g2::sandwich_cap_device $parameters]
    } else {
	set bbox [sg13g2::cap_device $parameters]
    }
    # puts stdout "Diagnostic: Device bounding box + x adjustment is $bbox (um)"
    tech unlock *

    set fw [+ [- [lindex $bbox 2] [lindex $bbox 0]] [lindex $bbox 4]]
    set fh [- [lindex $bbox 3] [lindex $bbox 1]]
    set lw [+ [lindex $bbox 2] [lindex $bbox 0]]
    set lh [+ [lindex $bbox 3] [lindex $bbox 1]]
    set rp [lindex $bbox 2]	;# right edge of device

    # Determine tile width and height (depends on overlap)
    if {$coverlap == 0} {
        set dy [+ $fh $cap_spacing]
    } else {
        # overlap at end contact
        set dy [- $fh [+ $end_surround $end_surround $contact_size]]
    }
    # Contact is placed on right so spacing is determined by top_spacing.
    if {$upcontact == 1} {
	set dx [+ $fw $top_spacing -$cap_surround -$bot_surround]
    } else {
	set dx [+ $fw $cap_spacing]
    }

    # Determine core width and height
    set corex [+ [* [- $nx 1] $dx] $fw]
    set corey [+ [* [- $ny 1] $dy] $fh]
    set corellx [/ [+ [- $corex $fw] $lw] 2.0]
    set corelly [/ [+ [- $corey $fh] $lh] 2.0]

    if {$guard != 0} {
	# Calculate guard ring size (measured to contact center)
	set gx [+ $corex [* 2.0 [+ $cap_diff_spacing $diff_surround]] $contact_size]
	set gy [+ $corey [* 2.0 [+ $cap_diff_spacing $diff_surround]] $contact_size]

	# Draw the guard ring first.
	if {$doports} {dict set parameters bulk B}
	sg13g2::guard_ring $gx $gy $parameters

	# NOTE: A guard ring under a MiM cap implies an RF device.
	# The RF MiM cap uses PWELLBLK (pblock) inside the guard ring area.
	# Put 0.6um space between block and the ring.
	set gedgex [+ $corex [* 2.0 [+ $cap_diff_spacing]]]
	set gedgey [+ $corey [* 2.0 [+ $cap_diff_spacing]]]
	set hgx [- [/ $gedgex 2.0] 0.6]
	set hgy [- [/ $gedgey 2.0] 0.6]
	# Paint pblock this area (this also erases pwell)
	pushbox
	box values -${hgx}um -${hgy}um ${hgx}um ${hgy}um
	paint pblock
	popbox
    }

    set twidth [+ ${contact_size} ${end_surround} ${end_surround}]
    if {${twidth} < ${top_width}} {
	set twidth ${top_width}
    }
    set hmw [/ $twidth 2.0]
    set hdy [/ $dy 2.0]
    set cdx [+ [/ ${w} 2.0] ${bot_surround} ${end_spacing}]

    pushbox
    box move w ${corellx}um
    box move s ${corelly}um
    for {set xp 0} {$xp < $nx} {incr xp} {
	pushbox
	for {set yp 0} {$yp < $ny} {incr yp} {
	    if {$doports} {
		if {($ny == 1) && ($nx == 1)} {
		    dict set parameters term_t C1
		    dict set parameters term_b C2
		} elseif {$ny == 1} {
		    dict set parameters term_t C1_$xp
		    dict set parameters term_b C2_$xp
		} elseif {$nx == 1} {
		    if {$tconnect} {
			dict set parameters term_t C1
		    } else {
			dict set parameters term_t C1_$yp
		    }
		    if {$bconnect} {
			dict set parameters term_b C2
		    } else {
			dict set parameters term_b C2_$yp
		    }
		} else {
		    if {$tconnect} {
			dict set parameters term_t C1_$xp
		    } else {
			dict set parameters term_t C1_${xp}_$yp
		    }
		    if {$bconnect} {
			dict set parameters term_b C2_$xp
		    } else {
			dict set parameters term_b C2_${xp}_$yp
		    }
		}
		if {$yp > 0} {
		    if {$tconnect} {dict set parameters term_t ""}
		    if {$bconnect} {dict set parameters term_b ""}
		}
	    }

	    sg13g2::cap_device $parameters
	    if {$ny > 1} {
		pushbox
		box grow n ${hdy}um
		box grow s ${hdy}um
		pushbox
		box grow e ${hmw}um
		box grow w ${hmw}um
		if {($top_type != "") && ($tconnect == 1)} {
		    paint ${top_type}
		}
		if {($bot_type != "") && ($bconnect == 1) && ($upcontact == 1)} {
		    # When connecting up from the bottom plate end, use the top
		    # metal connection to strap multiple capacitors together
		    box move e ${rp}um
		    box move w ${hmw}um
		    paint ${top_type}
		}
		popbox
		if {($bot_type != "") && ($bconnect == 1) && ($upcontact != 1)} {
		    set halftab [/ $tabwidth 2.0]
		    box grow e ${halftab}um
		    box grow w ${halftab}um
		    paint ${bot_type}
		} 
		popbox
	    }
            box move n ${dy}um
        }
	# If there is a guard ring, then draw the connecting tabs
	# to the edge of the guard ring.
	if {$guard == 1} {
	    pushbox
	    set xpos [lindex [sg13g2::getbox] 0]
	    box position ${xpos}um 0um
	    set hgy [+ [/ $gedgey 2.0] 2.0]
	    box grow n ${hgy}um
	    box grow s ${hgy}um
	    if {($top_type != "") && ($tconnect == 1) && ($upcontact != 1)} {
		pushbox
		box grow e ${hmw}um
		box grow w ${hmw}um
		paint ${top_type}
		popbox
	    }
	    if {($bot_type != "") && ($bconnect == 1)} {
		set halftab [/ $tabwidth 2.0]
		pushbox
		box grow e ${halftab}um
		box grow w ${halftab}um
		paint ${bot_type}
		popbox
	    }
	    popbox
	}

	popbox
        box move e ${dx}um
    }
    popbox
    popbox

    units {*}$curunits
    tech revert
}

#----------------------------------------------------------------
# Note:  cap_spacing is set to 0.6 which is the metal5 spacing
# for width and run > 10um.  It could be lower for small caps.
# Currently there is no override for this value.
#----------------------------------------------------------------

proc sg13g2::cap_cmim_draw {parameters} {
    set newdict [dict create \
	    top_type 		m6 \
	    top_contact_type	via5 \
	    cap_type 		mimcap \
	    cap_contact_type	mimcc \
	    bot_type 		m5 \
	    bot_surround	0.6 \
	    cap_spacing		0.6 \
	    cap_surround	0.2 \
	    top_surround	0.0 \
	    end_surround	0.0 \
	    metal_surround	0.32 \
	    top_contact_size    0.62 \
	    bot_width           0.20 \
	    bot_spacing         0.21 \
	    top_width           1.64 \
	    top_spacing         1.64 \
    ]
    set drawdict [dict merge $sg13g2::ruleset $newdict $parameters]
    return [sg13g2::cap_draw $drawdict]
}

proc sg13g2::cap_rfcmim_draw {parameters} {
    set newdict [dict create \
	    guard		1 \
	    top_type 		m6 \
	    top_contact_type	via5 \
	    cap_type 		mimcap \
	    cap_contact_type	mimcc \
	    bot_type 		m5 \
	    bot_surround	0.6 \
	    cap_spacing		0.6 \
	    cap_surround	0.2 \
	    top_surround	0.0 \
	    end_surround	0.0 \
	    metal_surround	0.32 \
	    top_contact_size    0.62 \
	    bot_width           0.20 \
	    bot_spacing         0.21 \
	    top_width           1.64 \
	    top_spacing         1.64 \
	    cap_diff_spacing	3.00 \
	    contact_size	1.86 \
	    diff_width		2.00 \
    ]
    set drawdict [dict merge $sg13g2::ruleset $newdict $parameters]
    return [sg13g2::cap_draw $drawdict]
}

#----------------------------------------------------------------
# capacitor: Check device parameters for out-of-bounds values
#----------------------------------------------------------------

proc sg13g2::cap_check {devname parameters} {
    # In case wmax and/or lmax are undefined
    set lmax 0
    set wmax 0
    set ccov 100
    set tabwidth 1.0
    set bconnect 0

    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # Normalize distance units to microns
    set l [magic::spice2float $l]
    set l [magic::3digitpastdecimal $l] 
    set w [magic::spice2float $w]
    set w [magic::3digitpastdecimal $w] 

    set val   [magic::spice2float $val]
    set carea [magic::spice2float $carea]
    set cperi [magic::spice2float $cperi]
    set dc    [magic::spice2float $dc]

    if {$square == 1} {
        # Calculate L and W from value
	set a $carea
	set b [expr $cperi * 4]
	set c [expr -4 * $dc - $val]
	set l [expr ((-$b + sqrt($b * $b - (4 * $a * $c))) / (2 * $a))]
	dict set parameters l [magic::float2spice $l]
	set w $l
	dict set parameters w [magic::float2spice $w]
    } elseif {$l == 0} {
        # Calculate L from W and value
	set l [expr (($val + 4 * $dc - 2 * $w * $cperi) / ($w * $carea + 2 * $cperi))]
	dict set parameters l [magic::float2spice $l]
    } elseif {$w == 0} {
        # Calculate W from L and value
	set w [expr (($val + 4 * $dc - 2 * $l * $cperi) / ($l * $carea + 2 * $cperi))]
	dict set parameters w [magic::float2spice $w]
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
    if {[catch {expr abs($ccov)}]} {
	puts stderr "Capacitor contact coverage must be numeric!"
        dict set parameters ccov 100
    } elseif {[expr abs($ccov)] > 100} {
	puts stderr "Capaitor contact coverage can't be more than 100%"
        dict set parameters ccov 100
    }

    if {$bconnect == 1} {
	# The rfcmim device requires the tab width to be at least 1um and
	# less than the width.  The regular cmim device has no such
	# restrictions, so set limits to 0.2um (metal minimum width) and
	# the width of the capacitor.

        if {$devname == "cap_rfcmim"} {
	    if {$tabwidth < 1.0} {
		puts stderr "Bottom plate tab must be at least 1um!"
		dict set parameters tabwidth 1.0
	    } elseif {$tabwidth > [- $w 1.2]} {
		puts stderr "Bottom plate tab must be no larger than the capacitor width (less 1.2um)!"
		dict set parameters tabwidth [- $w 1.2]
	    }
	} else {
	    if {$tabwidth < 0.2} {
		puts stderr "Bottom plate tab must be at least minimum metal width!"
		dict set parameters tabwidth 0.2
	    } elseif {$tabwidth > $w} {
		puts stderr "Bottom plate tab must be no larger than the capacitor width!"
		dict set parameters tabwidth $w
	    }
	}
    }

    # Calculate value from L and W
    set cval [expr ($l * $w * $carea + 2 * ($l + $w) * $cperi - 4 * $dc)]
    dict set parameters val [magic::float2spice $cval]
    sg13g2::compute_ctot $parameters

    return $parameters
}

proc sg13g2::cap_cmim_check {parameters} {
    return [sg13g2::cap_check cap_cmim $parameters]
}

proc sg13g2::cap_rfcmim_check {parameters} {
    return [sg13g2::cap_check cap_rfcmim $parameters]
}

#----------------------------------------------------------------

#----------------------------------------------------------------
# MoM capacitor routines (cap_cmomf and cap_cmomi).  Capacitor
# layouts are created by interdigitating metal fingers, which
# yields the highest capacitance per unit area for metals 1 to 5.
# TopMetal1 and TopMetal2 (metal 6 and 7 in magic) are practically
# useless as capacitors and are not considered.  Layouts have
# been analyzed for parasitics and an approximate equation
# obtained for the capacitance per unit area given a specific
# metal stack.
#
# "square" is enabled by default so that reading the device from
# a netlist calculates w and l from the value and produces a
# square capacitor.
#----------------------------------------------------------------

proc sg13g2::cap_cmomf_defaults {} {
    return {w 2.00 l 2.00 value 6.368 class capacitor \
		mmin metal1 mmax metal5 square 1 subblock 0 \
		lmin 2.00 wmin 2.00 lmax 100.0 wmax 100.0}
}

proc sg13g2::cap_cmomi_defaults {} {
    return {w 2.00 l 2.00 value 4.4013 class capacitor \
		mmin metal1 mmax metal5 square 1 subblock 0 \
		feed double lmin 2.00 wmin 2.00 lmax 100.0 wmax 100.0}
}

#----------------------------------------------------------------
# Recalculate capacitor values from GUI entries.
# Recomputes W/L and Value as long as 2 of them are present
# (To be completed)
#----------------------------------------------------------------

proc sg13g2::cap_momf_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4 metal5}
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

proc sg13g2::cap_momi_recalc {field parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4 metal5}
    set mminidx [lsearch $metallist $mmin]
    set mmaxidx [lsearch $metallist $mmax]

    # Values taken from sg13g2_pycell_lib/ihp/cmomi_code.py
    set areacap 0.28
    for {set i [expr {$mminidx + 1}]} {$i <= $mmaxidx} {incr i} {
	set areacap [expr {$areacap + 0.27}]
    }

    # Parameters for _model_C_fF() from cmomi_code.py
    set uc_x 0.840
    set uc_y 0.890
    set t_bar 0.21

    switch  $field {
	value { 
	    # Given a new "value", calculate "w" and "l" by reversing
	    # the forward calculation below.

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
	    # Implements _model_C_fF() from cmomi_code.py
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

proc sg13g2::cap_mom_convert {device parameters} {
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
		set pdkparams [dict merge [sg13g2::${device}_defaults] $pdkparams]
		if {${device} == "cap_cmomf"} {
		    set pdkparams [sg13g2::cap_momf_recalc value $pdkparams]
		} else {
		    set pdkparams [sg13g2::cap_momi_recalc value $pdkparams]
		}
	    }
	    mmin -
	    mmax {
		# The netlist has the number of the metal, the toolkit its name
		if {[string is digit -strict $dvalue]} {
		    set dvalue metal$dvalue
		}
		dict set pdkparams [string tolower $key] $dvalue
	    }
	    feed {
		# The netlist can have the number of the feed, the toolkit has its name
		if {$dvalue in {0 1 2}} {
		    set dvalue [lindex {none same double} $dvalue]
		}
		dict set pdkparams [string tolower $key] $dvalue
	    }
	    default {
		# Allow unrecognized parameters to be passed unmodified
		dict set pdkparams $key $dvalue
	    }
	}
    }
    return $pdkparams
}

proc sg13g2::cap_cmomf_convert {parameters} {
    return [cap_mom_convert cap_cmomf $parameters]
}

proc sg13g2::cap_cmomi_convert {parameters} {
    return [cap_mom_convert cap_cmomi $parameters]
}

#----------------------------------------------------------------
# capacitor: Interactively specifies the fixed layout parameters
#----------------------------------------------------------------

proc sg13g2::cap_mom_dialog {device parameters} {
    # Editable fields:      w, l, nx, ny, val
    # Checked fields:  	    square, dummy

    magic::add_entry value "Estimated value (fF)" $parameters
    magic::add_entry l "Length (um)" $parameters
    magic::add_entry w "Width (um)" $parameters

    set sellist {metal1 metal2 metal3 metal4 metal5}
    magic::add_selectlist mmin "Bottom metal" $sellist $parameters metal1
    set sellist {metal1 metal2 metal3 metal4 metal5}
    magic::add_selectlist mmax "Top metal" $sellist $parameters metal5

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
	magic::add_dependency sg13g2::cap_momf_recalc $device sg13g2 l w mmin mmax value
    } else {
	magic::add_dependency sg13g2::cap_momi_recalc $device sg13g2 l w mmin mmax feed value
    }
}

proc sg13g2::cap_cmomf_dialog {parameters} {
    sg13g2::cap_mom_dialog cap_cmomf $parameters
}

proc sg13g2::cap_cmomi_dialog {parameters} {
    sg13g2::cap_mom_dialog cap_cmomi $parameters
}

#----------------------------------------------------------------
# capacitor: Check device parameters for out-of-bounds values
#----------------------------------------------------------------

proc sg13g2::cap_mom_check {devname parameters} {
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

    set metallist {metal1 metal2 metal3 metal4 metal5}
    set mminidx [lsearch $metallist $mmin]
    set mmaxidx [lsearch $metallist $mmax]

    if {$value <= 0.0} {
	puts stderr "Capacitor value must be strictly positive!"
	# User entered a bad value;  Recalculate a sane value from W
	if {$devname == "cap_cmomf"} {
	    set parameters [sg13g2::cap_momf_recalc w $parameters]
	} else {
	    set parameters [sg13g2::cap_momi_recalc w $parameters]
	}
    }
    if {$mminidx < 0} {
	puts stderr "Invalid capacitor bottom metal selection!"
	set mminidx 0
	dict set parameters mmin metal1
    }
    if {$mmaxidx < 0} {
	puts stderr "Invalid capacitor top metal selection!"
	set mmaxidx 4
	dict set parameters mmax metal5
    }
    if {$mminidx > $mmaxidx} {
	puts stderr "Capacitor highest metal must be >= lowest metal"
	if {$mmaxidx == 4} {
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

proc sg13g2::cap_cmomf_check {parameters} {
    return [sg13g2::cap_mom_check cap_cmomf $parameters]
}

proc sg13g2::cap_cmomi_check {parameters} {
    return [sg13g2::cap_mom_check cap_cmomi $parameters]
}

#---------------------------------------------------------
# Capacitor:  draw the device cap_cmomf
#---------------------------------------------------------

proc sg13g2::cap_cmomf_device {parameters} {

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
    #		Extra width given to metal5 for the larger via5.
    # edger:  Width of right edge.  Determined by the size of contacts.
    #		via5 does not contact on this side.
    # edget:  Width of top edge.  Determined by the size of contacts.
    #		Extra width given to metal5 for the larger via5.
    # edgeb:  Width of bottom edge.  Determined by the size of contacts.
    #		via5 does not contact on this side.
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
    #		(only relevant for via5).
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
    # 7. If the (thick) top metal is used, then the metal 5 edges are widened
    #	 on the top and left sides to accomodate the via5 contact.

    # Parameters:
    # mminidx:  Bottom metal (1 to 5)
    # mmaxidx:  Top metal (1 to 5)
    # w:        Width of capacitor layout
    # l:        Length (height) of capacitor layout
    # subblock: Add PWELLBLK under the device (disallows devices under the cap)

    # Add 1 to the list index so that the value is equal to the metal number
    set metallist {metal1 metal2 metal3 metal4 metal5}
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
	# then the extra amount is added to the edges.  For metal 5 when
	# metal 6 is present, the top and left sides have wide enough metal 5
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

	    # Contact right side (except for via5)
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

proc sg13g2::cap_cmomi_device {parameters} {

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
    # mminidx:  Bottom metal (1 to 5)
    # mmaxidx:  Top metal (1 to 5)
    # w:        Width of capacitor layout
    # l:        Length (height) of capacitor layout
    # subblock: Add PWELLBLK under the device (disallows devices under the cap)
    # feed:	"double":  Fingers are tied together on top and bottom with rails
    #		"same":  Fingers are tied together on bottom with double rail
    #		"none":  Fingers are left unconnected

    # Add 1 to the list index so that the value is equal to the metal number
    set metallist {metal1 metal2 metal3 metal4 metal5}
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
	set cext [sg13g2::unionbox $cext [sg13g2::getbox]]
	box position $nh -$ms
	box move e $ms
	paint m$m
	set cext [sg13g2::unionbox $cext [sg13g2::getbox]]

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
	set cext [sg13g2::unionbox $cext [sg13g2::getbox]]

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
    property MASKHINTS_CMOMI [sg13g2::getbox]

    # Set a property on this cell so that the entire cell extracts as a
    # modeled capacitor component using the IHP device model.  Note that
    # handling the capacitor this way loses the parasitic to substrate,
    # since the device model is a 2-terminal device.

    if {$value != 0} {
	# The feed is a number: 0 none, 1 same, 2 double (Xyce needs it)
	set feednum [lsearch {none same double} $feed]
	set propstr "csubckt cap_cmomi 0 0 1 1 "
	append propstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d feed=%d subblock=%d " \
		$w $l $mminidx $mmaxidx $feednum $subblock]
	append propstr "mm_ok=1 c1 0 0 c2 0 0"
	property string device $propstr
    }

    # Restore units used prior to calling this procedure
    units {*}$curunits
    tech revert
}

#----------------------------------------------------------------

proc sg13g2::cap_cmomf_draw {parameters} {
    set drawdict [dict merge $sg13g2::ruleset $parameters]
    return [sg13g2::cap_cmomf_device $drawdict]
}

proc sg13g2::cap_cmomi_draw {parameters} {
    set drawdict [dict merge $sg13g2::ruleset $parameters]
    return [sg13g2::cap_cmomi_device $drawdict]
}

#----------------------------------------------------------------
# Extraction methods (magic version 8.3.720 and up;  for earlier
# versions, the "property device" method works)
#----------------------------------------------------------------

proc sg13g2::cap_cmomf_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4 metal5}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    set extstr "csubckt cap_cmomf 0 0 1 1 "
    append extstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d subblock=%d " \
		$w $l $mminidx $mmaxidx $subblock]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

proc sg13g2::cap_cmomi_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    set metallist {metal1 metal2 metal3 metal4 metal5}
    set mminidx [+ [lsearch $metallist $mmin] 1]
    set mmaxidx [+ [lsearch $metallist $mmax] 1]

    # The feed is a number: 0 none, 1 same, 2 double (Xyce needs it)
    set feednum [lsearch {none same double} $feed]

    set extstr "csubckt cap_cmomi 0 0 1 1 "
    append extstr [format "w=%.3fu l=%.3fu mmin=%d mmax=%d subblock=%d feed=%d " \
		$w $l $mminidx $mmaxidx $subblock $feednum]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

#-----------------------------------------------------------------------
# Additional support for the klayout pcells cmomi and cmomf.
# Only the "_extract" and "_import" procedures are required to get
# correct extraction from KLayout pcells.  Additional support can be
# provided by adding the other gencell routines.  The _extract
# procedure works only with magic version 8.3.720 or later.
#-----------------------------------------------------------------------

proc SG13_dev::cmomi_import {parameters} {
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

proc SG13_dev::cmomi_extract {parameters} {
    # Set a local variable for each parameter (e.g., $l, $w, etc.)
    foreach key [dict keys $parameters] {
        set $key [dict get $parameters $key]
    }

    # The "subblock" parameter is defined true/false but the model uses 1/0
    set subblocklist {false true}
    set subblockint [lsearch $subblocklist $subblock]

    # The feed is a number: 0 none, 1 same, 2 double (Xyce needs it)
    set feednum [lsearch {none same double} $feed]

    set extstr "csubckt cap_cmomi 0 0 1 1 "
    append extstr [format "w=%s l=%s mmin=%s mmax=%s subblock=%d feed=%d " \
		$w $l $mmin $mmax $subblockint $feednum]
    append extstr "mm_ok=1 c1 0 0 c2 0 0"

    # Return the line to add to the .ext file when extracting
    return $extstr
}

proc SG13_dev::cmomf_import {parameters} {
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

proc SG13_dev::cmomf_extract {parameters} {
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
