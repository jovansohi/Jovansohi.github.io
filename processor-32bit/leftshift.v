module leftshift (
   input [31:0] a, 
   input [4:0] n, 
   output [31:0] y);
    assign y = a << n;
endmodule
