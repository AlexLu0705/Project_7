onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -radix hexadecimal /hart_tb/dut/if_id_inst
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_ex_inst
add wave -noupdate -radix hexadecimal /hart_tb/dut/ex_mem_inst
add wave -noupdate -radix hexadecimal /hart_tb/dut/mem_wb_inst
add wave -noupdate -radix hexadecimal /hart_tb/dut/if_id_pc
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_ex_pc
add wave -noupdate -radix hexadecimal /hart_tb/dut/ex_mem_pc
add wave -noupdate -radix hexadecimal /hart_tb/dut/mem_wb_pc
add wave -noupdate -radix hexadecimal /hart_tb/dut/core_alu/i_op1
add wave -noupdate -radix hexadecimal /hart_tb/dut/core_alu/i_op2
add wave -noupdate -radix hexadecimal /hart_tb/dut/core_alu/o_result
add wave -noupdate -radix hexadecimal /hart_tb/dut/rf/i_rs1_raddr
add wave -noupdate -radix hexadecimal /hart_tb/dut/rf/i_rs2_raddr
add wave -noupdate -radix hexadecimal /hart_tb/dut/rf/memory
add wave -noupdate /hart_tb/dut/rf/i_rd_waddr
add wave -noupdate /hart_tb/dut/rf/i_rd_wen
add wave -noupdate -radix hexadecimal /hart_tb/dut/rf/o_rs1_rdata
add wave -noupdate -radix hexadecimal /hart_tb/dut/rf/o_rs2_rdata
add wave -noupdate -radix hexadecimal /hart_tb/dut/o_dmem_addr
add wave -noupdate -radix hexadecimal /hart_tb/dut/o_dmem_wdata
add wave -noupdate /hart_tb/dut/o_dmem_wen
add wave -noupdate -radix binary /hart_tb/dut/forward_a_id
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_forwarded_rs1
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_ex_rs1_data
add wave -noupdate /hart_tb/dut/id_mem_write
add wave -noupdate /hart_tb/dut/id_ex_mem_write
add wave -noupdate /hart_tb/dut/ex_mem_mem_write
add wave -noupdate -radix hexadecimal /hart_tb/dut/dat_align/data
add wave -noupdate -radix hexadecimal /hart_tb/dut/dat_align/data_output
add wave -noupdate -radix hexadecimal /hart_tb/dut/dat_align/data_testbench_output
add wave -noupdate -radix hexadecimal /hart_tb/dut/o_retire_dmem_rdata
add wave -noupdate -radix hexadecimal /hart_tb/retire_dmem_rdata
add wave -noupdate /hart_tb/dut/is_branch_or_jalr_in_id
add wave -noupdate /hart_tb/dut/hdu/ctrl_mux
add wave -noupdate /hart_tb/dut/hdu/if_id_write
add wave -noupdate /hart_tb/dut/hdu/pc_write
add wave -noupdate /hart_tb/dut/branch_taken
add wave -noupdate -radix hexadecimal /hart_tb/dut/branch_target
add wave -noupdate -radix hexadecimal /hart_tb/dut/branch_pc_base
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_imm
add wave -noupdate -radix hexadecimal /hart_tb/dut/pc_next
add wave -noupdate -radix hexadecimal /hart_tb/dut/pc_reg
add wave -noupdate -radix binary /hart_tb/dut/fwd/forward_a_id
add wave -noupdate -radix binary /hart_tb/dut/fwd/forward_b_id
add wave -noupdate /hart_tb/dut/fwd/if_id_rs1
add wave -noupdate /hart_tb/dut/fwd/mem_wb_rd
add wave -noupdate /hart_tb/dut/fwd/mem_wb_reg_write
add wave -noupdate /hart_tb/dut/fwd/forward_a_ex
add wave -noupdate /hart_tb/dut/fwd/forward_b_ex
add wave -noupdate /hart_tb/dut/mem_wb_mem_to_reg
add wave -noupdate -radix hexadecimal /hart_tb/dut/mem_wb_mem_data
add wave -noupdate -radix hexadecimal /hart_tb/dut/ex_forwarded_rs1
add wave -noupdate /hart_tb/dut/id_jalr
add wave -noupdate -radix hexadecimal /hart_tb/dut/id_forwarded_rs1
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {310000 ps} 0}
quietly wave cursor active 1
configure wave -namecolwidth 209
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ps
update
WaveRestoreZoom {200514 ps} {410500 ps}
