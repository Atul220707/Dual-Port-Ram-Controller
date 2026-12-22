
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Avidha Pan
// 
// Create Date: 20.09.2026 21:00:00
// Design Name: 
// Module Name: collision_arbiter
// Project Name: dual_port_ram_controller
// Target Devices: Zedboard 
// Tool Versions: 
// Description: To decide which action to be taken when collision is detected
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module collision_arbiter (
    input wire clk,
    input wire rst,
    input wire val_a,
    input wire val_b,
    input wire w_e_a,
    input wire w_e_b,
    input wire w_w_collision_flag,
    input wire r_w_collision_flag,
    output reg ready_b,
    output reg ready_a
);

    reg favour;

    always @(posedge clk) begin
        if (rst)// If reset, reset favour to A
            favour <= 1'b0;
        else if (w_w_collision_flag)
            favour <= ~favour; //Round robin algorithm
    end

    always @* begin
        ready_a = 1'b0;
        ready_b = 1'b0;

        if (!w_w_collision_flag && !r_w_collision_flag) begin //No collision
            if (val_a) ready_a = 1'b1; 
            if (val_b) ready_b = 1'b1;
        end
        else if (w_w_collision_flag) begin //Write-write collision;  favour assigned according to round robins
            if (favour) begin
                ready_a = 1'b0;
                ready_b = 1'b1;
            end
            else begin
                ready_a = 1'b1;
                ready_b = 1'b0;
            end
        end
        else if (r_w_collision_flag) begin //Write-read collision; favour assigned to write operation
            ready_a = w_e_a;
            ready_b = w_e_b;
        end
    end
endmodule
