module multiplier32 (
    input  [31:0] a, b,
    output [31:0] y,
    output        cout   // 1 if product doesn't fit in 32 bits
);
    wire [63:0] full = a * b;
    assign y    = full[31:0];
    assign cout = |full[63:32];
endmodule
