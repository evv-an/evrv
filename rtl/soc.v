module soc #(parameter HEX = "") (input clk, input rst, output reg [9:0]LEDR, input [3:0]buttons, output reg [23:0]hex_value);

wire [31:0] imem_addr;
wire [31:0] imem_rdata;
wire [31:0] dmem_addr;
wire [31:0] dmem_rdata;
wire [31:0] ram_rdata;
wire [31:0] dmem_wdata;
wire [3:0] dmem_be;
wire dmem_we;
wire dmem_valid;
reg dmem_ready;

core mycore(.clk(clk), .rst(rst),
            .imem_addr(imem_addr), .imem_rdata(imem_rdata),
            .dmem_addr(dmem_addr), .dmem_rdata(dmem_rdata),
            .dmem_wdata(dmem_wdata), .dmem_be(dmem_be),
            .dmem_we(dmem_we), .dmem_valid(dmem_valid),
            .dmem_ready(dmem_ready));

wire console_we = (dmem_we && dmem_addr == 32'h10000000) ? 1'b1 : 1'b0;
wire led_we = (dmem_we && dmem_addr == 32'h20000000) ? 1'b1 : 1'b0;
wire hex_we = (dmem_we && dmem_addr == 32'h20000004) ? 1'b1 : 1'b0;
wire ram_we = (dmem_we && (console_we == 1'b0) && (led_we == 1'b0) && (hex_we == 1'b0)) ? 1'b1 : 1'b0;
assign dmem_rdata = (dmem_addr == 32'h20000008) ? {28'd0, buttons} : ram_rdata;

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
        dmem_ready <= 1'b0;
    else if (dmem_valid && !dmem_ready)
        dmem_ready <= 1'b1;
    else
        dmem_ready <= 1'b0;


memory #(.HEX(HEX)) mymemory (.clk(clk), .imem_addr(imem_addr), 
                             .imem_rdata(imem_rdata), .dmem_addr(dmem_addr), 
                             .dmem_rdata(ram_rdata), .dmem_wdata(dmem_wdata),
                             .dmem_be(dmem_be), .dmem_we(ram_we));
                
endmodule