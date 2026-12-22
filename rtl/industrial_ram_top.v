
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Atul Raj
// 
// Create Date: 25.09.2026 14:54:00
// Design Name: 
// Module Name: dual_port_ram_controller_top
// Project Name: dual_port_ram_controller
// Target Devices: Zedboard
// Tool Versions: 
// Description: Integrating all  modules together
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module dual_port_ram_controller_top #(
    parameter DATA_WIDTH = 32,
    parameter DEPTH      = 16,
    parameter ADDR_WIDTH = 4
)(
    input wire clk,
    input wire rst,
    input wire valid_a,
    input wire we_a,
    input wire [ADDR_WIDTH-1:0] addr_a,
    input wire [DATA_WIDTH-1:0] din_a,
    output wire [DATA_WIDTH-1:0] dout_a,
    output wire ready_a,
    input wire valid_b,
    input wire we_b,
    input wire [ADDR_WIDTH-1:0] addr_b,
    input wire [DATA_WIDTH-1:0] din_b,
    output wire [DATA_WIDTH-1:0] dout_b,
    output wire ready_b,
    output wire collision_flag
);

    wire req_valid_a, req_valid_b;
    wire req_we_a, req_we_b;
    wire [ADDR_WIDTH-1:0] req_addr_a, req_addr_b;
    wire [DATA_WIDTH-1:0] req_din_a, req_din_b;

    wire w_w_collision_flag, r_w_collision_flag;

    wire ram_we_a, ram_we_b;
    wire [ADDR_WIDTH-1:0] ram_addr_a, ram_addr_b;
    wire [DATA_WIDTH-1:0] ram_din_a, ram_din_b;
    wire [DATA_WIDTH-1:0] ram_dout_a, ram_dout_b;

    wire busy_a, busy_b;
    wire done_a, done_b;

    port_interface #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) interface_a (
        .clk(clk), .rst(rst),
        .valid(valid_a), .we(we_a), .addr(addr_a), .din(din_a),
        .ready(ready_a),
        .req_valid(req_valid_a), .req_we(req_we_a),
        .req_addr(req_addr_a), .req_din(req_din_a)
    );

    port_interface #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) interface_b (
        .clk(clk), .rst(rst),
        .valid(valid_b), .we(we_b), .addr(addr_b), .din(din_b),
        .ready(ready_b),
        .req_valid(req_valid_b), .req_we(req_we_b),
        .req_addr(req_addr_b), .req_din(req_din_b)
    );

    collision_detector #(.ADDR_WIDTH(ADDR_WIDTH)) collision_detector_inst (
        .w_e_a(req_we_a), .w_e_b(req_we_b),
        .a_addr(req_addr_a), .b_addr(req_addr_b),
        .val_a(req_valid_a), .val_b(req_valid_b),
        .w_w_collision_flag(w_w_collision_flag),
        .r_w_collision_flag(r_w_collision_flag)
    );

    collision_arbiter arbiter_inst (
        .clk(clk), .rst(rst),
        .val_a(req_valid_a), .val_b(req_valid_b),
        .w_e_a(req_we_a), .w_e_b(req_we_b),
        .w_w_collision_flag(w_w_collision_flag),
        .r_w_collision_flag(r_w_collision_flag),
        .ready_a(ready_a), .ready_b(ready_b)
    );

    memory_controller #(
        .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) controller_a (
        .clk(clk), .rst(rst),
        .req_valid(req_valid_a), .req_we(req_we_a),
        .req_addr(req_addr_a), .req_din(req_din_a),
        .ready(ready_a),
        .ram_we(ram_we_a), .ram_addr(ram_addr_a), .ram_din(ram_din_a),
        .ram_dout(ram_dout_a), .dout(dout_a),
        .busy(busy_a), .done(done_a)
    );

    memory_controller #(
        .DATA_WIDTH(DATA_WIDTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) controller_b (
        .clk(clk), .rst(rst),
        .req_valid(req_valid_b), .req_we(req_we_b),
        .req_addr(req_addr_b), .req_din(req_din_b),
        .ready(ready_b),
        .ram_we(ram_we_b), .ram_addr(ram_addr_b), .ram_din(ram_din_b),
        .ram_dout(ram_dout_b), .dout(dout_b),
        .busy(busy_b), .done(done_b)
    );

    true_dual_port_ram #(
        .DATA_WIDTH(DATA_WIDTH), .DEPTH(DEPTH), .ADDR_WIDTH(ADDR_WIDTH)
    ) ram_inst (
        .clk(clk),
        .we_a(ram_we_a), .addr_a(ram_addr_a), .din_a(ram_din_a), .dout_a(ram_dout_a),
        .we_b(ram_we_b), .addr_b(ram_addr_b), .din_b(ram_din_b), .dout_b(ram_dout_b)
    );

    assign collision_flag = w_w_collision_flag | r_w_collision_flag;

endmodule
