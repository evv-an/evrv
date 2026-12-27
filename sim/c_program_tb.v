module c_program_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    soc dut(.clk(clk), .rst(rst));

    localparam ECALL      = 32'h00000073;
    localparam MAX_CYCLES = 100000;

    reg [8*256-1:0] hexfile;
    integer cycles;

    initial begin
        if (!$value$plusargs("HEX=%s", hexfile)) begin
            $display("ERROR  no +HEX=<file> given");
            $finish;
        end
        $readmemh(hexfile, dut.mymemory.mem);

        @(negedge clk);   // hold reset through the first rising edge
        rst = 0;

        cycles = 0;
        while (dut.mycore.instr !== ECALL && cycles < MAX_CYCLES) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (dut.mycore.instr !== ECALL)
            $display("TIMEOUT  pc=%h", dut.mycore.pc);
        else
            $display("main returned %0d (%0d cycles)", dut.mycore.my_regfile.regs[10], cycles);

        $finish;
    end

endmodule
