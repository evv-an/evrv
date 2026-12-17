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

        repeat (14) begin
            $display("pc=%h  instr=%h", dut.pc, dut.instr);
            @(negedge clk);
        end

        check_reg(5'd1,  32'h00000005);   // addi
        check_reg(5'd2,  32'h00000008);   // addi
        check_reg(5'd3,  32'h00000007);   // addi, negative immediate
        check_reg(5'd4,  32'h00000001);   // slti
        check_reg(5'd5,  32'h00000000);   // slti, negative immediate
        check_reg(5'd6,  32'h00000001);   // sltiu
        check_reg(5'd7,  32'h000000F8);   // xori
        check_reg(5'd8,  32'h00000037);   // ori
        check_reg(5'd9,  32'h00000003);   // andi
        check_reg(5'd10, 32'h00000050);   // slli
        check_reg(5'd11, 32'hFFFFFFF0);   // addi
        check_reg(5'd12, 32'h0FFFFFFF);   // srli
        check_reg(5'd13, 32'hFFFFFFFC);   // srai
        check_reg(5'd14, 32'hFFFFFFFA);   // xori with -1 (bitwise NOT)

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
