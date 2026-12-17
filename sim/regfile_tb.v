module regfile_tb;

    reg         we;
    reg  [4:0]  rs1_addr, rs2_addr, rd_addr;
    reg  [31:0] rd_data;
    wire [31:0] rs1_data, rs2_data;

    reg clk = 0;
    always #5 clk = ~clk;

    regfile dut(clk, we, rs1_addr, rs2_addr, rd_addr, rd_data, rs1_data, rs2_data);

    integer errors = 0;
    integer i;

    // Drive inputs on the falling edge so they are stable at the rising edge
    task write_reg(input [4:0] addr, input [31:0] data);
    begin
        @(negedge clk);
        we      = 1'b1;
        rd_addr = addr;
        rd_data = data;
        @(negedge clk);
        we      = 1'b0;
    end
    endtask

    task write_disabled(input [4:0] addr, input [31:0] data);
    begin
        @(negedge clk);
        we      = 1'b0;
        rd_addr = addr;
        rd_data = data;
        @(negedge clk);
    end
    endtask

    task check_read(input [4:0] addr1, input [4:0] addr2, input [31:0] exp1, input [31:0] exp2);
    begin
        rs1_addr = addr1;
        rs2_addr = addr2;
        #1;
        if (rs1_data == exp1 && rs2_data == exp2)
            $display("PASS  x%0d=%h  x%0d=%h", addr1, rs1_data, addr2, rs2_data);
        else begin
            $display("FAIL  x%0d=%h (expected %h)  x%0d=%h (expected %h)",
                     addr1, rs1_data, exp1, addr2, rs2_data, exp2);
            errors = errors + 1;
        end
    end
    endtask

    initial begin
        we = 0; rs1_addr = 0; rs2_addr = 0; rd_addr = 0; rd_data = 0;

        // Write and read back on both ports
        write_reg(5'd5, 32'h12345678);
        check_read(5'd5, 5'd5, 32'h12345678, 32'h12345678);

        // x0 always reads 0
        write_reg(5'd0, 32'hFFFFFFFF);
        check_read(5'd0, 5'd0, 32'd0, 32'd0);

        // we = 0 blocks the write
        write_disabled(5'd5, 32'hDEADBEEF);
        check_read(5'd5, 5'd5, 32'h12345678, 32'h12345678);

        // Two different registers read at once
        write_reg(5'd6, 32'hAAAA5555);
        check_read(5'd5, 5'd6, 32'h12345678, 32'hAAAA5555);

        // Every register x1-x31 holds its own value (catches address decode errors)
        for (i = 1; i < 32; i = i + 1)
            write_reg(i, i * 32'h01010101);
        for (i = 1; i < 32; i = i + 1)
            check_read(i, 32 - i, i * 32'h01010101, (32 - i) * 32'h01010101);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("%0d TEST(S) FAILED", errors);

        $finish;
    end

endmodule
