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

    // memory is split into byte lanes, so words go through a buffer
    reg [31:0] image [0:4095];
    integer i;
    task load_image;
        for (i = 0; i < 4096; i = i + 1) begin
            mysoc.mymemory.lane0.mem[i] = image[i][7:0];
            mysoc.mymemory.lane1.mem[i] = image[i][15:8];
            mysoc.mymemory.lane2.mem[i] = image[i][23:16];
            mysoc.mymemory.lane3.mem[i] = image[i][31:24];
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
        while (mysoc.mycore.instr !== ECALL && cycles < MAX_CYCLES) begin
            @(negedge clk);
            cycles = cycles + 1;
        end

        if (mysoc.mycore.instr !== ECALL)
            $display("TIMEOUT  pc=%h", mysoc.mycore.pc);
        else
            $display("main returned %0d (%0d cycles)", mysoc.mycore.my_regfile.regs[10], cycles);
        $display("%b", mysoc.LEDR);
        if ({mysoc.mymemory.lane3.mem[0], mysoc.mymemory.lane2.mem[0], mysoc.mymemory.lane1.mem[0], mysoc.mymemory.lane0.mem[0]} !== image[0])
            $display("FAIL  RAM word 0 was overwritten");
        $finish;
    end

endmodule
