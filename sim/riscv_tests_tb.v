module riscv_tests_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    soc dut(.clk(clk), .rst(rst));

    localparam ECALL      = 32'h00000073;
    localparam MAX_CYCLES = 100000;

    reg [8*256-1:0] hexfile;
    integer cycles;

    // memory is split into byte lanes, so words go through a buffer
    reg [31:0] image [0:4095];
    integer i;
    task load_image;
        for (i = 0; i < 4096; i = i + 1) begin
            dut.mymemory.lane0.mem[i] = image[i][7:0];
            dut.mymemory.lane1.mem[i] = image[i][15:8];
            dut.mymemory.lane2.mem[i] = image[i][23:16];
            dut.mymemory.lane3.mem[i] = image[i][31:24];
        end
    endtask

    initial begin
        if (!$value$plusargs("HEX=%s", hexfile)) begin
            $display("ERROR  no +HEX=<file> given");
            $finish;
        end
        $readmemh(hexfile, image);
        load_image;

        @(negedge clk);   // hold reset through the first rising edge
        rst = 0;

        cycles = 0;
        while (dut.mycore.instr !== ECALL && cycles < MAX_CYCLES) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        // gp (x3): 1 = pass, (test number << 1) | 1 = fail
        if (dut.mycore.instr !== ECALL)
            $display("TIMEOUT  pc=%h", dut.mycore.pc);
        else if (dut.mycore.my_regfile.regs[3] === 32'd1)
            $display("PASS  %0d cycles", cycles);
        else
            $display("FAIL  test %0d", dut.mycore.my_regfile.regs[3] >> 1);

        $finish;
    end

endmodule
