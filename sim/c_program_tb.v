module c_program_tb;

    reg clk = 0;
    reg rst = 1;
    always #5 clk = ~clk;

    soc mysoc(.clk(clk), .rst(rst));
    always @ (posedge clk)
        if (mysoc.console_we)
            $write("%c", mysoc.dmem_wdata[7:0]);

    localparam ECALL      = 32'h00000073;
    localparam MAX_CYCLES = 100000;

    reg [8*256-1:0] hexfile;
    integer cycles;

    initial begin
        if (!$value$plusargs("HEX=%s", hexfile)) begin
            $display("ERROR  no +HEX=<file> given");
            $finish;
        end
        $readmemh(hexfile, mysoc.mymemory.mem);

        @(negedge clk);   // hold reset through the first rising edge
        rst = 0;

        cycles = 0;
        while (mysoc.mycore.instr !== ECALL && cycles < MAX_CYCLES) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (mysoc.mycore.instr !== ECALL)
            $display("TIMEOUT  pc=%h", mysoc.mycore.pc);
        else
            $display("main returned %0d (%0d cycles)", mysoc.mycore.my_regfile.regs[10], cycles);
        $display("%b", mysoc.LEDR);
        $finish;
    end

endmodule
