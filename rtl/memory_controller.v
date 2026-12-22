
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Ayan Bain
// 
// Create Date: 21.09.2026 13:24:00
// Design Name: 
// Module Name: memory_controller
// Project Name: dual_port_ram_controller
// Target Devices: Zedboard
// Tool Versions: 
// Description: This is to do final operations into or from ram after arbiter directs it to do 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module memory_controller #(
    parameter DATA_WIDTH = 32,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    input wire req_valid,
    input wire req_we,
    input wire [ADDR_WIDTH-1:0] req_addr,
    input wire [DATA_WIDTH-1:0] req_din,
    input wire ready,
    output reg ram_we,
    output reg [ADDR_WIDTH-1:0] ram_addr,
    output reg [DATA_WIDTH-1:0] ram_din,
    input wire [DATA_WIDTH-1:0] ram_dout,
    output reg [DATA_WIDTH-1:0] dout,
    output reg busy,
    output reg done
);

    always @(posedge clk) begin
        if (rst) begin
            ram_we   <= 1'b0;
            ram_addr <= {ADDR_WIDTH{1'b0}};
            ram_din  <= {DATA_WIDTH{1'b0}};
            dout     <= {DATA_WIDTH{1'b0}};
            busy     <= 1'b0;
            done     <= 1'b0;
        end
        else begin
            done   <= 1'b0;
            ram_we <= 1'b0;

            if (req_valid && ready && !busy) begin
                busy     <= 1'b1;
                ram_addr <= req_addr;
                ram_din  <= req_din;
                ram_we   <= req_we;
            end
            else if (busy) begin
                busy <= 1'b0;
                done <= 1'b1;
                if (!ram_we)// Transfer read data from internal and expose to top level module
                    dout <= ram_dout;
            end
        end
    end
endmodule
