module memory(input clk, 
              input [31:0] imem_addr, 
              input [31:0] dmem_addr, 
              input [31:0] dmem_wdata, 
              input [3:0] dmem_be, 
              input dmem_we, 
              output reg [31:0] imem_rdata, 
              output reg [31:0] dmem_rdata
);

reg [31:0] mem [0:4095];

always @ (posedge clk) begin
    imem_rdata <= mem[imem_addr[13:2]];
    dmem_rdata <= mem[dmem_addr[13:2]]; end
    

always @ (posedge clk)
    if (dmem_we) begin
        if (dmem_be[0])
            mem[dmem_addr[13:2]][7:0] <= dmem_wdata[7:0];
        if (dmem_be[1])
            mem[dmem_addr[13:2]][15:8] <= dmem_wdata[15:8];
        if (dmem_be[2])
            mem[dmem_addr[13:2]][23:16] <= dmem_wdata[23:16];
        if (dmem_be[3])
            mem[dmem_addr[13:2]][31:24] <= dmem_wdata[31:24];
    end

endmodule