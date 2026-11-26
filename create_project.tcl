# Creeaza proiectul Vivado pentru Lucrarea 3 (RISC-V pipeline complet: IF, ID, EX, MEM, WB + hazard + forwarding).
# In Vivado: Tools -> Run Tcl Script... -> alegi acest fisier.
set origin [file dirname [file normalize [info script]]]

create_project riscv_pipeline $origin/vivado_project -part xc7a100tcsg324-1 -force

add_files -fileset sources_1 [list \
    $origin/src/adder.v \
    $origin/src/mux2_1.v \
    $origin/src/mux3_1.v \
    $origin/src/PC.v \
    $origin/src/instruction_memory.v \
    $origin/src/IF.v \
    $origin/src/IF_ID_reg.v \
    $origin/src/control_path.v \
    $origin/src/registers.v \
    $origin/src/imm_gen.v \
    $origin/src/ID.v \
    $origin/src/hazard_detection.v \
    $origin/src/ID_EX_reg.v \
    $origin/src/ALUcontrol.v \
    $origin/src/ALU.v \
    $origin/src/forwarding.v \
    $origin/src/EX.v \
    $origin/src/EX_MEM_reg.v \
    $origin/src/data_memory.v \
    $origin/src/branch_control.v \
    $origin/src/MEM_WB_reg.v \
    $origin/src/RISC_V.v \
    $origin/src/code.mem ]

add_files -fileset sim_1 [list $origin/src/test_riscv.v]

set_property top RISC_V [get_filesets sources_1]
set_property top RISC_V_TB [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1

puts "Proiect creat in $origin/vivado_project"
