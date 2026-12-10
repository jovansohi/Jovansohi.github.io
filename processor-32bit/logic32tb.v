`timescale 1ns/1ps 
module logic32tb;
  reg [31:0] a, b; 
  wire [31:0] yor, yand, yxor;
  wire cout; 
  
  //connects a to input a etc 
  or32 uut_or (.a(a), .b(b), .y(yor)); 
  xor32 uut_xor (.a(a), .b(b), .y(yxor)); 
  and32 uut_and (.a(a), .b(b), .y(yand)); 
  
  initial begin
     $monitor("t=%0d ns  a=%h b=%h  OR=%h AND=%h XOR=%h",
                 $time, a, b, yor, yand, yxor);
     a = 32'hFFFFFFFF; b = 32'hFFFFFFFF; // ALL 1's
     #10;
     a = 32'hAAAAAAAA; b = 32'h55555555; // Alternating 1010 with 0101
     #10;
     a = 32'h00000000; b = 32'h00000000; // test all zeroes
     #10;
     $stop;
   end 
 endmodule
     
