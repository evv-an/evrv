module byte_ram #(parameter HEX = "") (input clk,
													input [11:0]iaddr,
													input [11:0]daddr,
													input we,
													input [7:0]wdata,
													output reg [7:0] irdata,
													output reg [7:0] drdata
);

reg [7:0] mem [0:4095];
initial
	if (HEX != "")
		$readmemh(HEX, mem);
		
always @ (posedge clk) begin
	irdata <= mem[iaddr];
	drdata <= mem[daddr];
	if (we)
		mem[daddr] <= wdata;
end
	


endmodule