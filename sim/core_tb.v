module core_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    soc dut(.clk(clk), .rst(rst));

    localparam DATA_WORD = 256;   // data region starts at byte 0x400

    reg [31:0] image [0:4095];
    reg [31:0] word;
    integer i;
    integer errors = 0;
    integer cycles;

    task check_reg(input [4:0] r, input [31:0] expected);
    begin
        if (dut.mycore.my_regfile.regs[r] == expected)
            $display("PASS  x%0d=%h", r, dut.mycore.my_regfile.regs[r]);
        else begin
            $display("FAIL  x%0d=%h  expected=%h", r, dut.mycore.my_regfile.regs[r], expected);
            errors = errors + 1;
        end
    end
    endtask

    task check_mem(input [7:0] w, input [31:0] expected);
    begin
        word = {dut.mymemory.lane3.mem[DATA_WORD + w], dut.mymemory.lane2.mem[DATA_WORD + w],
                dut.mymemory.lane1.mem[DATA_WORD + w], dut.mymemory.lane0.mem[DATA_WORD + w]};
        if (word == expected)
            $display("PASS  data[%0d]=%h", w, word);
        else begin
            $display("FAIL  data[%0d]=%h  expected=%h", w, word, expected);
            errors = errors + 1;
        end
    end
    endtask

    // memory is split into byte lanes, so words go through a buffer
    task load_image;
        for (i = 0; i < 4096; i = i + 1) begin
            dut.mymemory.lane0.mem[i] = image[i][7:0];
            dut.mymemory.lane1.mem[i] = image[i][15:8];
            dut.mymemory.lane2.mem[i] = image[i][23:16];
            dut.mymemory.lane3.mem[i] = image[i][31:24];
        end
    endtask

    // run one instruction to completion (loads stall for a cycle)
    task step;
    begin
        $display("pc=%h  instr=%h", dut.mycore.pc, dut.mycore.instr);
        while (dut.mycore.stall)
            @(negedge clk);
        @(negedge clk);
    end
    endtask

    initial begin
        $readmemh("sim/program.hex", image);
        $readmemh("sim/data.hex", image, DATA_WORD);
        load_image;

        @(negedge clk);   // hold reset through the first rising edge, so pc starts at 0
        rst = 0;

        repeat (35) step;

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
        check_reg(5'd26, 32'h00000404);   // addi
        check_reg(5'd27, 32'hDEADBEEF);   // lw, address 0
        check_reg(5'd28, 32'h12345678);   // lw, address 4
        check_reg(5'd29, 32'hCAFEF00D);   // lw, base register + offset
        check_reg(5'd30, 32'hDEADBEEF);   // lw, negative offset
        check_reg(5'd31, 32'h0000000D);   // lw reading back a stored word
        check_mem(8'd3,  32'h0000000D);   // sw
        check_mem(8'd5,  32'hFFFFFFFD);   // sw, base register + offset
        check_mem(8'd0,  32'h000000F8);   // sw, negative offset


        // second part of the program: byte and halfword loads, reusing x1-x14
        repeat (14) step;

        check_reg(5'd1,  32'h00000078);   // lb
        check_reg(5'd2,  32'h00000012);   // lb, top byte of the word
        check_reg(5'd3,  32'hFFFFFFF0);   // lb, negative byte
        check_reg(5'd4,  32'h000000F0);   // lbu, same byte, zero-extended
        check_reg(5'd5,  32'hFFFFFFCA);   // lb
        check_reg(5'd6,  32'h000000FE);   // lbu
        check_reg(5'd7,  32'h00005678);   // lh, lower half
        check_reg(5'd8,  32'h00001234);   // lh, upper half
        check_reg(5'd9,  32'hFFFFCAFE);   // lh, negative half
        check_reg(5'd10, 32'h0000CAFE);   // lhu, same half, zero-extended
        check_reg(5'd11, 32'h0000F00D);   // lhu
        check_reg(5'd12, 32'hFFFFF00D);   // lh
        check_reg(5'd13, 32'hCAFEF00D);   // lw still works
        check_reg(5'd14, 32'hFFFFFFF8);   // lb of a byte written by sw

        // third part: byte and halfword stores
        repeat (6) step;

        check_mem(8'd1,  32'hCF3456CF);   // sb to byte 0 and byte 3, middle bytes untouched
        check_mem(8'd2,  32'h1234F00D);   // sh to upper half, lower half untouched
        check_mem(8'd0,  32'h00001234);   // sh to lower half, upper half untouched
        check_mem(8'd3,  32'h0000FD0D);   // sb to byte 1, other bytes untouched
        check_reg(5'd15, 32'hCF3456CF);   // lw reads the combined word back

        // fourth part: branches, lui, auipc, jal and jalr. Run until the program reaches its final self-loop.
        cycles = 0;
        while (dut.mycore.pc != 32'h000001FC && cycles < 200) begin
            @(negedge clk);
            cycles = cycles + 1;
        end
        if (dut.mycore.pc != 32'h000001FC) begin
            $display("FAIL  branch program never reached the end (pc=%h)", dut.mycore.pc);
            errors = errors + 1;
        end

        check_reg(5'd10, 32'h00000000);   // no instruction after a taken branch ran
        check_reg(5'd11, 32'h0000003F);   // every not-taken branch fell through
        check_reg(5'd12, 32'h00000000);   // loop counter reached 0
        check_reg(5'd13, 32'h00000003);   // backward branch looped 3 times
        check_reg(5'd14, 32'hABCDE000);   // lui
        check_reg(5'd15, 32'h00001000);   // lui
        check_reg(5'd16, 32'h00000174);   // auipc 0 gives its own pc
        check_reg(5'd17, 32'h00001178);   // auipc
        check_reg(5'd18, 32'hFFFFF17C);   // auipc, negative upper immediate
        check_reg(5'd19, 32'h12345678);   // lui + addi
        check_reg(5'd20, 32'h00000194);   // jal link = pc + 4
        check_reg(5'd21, 32'h00000000);   // no skipped instruction ran
        check_reg(5'd22, 32'h00000002);   // func called twice
        check_reg(5'd1,  32'h000001A0);   // link from the second call
        check_reg(5'd23, 32'h00000001);   // backward jal target ran once
        check_reg(5'd24, 32'h000001C4);   // backward jal link
        check_reg(5'd26, 32'h000001CC);   // jalr link
        check_reg(5'd27, 32'h000001D4);   // jalr cleared bit 0 of the target
        check_reg(5'd29, 32'h000001E4);   // jalr with negative offset
        check_reg(5'd30, 32'h000001F8);   // jalr with rd == rs1 used the old rs1

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
