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
wire [2:0] funct3 = instr[14:12];
wire [4:0] rd = instr[11:7];
wire [6:0] opcode = instr[6:0];

always @ (posedge clk)
    if (rst)
        pc <= 32'd0;
    else
        pc <= pc + 32'd4;


endmodule