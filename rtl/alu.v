module alu(input [31:0] a,
           input [31:0] b, 
           input [3:0] alu_control,
           output reg [31:0] result
);

wire [63:0] a_ext = {{32{a[31]}}, a};
wire [63:0] a_ext_shifted = a_ext >> b[4:0];

    always @ (*)
    case (alu_control)                  //numbering scheme for cases are different to make decoding simpler later on
        4'b0000: result = a + b;        //add
        4'b1000: result = a - b;        //sub
        4'b0100: result = a ^ b;        //xor
        4'b0110: result = a | b;        //or
        4'b0111: result = a & b;        //and
        4'b0001: result = a << b[4:0];  //sll
        4'b0101: result = a >> b[4:0];  //srl
        4'b0011: result = {31'd0, (a < b)}; //sltu
        4'b0010: result = {31'd0, (a[31] != b[31]) ? a[31] : (a < b)}; //slt
        4'b1101: result = a_ext_shifted[31:0];
        default: result = 32'd0;
    endcase

endmodule