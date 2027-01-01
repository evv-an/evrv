module core(input clk,
            input rst,
            input [31:0] imem_rdata,
            input [31:0] dmem_rdata,
            input dmem_ready,
            input imem_ready,
            output [31:0] imem_addr,
            output [31:0] dmem_addr,
            output [31:0] dmem_wdata,
            output [3:0] dmem_be,
            output dmem_valid,
            output imem_valid,
            output dmem_we
);

reg [31:0] pc;
reg [31:0] instr;
reg have_instr;
wire [31:0] pc_plus4 = pc + 32'd4;

wire [11:0] imm_i = instr[31:20];
wire [31:0] imm_i_ext = {{20{imm_i[11]}}, imm_i};
wire [11:0] imm_s = {instr[31:25], instr[11:7]};
wire [31:0] imm_s_ext = {{20{imm_s[11]}}, imm_s};
wire [12:0] imm_b = {instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
wire [31:0] imm_b_ext = {{19{imm_b[12]}}, imm_b};
wire [31:0] imm_u = {instr[31:12], {12{1'b0}}};
wire [20:0] imm_j = {instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
wire [31:0] imm_j_ext = {{11{imm_j[20]}}, imm_j};
wire [4:0] rs1 = instr[19:15];
wire [4:0] rs2 = instr[24:20];
wire [2:0] funct3 = instr[14:12];
wire [4:0] rd = instr[11:7];
wire [6:0] opcode = instr[6:0];

wire [31:0] alu_result;
wire [31:0] rs1_data;
wire [31:0] rs2_data;
wire [31:0] load_data = dmem_rdata;

wire is_load = (opcode == 7'b0000011) ? 1'b1 : 1'b0;
wire is_store = (opcode == 7'b0100011) ? 1'b1 : 1'b0;
wire stall = ((is_load || is_store) && !dmem_ready) ? 1'b1 : 1'b0;
wire done = (have_instr && !stall) ? 1'b1 : 1'b0;
wire is_itype = (opcode == 7'b0010011) ? 1'b1 : 1'b0;
wire is_rtype = (opcode == 7'b0110011) ? 1'b1 : 1'b0;
wire is_lui = (opcode == 7'b0110111) ? 1'b1 : 1'b0;
wire is_auipc = (opcode == 7'b0010111) ? 1'b1 : 1'b0;
wire is_jal = (opcode == 7'b1101111) ? 1'b1 : 1'b0; // j-type
wire is_jalr = (opcode == 7'b1100111) ? 1'b1 : 1'b0; // i-type
wire [31:0] jalr_target = {alu_result[31:1], 1'b0};
wire reg_write = ((is_load || is_rtype || is_itype || is_lui || is_auipc || is_jal || is_jalr) && done) ? 1'b1 : 1'b0;
wire is_branch = (opcode == 7'b1100011) ? 1'b1 : 1'b0;
wire br_eq = (rs1_data == rs2_data);
wire br_lt = (rs1_data[31] != rs2_data[31]) ? rs1_data[31] : (rs1_data < rs2_data);
wire br_ltu = (rs1_data < rs2_data);
wire take_branch = is_branch && ((funct3 == 3'b000) ? br_eq :
                                 (funct3 == 3'b001) ? !br_eq :
                                 (funct3 == 3'b100) ? br_lt :
                                 (funct3 == 3'b101) ? !br_lt :
                                 (funct3 == 3'b110) ? br_ltu :
                                 (funct3 == 3'b111) ? !br_ltu :
                                                      1'b0);
wire [31:0] pc_next = take_branch ? (pc + imm_b_ext)  : 
                      is_jal      ? (pc + imm_j_ext)  : 
                      is_jalr     ? (jalr_target)     : 
                                    pc_plus4;

wire [7:0] load_byte = (alu_result[1:0] == 2'b00) ? load_data[7:0] :
                       (alu_result[1:0] == 2'b01) ? load_data[15:8] :
                       (alu_result[1:0] == 2'b10) ? load_data[23:16] :
                                                    load_data[31:24];
wire [15:0] load_half = (alu_result[1] == 1'b0) ? load_data[15:0] : load_data[31:16];
wire [31:0] load_value = (funct3 == 3'b000) ? {{24{load_byte[7]}}, load_byte} :
                         (funct3 == 3'b001) ? {{16{load_half[15]}}, load_half} : 
                         (funct3 == 3'b100) ? {24'd0, load_byte} :
                         (funct3 == 3'b101) ? {16'd0, load_half} : 
                                              load_data;
wire [31:0] store_data = (funct3 == 3'b000) ? {4{rs2_data[7:0]}} :
                         (funct3 == 3'b001) ? {2{rs2_data[15:0]}} :
                                              rs2_data;
wire [3:0] byte_en = (funct3 == 3'b000) ? (4'b0001 << alu_result[1:0]) :
                     (funct3 == 3'b001) ? (4'b0011 << alu_result[1:0]) :
                                          4'b1111; 

wire [31:0] alu_b = is_rtype ? rs2_data : (is_store ? imm_s_ext : imm_i_ext);
wire [31:0] wb_data = (is_load == 1'b1)  ? load_value   : 
                      (is_lui == 1'b1)   ? imm_u        :
                      (is_auipc == 1'b1) ? (imm_u + pc) :
                      (is_jal == 1'b1)   ? (pc_plus4)   :
                      (is_jalr == 1'b1)  ? (pc_plus4)   :
                                           alu_result;

wire [3:0] alu_control = (is_load || is_store || is_jalr) ? 4'b0000 : (is_rtype == 1'b1 || funct3 == 3'b101) ? {instr[30], funct3} : {1'b0, funct3};

assign imem_addr = pc;
assign imem_valid = (have_instr == 1'b0) ? 1'b1 : 1'b0;
assign dmem_addr = alu_result;
assign dmem_wdata = store_data;
assign dmem_be = byte_en;
assign dmem_we = is_store;
assign dmem_valid = (have_instr && (is_load || is_store)) ? 1'b1 : 1'b0;

regfile my_regfile(clk, reg_write, rs1, rs2, rd, wb_data, rs1_data, rs2_data);
alu my_alu(rs1_data, alu_b, alu_control, alu_result);

always @ (posedge clk)
    if (rst)
        pc <= 32'd0;
    else if (done)
        pc <= pc_next;

always @ (posedge clk)
    if (rst)
        have_instr <= 1'b0;
    else if (imem_ready && !have_instr) begin
        instr <= imem_rdata;
        have_instr <= 1'b1; end
    else if (done)
        have_instr <= 1'b0;

endmodule