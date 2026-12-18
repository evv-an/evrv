module core(input clk,
            input rst
);

reg [31:0] pc;
reg [31:0] imem [0:255];

initial $readmemh("sim/program.hex", imem);
wire [31:0] instr = imem[pc[9:2]];
wire [11:0] imm_i = instr[31:20];
wire [31:0] imm_i_ext = {{20{imm_i[11]}}, imm_i};
wire [4:0] rs1 = instr[19:15];
wire [4:0] rs2 = instr[24:20];
wire [2:0] funct3 = instr[14:12];
wire [4:0] rd = instr[11:7];
wire [6:0] opcode = instr[6:0];

wire [31:0] alu_result;
wire [31:0] rs1_data;
wire [31:0] rs2_data;

wire is_rtype = (opcode == 7'b0110011) ? 1'b1 : 1'b0;
wire [31:0] alu_b = is_rtype ? rs2_data : imm_i_ext;

wire [3:0] alu_control = ((is_rtype == 1'b1) || (funct3 == 3'b101)) ? {instr[30], funct3} : {1'b0, funct3};

regfile my_regfile(clk, 1'b1, rs1, rs2, rd, alu_result, rs1_data, rs2_data);
alu my_alu(rs1_data, alu_b, alu_control, alu_result);

always @ (posedge clk)
    if (rst)
        pc <= 32'd0;
    else
        pc <= pc + 32'd4;


endmodule