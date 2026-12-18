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

    task check_mem(input [7:0] w, input [31:0] expected);
    begin
        if (dut.dmem[w] == expected)
            $display("PASS  dmem[%0d]=%h", w, dut.dmem[w]);
        else begin
            $display("FAIL  dmem[%0d]=%h  expected=%h", w, dut.dmem[w], expected);
            errors = errors + 1;
        end
    end
    endtask

    initial begin
        @(negedge clk);   // hold reset through the first rising edge, so pc starts at 0
        rst = 0;

        repeat (35) begin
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
        check_reg(5'd15, 32'h0000000D);   // add
        check_reg(5'd16, 32'hFFFFFFFD);   // sub
        check_reg(5'd17, 32'h00000028);   // sll
        check_reg(5'd18, 32'h00000001);   // slt
        check_reg(5'd19, 32'h00000000);   // sltu
        check_reg(5'd20, 32'h000000CF);   // xor
        check_reg(5'd21, 32'h1FFFFFFE);   // srl
        check_reg(5'd22, 32'hFFFFFFFE);   // sra
        check_reg(5'd23, 32'h000000FF);   // or
        check_reg(5'd24, 32'h00000030);   // and
        check_reg(5'd25, 32'h00000005);   // add reading x0 after a write to x0
        check_reg(5'd26, 32'h00000004);   // addi
        check_reg(5'd27, 32'hDEADBEEF);   // lw, address 0
        check_reg(5'd28, 32'h12345678);   // lw, address 4
        check_reg(5'd29, 32'hCAFEF00D);   // lw, base register + offset
        check_reg(5'd30, 32'hDEADBEEF);   // lw, negative offset
        check_reg(5'd31, 32'h0000000D);   // lw reading back a stored word
        check_mem(8'd3,  32'h0000000D);   // sw
        check_mem(8'd5,  32'hFFFFFFFD);   // sw, base register + offset
        check_mem(8'd0,  32'h000000F8);   // sw, negative offset

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
