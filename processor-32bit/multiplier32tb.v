`timescale 1ns/1ps 
module multiplier32tb;
  reg [31:0] a, b; 
  wire [31:0] y;
  //connects a to input a etc 
  multiplier32 uut (.a(a), .b(b), .y(y)); 
  
  initial begin
    $monitor("t=%0d ns  a=%h  b=%h  y=%h", $time, a, b, y);
    a = 32'd3; b = 32'd4; // test 3*4
    #10; //hold for 10 ns
    a = 32'hFFFFFFFF; b = 32'd0; // Test by zero
    #10; 
    a = 32'h0000FFFF; b = 32'h0000FFFF; // test boundary 
    #10;
    a = 32'h00010000; b = 32'h00010000; // test overflow
    #10;
    $stop;
  end 
  
endmodule
