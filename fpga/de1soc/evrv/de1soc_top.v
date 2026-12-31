module de1soc_top(input CLOCK_50, 
						input [3:0] KEY, 
						output [9:0] LEDR,
						output [6:0] HEX0,
						output [6:0] HEX1,
						output [6:0] HEX2,
						output [6:0] HEX3,
						output [6:0] HEX4,
						output [6:0] HEX5
);

reg [1:0] rst_sync = 2'b11;
reg [3:0] buttons;
reg [3:0] buttons_first;
wire [23:0] hex_value;

always @ (posedge CLOCK_50)
	rst_sync <= {rst_sync[0], ~KEY[0]};

always @ (posedge CLOCK_50) begin
	buttons_first <= ~KEY;
	buttons <= buttons_first;
end
	
soc #(.HEX("program")) mysoc(.clk(CLOCK_50), .rst(rst_sync[1]), .LEDR(LEDR), .buttons(buttons), .hex_value(hex_value));

seven_segment my_seven_segment_ones(hex_value[3:0], HEX0);
seven_segment my_seven_segment_tens(hex_value[7:4], HEX1);
seven_segment my_seven_segment_hunds(hex_value[11:8], HEX2);
seven_segment my_seven_segment_thous(hex_value[15:12], HEX3);
seven_segment my_seven_segment_tenthous(hex_value[19:16], HEX4);
seven_segment my_seven_segment_hundthous(hex_value[23:20], HEX5);

endmodule