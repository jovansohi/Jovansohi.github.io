module mov_32 (
    input  [15:0] imm,     // 16-bit immediate
    output [31:0] y
);
    //concateinate with 0's
    assign y = {16'd0, imm};
endmodule
