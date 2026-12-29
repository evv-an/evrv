module memory #(parameter HEX = "") (input clk, 
                                    input [31:0] imem_addr, 
                                    input [31:0] dmem_addr, 
                                    input [31:0] dmem_wdata, 
                                    input [3:0] dmem_be, 
                                    input dmem_we, 
                                    output [31:0] imem_rdata, 
                                    output [31:0] dmem_rdata
);

byte_ram #(.HEX((HEX == "") ? "" : {HEX, "_0.hex"})) lane0 (
    .clk(clk),
    .iaddr(imem_addr[13:2]),
    .daddr(dmem_addr[13:2]),
    .we(dmem_we && dmem_be[0]),
    .wdata(dmem_wdata[7:0]),
    .irdata(imem_rdata[7:0]),
    .drdata(dmem_rdata[7:0])
);

byte_ram #(.HEX((HEX == "") ? "" : {HEX, "_1.hex"})) lane1 (
    .clk(clk),
    .iaddr(imem_addr[13:2]),
    .daddr(dmem_addr[13:2]),
    .we(dmem_we && dmem_be[1]),
    .wdata(dmem_wdata[15:8]),
    .irdata(imem_rdata[15:8]),
    .drdata(dmem_rdata[15:8])
);

byte_ram #(.HEX((HEX == "") ? "" : {HEX, "_2.hex"})) lane2 (
    .clk(clk),
    .iaddr(imem_addr[13:2]),
    .daddr(dmem_addr[13:2]),
    .we(dmem_we && dmem_be[2]),
    .wdata(dmem_wdata[23:16]),
    .irdata(imem_rdata[23:16]),
    .drdata(dmem_rdata[23:16])
);

byte_ram #(.HEX((HEX == "") ? "" : {HEX, "_3.hex"})) lane3 (
    .clk(clk),
    .iaddr(imem_addr[13:2]),
    .daddr(dmem_addr[13:2]),
    .we(dmem_we && dmem_be[3]),
    .wdata(dmem_wdata[31:24]),
    .irdata(imem_rdata[31:24]),
    .drdata(dmem_rdata[31:24])
);
endmodule