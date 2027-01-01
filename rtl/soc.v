module soc #(parameter HEX = "", parameter DELAY = 1) (input clk, input rst, output reg [9:0]LEDR, input [3:0]buttons, output reg [23:0]hex_value);

wire [31:0] imem_addr;
wire [31:0] imem_rdata;
wire [31:0] dmem_addr;
wire [31:0] dmem_rdata;
wire [31:0] ram_rdata;
wire [31:0] dmem_wdata;
wire [3:0] dmem_be;
wire dmem_we;
wire dmem_valid;
wire imem_valid;
reg mem_ready;
wire dmem_ready = ((mem_ready && dmem_valid) == 1'b1) ? 1'b1 : 1'b0;
wire imem_ready = ((mem_ready && imem_valid) == 1'b1) ? 1'b1 : 1'b0;
wire mem_valid = (imem_valid || dmem_valid) ? 1'b1 : 1'b0;
wire [31:0] ram_instr;
reg [3:0] wait_count;

core mycore(.clk(clk), .rst(rst),
            .imem_addr(imem_addr), .imem_rdata(imem_rdata),
            .dmem_addr(dmem_addr), .dmem_rdata(dmem_rdata),
            .dmem_wdata(dmem_wdata), .dmem_be(dmem_be),
            .dmem_we(dmem_we), .dmem_valid(dmem_valid),
            .dmem_ready(dmem_ready), .imem_valid(imem_valid), 
            .imem_ready(imem_ready));

wire store_done = dmem_we && dmem_ready;
wire console_we = (store_done && dmem_addr == 32'h10000000) ? 1'b1 : 1'b0;
wire led_we = (store_done && dmem_addr == 32'h20000000) ? 1'b1 : 1'b0;
wire hex_we = (store_done && dmem_addr == 32'h20000004) ? 1'b1 : 1'b0;
wire ram_we = (store_done && (console_we == 1'b0) && (led_we == 1'b0) && (hex_we == 1'b0)) ? 1'b1 : 1'b0;
assign dmem_rdata = (dmem_ready == 1'b0) ? 32'hBADBAD00 : (dmem_addr == 32'h20000008) ? {28'd0, buttons} : ram_rdata;
assign imem_rdata = (imem_ready == 1'b1) ? ram_instr : 32'hBADBAD00;

always @ (posedge clk)
    if (rst)
        LEDR <= 1'b0;
    else if (led_we == 1'b1)
        LEDR <= dmem_wdata[9:0];
		  
always @ (posedge clk)
	 if (rst)
		  hex_value <= 1'b0;
	 else if (hex_we == 1'b1)
		  hex_value <= dmem_wdata[23:0];

always @ (posedge clk)
    if (rst)
        mem_ready <= 1'b0;
    else if (mem_valid && !mem_ready && (wait_count == DELAY - 1'b1))
        mem_ready <= 1'b1;
    else
        mem_ready <= 1'b0;

always @ (posedge clk)
    if (rst)
        wait_count <= 1'b0;
    else if (mem_valid && !mem_ready)
        wait_count <= wait_count + 1'b1;
    else
        wait_count <= 1'b0;

memory #(.HEX(HEX)) mymemory (.clk(clk), .imem_addr(imem_addr), 
                             .imem_rdata(ram_instr), .dmem_addr(dmem_addr), 
                             .dmem_rdata(ram_rdata), .dmem_wdata(dmem_wdata),
                             .dmem_be(dmem_be), .dmem_we(ram_we));
                
endmodule