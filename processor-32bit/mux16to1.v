
module mux16to1 (
    input wire [31:0] d0,d1,d2,d3,d4,d5,d6,d7,d8,d9,d10,d11,d12,d13,d14,d15, //holds value
    input wire [3:0] sel,
    output reg [31:0] y
);

    always @(*) begin
        case (sel)
            4'd0:  y = d0;
            4'd1:  y = d1;
            4'd2:  y = d2;
            4'd3:  y = d3;
            4'd4:  y = d4;
            4'd5:  y = d5;
            4'd6:  y = d6;
            4'd7:  y = d7;
            4'd8:  y = d8;
            4'd9:  y = d9;
            4'd10: y = d10;
            4'd11: y = d11;
            4'd12: y = d12;
            4'd13: y = d13;
            4'd14: y = d14;
            4'd15: y = d15;
            default: y = 32'b0;
        endcase
    end

endmodule