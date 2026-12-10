module subtractor32 (
  input [31:0] a,
  input [31:0] b, 
  output [31:0] diff, 
  output cout
  ); 
  assign {cout,diff} = {1'b0, a} + {1'b0, ~b} + 33'd1; 
endmodule

