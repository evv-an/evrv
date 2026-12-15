module alu_tb;                // no ports: nothing connects to a testbench from outside

    reg  [31:0] a, b;           // inputs we control  -> reg (we assign them values)
    reg  [3:0] alu_control;            
    wire [31:0] result;             // output we observe  -> wire

    alu dut(a, b, alu_control, result);

    task check(input [3:0] op, input [31:0] x, input [31:0] y, input [31:0] expected);
    begin
        alu_control = op;
        a = x;
        b = y;
        #1;
        if (result == expected)
            $display("PASS  op=%b  a=%h  b=%h  result=%h (%0d)", op, x, y, result, result);
        else
            $display("FAIL  op=%b  a=%h  b=%h  result=%h  expected=%h", op, x, y, result, expected);
    end
    endtask                            

    initial begin               
        check(4'b0000, 32'd5, 32'd3, 32'd8);   // add
        check(4'b1000, 32'd5, 32'd3, 32'd2);   // sub
        check(4'b0100, 32'd5, 32'd3, 32'd6);   // xor
        check(4'b0110, 32'd5, 32'd3, 32'd7);   // or
        check(4'b0111, 32'd5, 32'd3, 32'd1);   // and
        check(4'b0001, 32'd5, 32'd3, 32'd40);   // sll 
        check(4'b0101, 32'd5, 32'd3, 32'd0);   // srl
        check(4'b0001, 32'd1, 32'd33, 32'd2);   // edge case
        check(4'b0101, 32'h80000000, 32'd4, 32'h08000000);  // edge case
        check(4'b0101, 32'hFFFFFFFF, 32'd0, 32'hFFFFFFFF);  // edge case
        check(4'b0011, 32'd3, 32'd5, 32'd1);   // sltu: 3 < 5?
        check(4'b0011, 32'd5, 32'd3, 32'd0);   // sltu: 5 < 3?
        check(4'b0011, 32'hFFFFFFFF, 32'd1, 32'd0);   // sltu: huge unsigned vs 1
        check(4'b0010, 32'd3, 32'd5, 32'd1);   // slt: 3 < 5
        check(4'b0010, 32'hFFFFFFFF, 32'd1, 32'd1);   // slt: -1 < 1
        check(4'b0010, 32'd1, 32'hFFFFFFFF, 32'd0);   // slt: 1 < -1
        check(4'b0010, 32'hFFFFFFFD, 32'hFFFFFFFF, 32'd1);   // slt: -3 < -1
        check(4'b1101, 32'h80000000, 32'd4, 32'hF8000000);   // sra: negative, sign bit copies in
        check(4'b1101, 32'h70000000, 32'd4, 32'h07000000);   // sra: positive, behaves like srl
        check(4'b1101, 32'hFFFFFFF0, 32'd2, 32'hFFFFFFFC);   // sra: -16 >> 2

        $finish;                               // end the simulation
    end
endmodule