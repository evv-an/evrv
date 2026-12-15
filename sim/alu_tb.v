module alu_tb;                // no ports: nothing connects to a testbench from outside

    reg  [31:0] a, b;           // inputs we control  -> reg (we assign them values)
    reg  [3:0] alu_control;            
    wire [31:0] result;             // output we observe  -> wire

    alu dut(a, b, alu_control, result);
                                

    initial begin               
        a = 32'd5;               
        b = 32'd3;
        alu_control = 4'b0000;
        #1;                     
        $display("result = %0d", result);   

        if (result == 32'd8)
            $display("PASS");
        else
            $display("FAIL");
        
        //sub
        a = 32'd5;
        b = 32'd3;
        alu_control = 4'b1000;
        #1;
        $display("result = %0d", result);

        if (result == 32'd2)
            $display("PASS");
        else
            $display("FAIL");

        //xor
        a = 32'd5;
        b = 32'd3;
        alu_control = 4'b0100;
        #1;
        $display("result = %0d", result);

        if (result == 32'd6)
            $display("PASS");
        else
            $display("FAIL");

        //or
        a = 32'd5;
        b = 32'd3;
        alu_control = 4'b0110;
        #1;
        $display("result = %0d", result);

        if (result == 32'd7)
            $display("PASS");
        else
            $display("FAIL");
        
        //and
        a = 32'd5;               
        b = 32'd3;
        alu_control = 4'b0111;
        #1;                     
        $display("result = %0d", result);

        if (result == 32'd1)
            $display("PASS");
        else
            $display("FAIL");

        $finish;                // end the simulation
    end
endmodule