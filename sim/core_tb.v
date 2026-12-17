module core_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    core dut(clk, rst);

    integer errors = 0;

    task check_reg(input [4:0] r, input [31:0] expected);
    begin
        if (dut.my_regfile.regs[r] == expected)
            $display("PASS  x%0d=%h", r, dut.my_regfile.regs[r]);
        else begin
            $display("FAIL  x%0d=%h  expected=%h", r, dut.my_regfile.regs[r], expected);
            errors = errors + 1;
        end
    end
    endtask

    initial begin
        @(negedge clk);   // hold reset through the first rising edge, so pc starts at 0
        rst = 0;

        repeat (3) begin
            $display("pc=%h  instr=%h", dut.pc, dut.instr);
            @(negedge clk);
        end

        check_reg(5'd1, 32'd5);
        check_reg(5'd2, 32'd8);
        check_reg(5'd3, 32'd7);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
