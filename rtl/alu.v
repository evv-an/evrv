module alu(input [31:0] a,
           input [31:0] b, 
           input [3:0] alu_control,
           output reg [31:0] result
);


    always @ (*)
    case (alu_control)
        4'b0000: result = a + b;
        default: result = 32'd0;
    endcase

endmodule