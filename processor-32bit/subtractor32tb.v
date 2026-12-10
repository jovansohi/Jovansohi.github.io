`timescale 1ns/1ps 
module subtractor32tb;
  reg [31:0] a, b; 
  wire [31:0] diff;
  wire cout; 
  
  //connects a to input a etc 
  subtractor32 uut (.a(a), .b(b), .diff(diff), .cout(cout)); 
  
  initial begin
    $monitor("Time = %0t ns | A = %0d, B = %0d | diff = %0d, Cout = %b", $time, a, b, diff, cout);
    a = 32'd6; b = 32'd4; // result 2, cout = 1
    #10; //hold for 10 ns
    a = 32'd5; b = 32'd6; // result 0, cout = 1
    #10; 
    a = 32'd4 ; b = 32'd6; // cout = 0, result 1111...1110 
    #10;
    $stop;
  end 
  
endmodule
