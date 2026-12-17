module core_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    core dut(clk, rst);

    initial begin
        @(negedge clk);   // hold reset through the first rising edge, so pc starts at 0
        rst = 0;

        repeat (3) begin
            $display("pc=%h  instr=%h", dut.pc, dut.instr);
            @(negedge clk);
        end

        $finish;
    end

endmodule
