
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Avidha Pan
// 
// Create Date: 19.09.2026 23:14:00
// Design Name: 
// Module Name: collision_detector
// Project Name: dual_port_ram_controller 
// Target Devices: Zedboard
// Tool Versions: 
// Description: This module is to detect the collision condition and give the output as required 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module collision_detector #(
    parameter ADDR_WIDTH = 4
)(
    input wire w_e_a,
    input wire w_e_b,
    input wire [ADDR_WIDTH-1:0] a_addr,
    input wire [ADDR_WIDTH-1:0] b_addr,
    input wire val_a,
    input wire val_b,
    output reg w_w_collision_flag,
    output reg r_w_collision_flag
);

    always @(*) begin
        r_w_collision_flag = 1'b0;
        w_w_collision_flag = 1'b0;

        if (val_a && val_b) begin // If both inputs are detected valid
            if (w_e_a && w_e_b && (a_addr == b_addr)) // Both ports trying to write on the same address
                w_w_collision_flag = 1'b1;

            if ((w_e_a != w_e_b) && (a_addr == b_addr)) // The ports are trying to write and read at the same address 
                r_w_collision_flag = 1'b1;
        end
    end
endmodule
