module alu_tb;                // no ports: nothing connects to a testbench from outside

    reg  [31:0] a, b;           // inputs we control  -> reg (we assign them values)
    reg  [3:0] alu_control;            
    wire [31:0] result;             // output we observe  -> wire (the adder drives it)

    alu dut(a, b, alu_control, result);       // place one adder and connect it, same as in your labs
                                // "dut" = device under test, just a common name

    initial begin               // runs once at the start of the simulation, top to bottom like a script
        a = 32'd5;               // "flip the switches"
        b = 32'd3;
        alu_control = 4'b0000;
        #1;                     // wait 1 time unit so the output has updated
        $display("result = %0d", result);   // print to the terminal (%d = show it as a decimal number)

        if (result == 32'd8)
            $display("PASS");
        else
            $display("FAIL");

        $finish;                // end the simulation
    end
endmodule