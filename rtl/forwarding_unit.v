`default_nettype none

module forwarding_unit (
    input wire [4:0] id_ex_rs1, // EX-stage RS1
    input wire [4:0] id_ex_rs2, // EX-stage RS2
    input wire [4:0] if_id_rs1, // ID-stage RS1
    input wire [4:0] if_id_rs2, // ID-stage RS2
    input wire [4:0] id_ex_rd, // EX-stage RD
    input wire [4:0] ex_mem_rd, // MEM-stage RD
    input wire [4:0] mem_wb_rd, // WB-stage RD
    input wire id_ex_reg_write,
    input wire ex_mem_mem_read,
    input wire ex_mem_reg_write, // MEM-stage reg_write
    input wire mem_wb_reg_write, // WB-stage reg_write

    // To forward to ID stage, it must take from all earlier stages, IE, there must be a forwarded to ID from EX, MEM, and WB. Additionally, in the MEM stage, we must choose whether or not to forward from the previous ALU input, or from the web 

    // Forwarding to EX stage (ALU)
    // 00: from ID/EX (no hazard)
    // 10: from EX/MEM (earlier ALU result)
    // 01: from MEM/WB (earlier ALU result)
    // 11: fomm EX/MEM (earlier memory)
    output wire [1:0] forward_a_ex,
    output wire [1:0] forward_b_ex,

    // Forwarding to ID stage (Branch Comparator / JALR)
    // 00: from Register File (no hazard)
    // 10: from EX/MEM (earlier ALU result)
    // 01: from MEM/WB (earlier ALU result)
    // 11: from EX/MEM (earlier memory)
    output wire [1:0] forward_a_id,
    output wire [1:0] forward_b_id
);          

    assign forward_a_id = (id_ex_reg_write && (id_ex_rd != 0) && (id_ex_rd == if_id_rs1)) ? 2'b01 :
                          (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs1)) ? 2'b10 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs1)) ? 2'b11 :
                           2'b00;

    assign forward_b_id = (id_ex_reg_write && (id_ex_rd != 0) && (id_ex_rd == if_id_rs2)) ? 2'b01 :
                          (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs2)) ? 2'b10 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs2)) ? 2'b11 :
                          2'b00;

    assign forward_a_ex = (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs1)) ? 2'b01 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs1)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rs1)) ? 2'b11 : 
                          2'b00;

    assign forward_b_ex = (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs2)) ? 2'b01 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs2)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rs2)) ? 2'b11 : 
                          2'b00;

    /**assign forward_a_id = (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs1)) ? 2'b11 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs1)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == if_id_rs1)) ? 2'b01 :
                           2'b00;

    assign forward_b_id = (ex_mem_reg_write && ex_mem_mem_read && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs2)) ? 2'b11 :
                          (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == if_id_rs2)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == if_id_rs2)) ? 2'b01 :
                          2'b00;

    assign forward_a_ex = (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs1)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rs1)) ? 2'b01 : 2'b00;

    assign forward_b_ex = (ex_mem_reg_write && (ex_mem_rd != 0) && (ex_mem_rd == id_ex_rs2)) ? 2'b10 :
                          (mem_wb_reg_write && (mem_wb_rd != 0) && (mem_wb_rd == id_ex_rs2)) ? 2'b01 : 2'b00; **/
                        
endmodule
`default_nettype wire