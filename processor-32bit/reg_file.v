module reg_file (
    input clk,reset,write_en,
    input [15:0] write_select,
    input [31:0] write_data,

    output [31:0] reg0,reg1,reg2,reg3,reg4,reg5,reg6,reg7,reg8,reg9,reg10,reg11,reg12,reg13,reg14,reg15
);
    reg [31:0] regs [0:15];
    integer i;

    always @(posedge clk) begin
        if (reset == 1'b1) begin // Clear all 16 registers
            i = 0;
            while (i < 16) begin
                regs[i] <= 32'b0;
                i = i + 1;
            end
        end
        else if (write_en == 1'b1) begin // Write only to the selected register
            i = 0;
            while (i < 16) begin
                if (write_select[i])
                    regs[i] <= write_data;
                i = i + 1;
            end
        end
    end

    // Connect each stored value to its output
    assign reg0  = regs[0];
    assign reg1  = regs[1];
    assign reg2  = regs[2];
    assign reg3  = regs[3];
    assign reg4  = regs[4];
    assign reg5  = regs[5];
    assign reg6  = regs[6];
    assign reg7  = regs[7];
    assign reg8  = regs[8];
    assign reg9  = regs[9];
    assign reg10 = regs[10];
    assign reg11 = regs[11];
    assign reg12 = regs[12];
    assign reg13 = regs[13];
    assign reg14 = regs[14];
    assign reg15 = regs[15];

endmodule
