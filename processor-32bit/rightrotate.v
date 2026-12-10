module rightrotate (
  input [31:0] a, 
  input [4:0] n, 
  output [31:0] y);
    wire [63:0] doubledbits = {a, a};       // two copies side by side so they can wrap around
    wire [63:0] shifted = doubledbits >> n; // shift all bits right
    assign y = shifted[31:0];           // keep the LSB 32 bits
endmodule
