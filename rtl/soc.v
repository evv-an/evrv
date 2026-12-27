module soc(input clk, input rst);

wire [31:0] imem_addr;
wire [31:0] imem_rdata;
wire [31:0] dmem_addr;
wire [31:0] dmem_rdata;
wire [31:0] dmem_wdata;
wire [3:0] dmem_be;
wire dmem_we;

core mycore(.clk(clk), .rst(rst),
            .imem_addr(imem_addr), .imem_rdata(imem_rdata),
            .dmem_addr(dmem_addr), .dmem_rdata(dmem_rdata),
            .dmem_wdata(dmem_wdata), .dmem_be(dmem_be),
            .dmem_we(dmem_we));

wire console_we = (dmem_we && dmem_addr == 32'h10000000) ? 1'b1 : 1'b0;
wire ram_we = (dmem_we && console_we == 1'b0) ? 1'b1 : 1'b0;

memory mymemory(.clk(clk), .imem_addr(imem_addr), 
                .imem_rdata(imem_rdata), .dmem_addr(dmem_addr), 
                .dmem_rdata(dmem_rdata), .dmem_wdata(dmem_wdata),
                .dmem_be(dmem_be), .dmem_we(ram_we));
                
endmodule