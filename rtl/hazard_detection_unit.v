`default_nettype none

module hazard_detection_unit (
    input wire id_ex_mem_read,
    input wire [4:0] id_ex_rd,
    input wire [4:0] if_id_rs1,
    input wire [4:0] if_id_rs2,
    
    input wire is_branch_or_jalr_in_id,
    input wire id_ex_reg_write,
    input wire ex_mem_mem_read,
    input wire [4:0] ex_mem_rd,

    input wire [31:0] id_ex_inst,

    output wire stall
);
                        // Due to forwarding unit and RF bypassing, we only will stall in case of load to use, where register values are needed in ID stage, but they come out of data memory
    assign stall = ((id_ex_mem_read && (id_ex_rd != 0) && ((id_ex_rd == if_id_rs1) || (id_ex_rd == if_id_rs2))) && id_ex_inst != 32'h00000013) ? 1'b1 : 1'b0;

endmodule

`default_nettype wire