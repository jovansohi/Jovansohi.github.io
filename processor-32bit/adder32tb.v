`timescale 1ns/1ps 
module adder32tb;
  reg [31:0] a, b; 
  wire [31:0] sum;
  wire cout; 
  
  //connects a to input a etc 
  adder32 uut (.a(a), .b(b), .sum(sum), .cout(cout)); 
  
  initial begin
    $monitor("Time = %0t ns | A = %0d, B = %0d | Sum = %0d, Cout = %b", $time, a, b, sum, cout);
    a = 32'd0; b = 32'd0; // test 0 + 0
    #10; //hold for 10 ns
    a = 32'd5; b = 32'd7; // test cout = 0
    #10; 
    a = 32'h FFFFFFFF ; b = 32'd1; // Max unsigned number +1 sum= 0 cout =1
    #10;
    $stop;
  end 
  
endmodule