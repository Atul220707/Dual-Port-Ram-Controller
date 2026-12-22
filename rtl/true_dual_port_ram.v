
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Bhavesh Kumar
// 
// Create Date: 24.09.2026 11:24:00
// Design Name: 
// Module Name: true_dual_port_ram 
// Project Name: dual_port_ram_control
// Target Devices: 
// Tool Versions: 
// Description: works after memory controller for outputs
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module true_dual_port_ram #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire we_a,
    input wire [ADDR_WIDTH-1:0] addr_a,
    input wire [DATA_WIDTH-1:0] din_a,
    output reg [DATA_WIDTH-1:0] dout_a,
    input wire we_b,
    input wire [ADDR_WIDTH-1:0] addr_b,
    input wire [DATA_WIDTH-1:0] din_b,
    output reg [DATA_WIDTH-1:0] dout_b
);

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    always @(posedge clk) begin
        if (we_a)//Write enable for Port A
            mem[addr_a] <= din_a;
        else//Read request for Port A
            dout_a <= mem[addr_a];

        if (we_b)//Write enable for Port B
            mem[addr_b] <= din_b;
        else//Read request for Port B
            dout_b <= mem[addr_b];
    end
endmodule
