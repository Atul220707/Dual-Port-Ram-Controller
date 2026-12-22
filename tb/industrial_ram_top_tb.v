////////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: Aryan Kumar
// 
// Create Date: 20.09.2026 12:24:00
// Design Name: 
// Module Name: Test Bench
// Project Name: dual_port ram_controller
// Target Devices: Zedboard
// Tool Versions: 
// Description: This is the test benh to check for all the collisions condition and normal condition
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

`timescale 1ns / 1ps

module dual_port_ram_controller_top_tb;

 parameter DATA_WIDTH = 32;
 parameter DEPTH      = 16;
 parameter ADDR_WIDTH = 4;

 reg clk;
 reg rst;
 
 //PORT A
 reg                  valid_a;
 reg                  we_a;
 reg  [ADDR_WIDTH-1:0] addr_a;
 reg  [DATA_WIDTH-1:0] din_a;

 wire [DATA_WIDTH-1:0] dout_a;
 wire                  ready_a;

//For port B
 reg                  valid_b;
  reg                  we_b;
 reg  [ADDR_WIDTH-1:0] addr_b;
 reg  [DATA_WIDTH-1:0] din_b;

 wire [DATA_WIDTH-1:0] dout_b;
 wire                  ready_b;

 wire collision_flag;

 integer pass_count;
 integer fail_count;

   //collision detector
    industrial_dual_port_ram_top #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) DUT (
        .clk(clk),
    .rst(rst),

   .valid_a(valid_a),
  .we_a(we_a),
  .addr_a(addr_a),
  .din_a(din_a),
  .dout_a(dout_a),
   .ready_a(ready_a),

   .valid_b(valid_b),
   .we_b(we_b),
 .addr_b(addr_b),
 .din_b(din_b),
    .dout_b(dout_b),
      .ready_b(ready_b),

        .collision_flag(collision_flag)
    );


   

    initial begin
        clk = 1'b0;

        forever #5 clk = ~clk;
    end


   //check task
    task check;

    input condition;
  input [255:0] message;

        begin

            if (condition) begin

            $display("[PASS] %s", message);
         pass_count = pass_count + 1;

            end

            else begin

              $display("[FAIL] %s", message);
               fail_count = fail_count + 1;

            $fatal(1, "TEST FAILED: %s", message);

            end

        end

    endtask
//reset task
    task reset_dut;

        begin

            rst = 1'b1;

         valid_a = 1'b0;
         we_a    = 1'b0;
         addr_a  = 4'd0;
         din_a   = 32'd0;

            valid_b = 1'b0;
            we_b    = 1'b0;
            addr_b  = 4'd0;
            din_b   = 32'd0;

       #20;

       rst = 1'b0;

      #10;

        end

    endtask


   //initializing the value

    initial begin

   pass_count = 0;
   fail_count = 0;

   rst = 1'b1;

   valid_a = 1'b0;
    we_a    = 1'b0;
  addr_a  = 0;
  din_a   = 0;

  valid_b = 1'b0;
  we_b    = 1'b0;
  addr_b  = 0;
  din_b   = 0;

  #20;

   rst = 1'b0;

  #10;

       // First test 
       // Port a write normally

        $display("");
        $display(" PORT A NORMAL WRITE Test");
 @(negedge clk);
     valid_a = 1'b1;
     we_a    = 1'b1;
     addr_a  = 4'd3;
     din_a   = 32'hAAAA_1111;

 @(posedge clk);

        #1;

     check(
         ready_a == 1'b1,
          "Port A write request granted"
        );

        check(
            ready_b == 1'b0,
            "Port B not granted"
        );

 @(negedge clk);

        valid_a = 1'b0;
        we_a    = 1'b0;

        // Allow controller/RAM to complete write
        repeat(3)
            @(posedge clk);


        

        $display("");
        $display(" PORT B NORMAL WRITE TEST");
   @(negedge clk);
    valid_b = 1'b1;
     we_b    = 1'b1;
     addr_b  = 4'd5;
     din_b   = 32'hBBBB_2222;

 @(posedge clk);

     #1;
  check(
      ready_b == 1'b1,
       "Port B write request granted"
        );
   check(
         ready_a == 1'b0,
         "Port A not granted"
     );

   @(negedge clk);

    valid_b = 1'b0;
    we_b    = 1'b0;

        repeat(3)
            @(posedge clk);


        $display("");
       
        $display(" SIMULTANEOUS NON-COLLIDING WRITE TEST");
       

        @(negedge clk);

       valid_a = 1'b1;
 we_a    = 1'b1;
  addr_a  = 4'd6;
din_a   = 32'hAAAA_6666;

valid_b = 1'b1;
  we_b    = 1'b1;
   addr_b  = 4'd7;
        din_b   = 32'hBBBB_7777;

        @(posedge clk);

        #1;

        check(
            collision_flag == 1'b0,
            "Different addresses produce no collision"
        );

        check(
            ready_a == 1'b1,
            "Port A granted"
        );

        check(
            ready_b == 1'b1,
            "Port B granted"
        );

        @(negedge clk);

        valid_a = 1'b0;
        valid_b = 1'b0;

        we_a = 1'b0;
        we_b = 1'b0;

        repeat(3)
            @(posedge clk);
 
        $display("");
        
        $display(" WRITE-WRITE COLLISION TEST");

        @(negedge clk);

        valid_a = 1'b1;
        we_a    = 1'b1;
        addr_a  = 4'd8;
        din_a   = 32'hAAAA_8888;

        valid_b = 1'b1;
        we_b    = 1'b1;
        addr_b  = 4'd8;
        din_b   = 32'hBBBB_8888;

        @(posedge clk);

        #1;

        check(
            collision_flag == 1'b1,
            "Write-write collision detected"
        );

        // Initial favour = A
        check(
            ready_a == 1'b1,
            "A wins first write-write collision"
        );

        check(
            ready_b == 1'b0,
            "B blocked during first write-write collision"
        );

        @(negedge clk);

        valid_a = 1'b0;
        valid_b = 1'b0;

        we_a = 1'b0;
        we_b = 1'b0;

        repeat(2)
            @(posedge clk);


        
        
        
   $display("");
       
    $display(" ROUND-ROBIN WW ARBITRATION TEST");
        

@(negedge clk);

 valid_a = 1'b1;
 we_a    = 1'b1;
    addr_a  = 4'd9;
   din_a   = 32'hAAAA_9999;

   valid_b = 1'b1;
  we_b    = 1'b1;
    addr_b  = 4'd9;
     din_b   = 32'hBBBB_9999;

        @(posedge clk);

        #1;

        check(
            collision_flag == 1'b1,
            "Second WW collision detected"
        );

        // favour should now be B
        check(
            ready_a == 1'b0,
            "A blocked on second WW collision"
        );

        check(
            ready_b == 1'b1,
            "B wins second WW collision"
        );

        @(negedge clk);

        valid_a = 1'b0;
        valid_b = 1'b0;

        we_a = 1'b0;
        we_b = 1'b0;

        repeat(2)
            @(posedge clk);

        $display("");
        
        $display("READ-WRITE COLLISION TEST");
       
        @(negedge clk);

        valid_a = 1'b1;
        we_a    = 1'b0;
        addr_a  = 4'd10;

        valid_b = 1'b1;
        we_b    = 1'b1;
        addr_b  = 4'd10;
        din_b   = 32'hBBBB_AAAA;

        @(posedge clk);
        #1;
        check(
            collision_flag == 1'b1,
            "Read-write collision detected"
        );
        check(
            ready_a == 1'b0,
            "Read port A blocked"
        );
        check(
            ready_b == 1'b1,
            "Write port B granted"
        );
        @(negedge clk);
        valid_a = 1'b0;
        valid_b = 1'b0;
        we_a = 1'b0;
        we_b = 1'b0;
        repeat(3)
            @(posedge clk);
    
        $display("");
        
        $display(" WRITE-READ COLLISION TEST");
        
        @(negedge clk);

        valid_a = 1'b1;
        we_a    = 1'b1;
        addr_a  = 4'd11;
        din_a   = 32'hAAAA_BBBB;

        valid_b = 1'b1;
        we_b    = 1'b0;
       addr_b  = 4'd11;
        @(posedge clk);
        #1;
        check(
            collision_flag == 1'b1,
            "Write-read collision detected"
        );
        check(
            ready_a == 1'b1,
            "Write port A granted"
        );
     check(
      ready_b == 1'b0,
    "Read port B blocked"
    );

 @(negedge clk);

  valid_a = 1'b0;
  valid_b = 1'b0;

  we_a = 1'b0;
   we_b = 1'b0;

   repeat(3)
            @(posedge clk);
           
        $display("");
       
        $display(" READ-READ SAME ADDRESS Test");     

        @(negedge clk);

        valid_a = 1'b1;
        we_a    = 1'b0;
        addr_a  = 4'd3;

        valid_b = 1'b1;
        we_b    = 1'b0;
        addr_b  = 4'd3;

        @(posedge clk);

        #1;
        check(
            collision_flag == 1'b0,
            "Read-read is not a collision"
        );
        check(
            ready_a == 1'b1,
            "Read A granted"
        );
        check(
            ready_b == 1'b1,
            "Read B granted"
        );

        @(negedge clk);
    valid_a = 1'b0;
   valid_b = 1'b0;
       repeat(3)
            @(posedge clk);


        
        // PORT A READ DATA
        

    $display("");
        
   $display("PORT A READ DATA TEST");
       
  @(negedge clk);

  valid_a = 1'b1;
  we_a    = 1'b0;
     addr_a  = 4'd3;
        @(posedge clk);
        #1;
        check(
            ready_a == 1'b1,
            "Port A read granted"
        );
     @(negedge clk);
   valid_a = 1'b0;
        // Wait for synchronous operation
     repeat(4)
        @(posedge clk);

     #1;

     check(
        dout_a == 32'hAAAA_1111,
       "Port A returns correct stored data"
        );

       // FINAL RESULT
        

     $display("");
        
      $display("                 FINAL RESULT");
      $display("TOTAL PASSED = %0d", pass_count);
      $display("TOTAL FAILED = %0d", fail_count);

    if (fail_count == 0) begin
        $display("");           
        $display("    HIP HIP HURRAY!!   ALL TESTS PASSED SUCCESSFULLY      ");    
       $display("");
    end
      else begin
       $display("");        
       $display("    OOPS!         TESTS FAILED                  ");        
       $display("");
       $fatal(1, "Functional verification failed.");
     end
    #20;
     $finish;
    end
endmodule