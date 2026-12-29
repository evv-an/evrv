module de1soc_top(input CLOCK_50, input [3:0] KEY, output [9:0] LEDR);

reg [1:0] rst_sync = 2'b11;

always @ (posedge CLOCK_50)
	rst_sync <= {rst_sync[0], ~KEY[0]};
	
soc #(.HEX("program")) mysoc(.clk(CLOCK_50), .rst(rst_sync[1]), .LEDR(LEDR));

endmodule