module decoder4to16 (
    input wire [3:0] address,
    output reg [15:0] select
);

    always @(*) begin
        select = 16'b0;
        select[address] = 1'b1;
    end

endmodule
