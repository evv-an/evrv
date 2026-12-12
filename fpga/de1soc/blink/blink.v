//Blink LEDR[0] at about 0.75Hz from the De1-SoC's 50MHz clock.

module blink(
    input CLOCK_50,
    output [9:0] LEDR
);		  
	 wire clk;
	 assign clk = CLOCK_50;
    reg [25:0] count;

    always @ (posedge clk)
        count <= count + 1'b1;

    assign LEDR[0] = count[25]; // bit 25 flips every 2^25 cycles = 0.67s
    assign LEDR[9:1] = 9'b0;
endmodule
