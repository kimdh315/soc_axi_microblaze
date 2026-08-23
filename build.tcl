# =============================================================
# build.tcl — Regenerate the Vivado project from tracked sources
#
# Usage (Vivado Tcl Shell):
#   cd <repo>/axi-microblaze-soc
#   source build.tcl
#
# Tracked inputs used here:
#   ip_repo/                 pre-packaged custom AXI IPs (contain all peripheral RTL)
#   bd/design_1.tcl          block design exported with write_bd_tcl
#   bd/design_1_wrapper.v    HDL wrapper for the block design (committed)
#   xdc/                     constraints
# Everything generated lands under vivado_prj/ (git-ignored).
# =============================================================

set repo_dir [file normalize [file dirname [info script]]]
set part     xc7a35tcpg236-1
set proj     soc

# 1. Fresh project (all generated output isolated under vivado_prj/)
create_project -force $proj $repo_dir/vivado_prj -part $part

# 2. Register the ALREADY-PACKAGED custom IPs so the block design can find them.
#    ip_repo/ is committed and contains all peripheral RTL, so nothing is
#    re-packaged and no RTL is added at the top level.
set_property ip_repo_paths $repo_dir/ip_repo [current_project]
update_ip_catalog

# 3. Constraints
add_files -fileset constrs_1 [glob -nocomplain $repo_dir/xdc/*.xdc]

# 4. Rebuild the block design from its exported Tcl.
#    design_1.tcl was produced by:  write_bd_tcl ./bd/design_1.tcl
#    The block design pulls each custom IP (and its RTL) from ip_repo/.
source $repo_dir/bd/design_1.tcl

# 5. Add the committed HDL wrapper and set it as top.
#    (No make_wrapper: the wrapper is version-controlled in bd/, which avoids
#     the .gen vs .srcs path differences between Vivado versions.)
add_files -norecurse $repo_dir/bd/design_1_wrapper.v
set_property top design_1_wrapper [current_fileset]

update_compile_order -fileset sources_1

puts ""
puts "=== Project regenerated at: $repo_dir/vivado_prj/$proj.xpr ==="
puts "Open it in the GUI, or run synthesis/implementation in batch."