module register_bank (
    input clk,reset,write_en,
    input [3:0] write_addr, read_addr_a, read_addr_b,
    input [31:0] write_data,
    output [31:0] read_data_a,read_data_b
);

    wire [15:0] write_select;

    wire [31:0] r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10, r11, r12, r13, r14, r15;

    // Decode the destination register address
    decoder4to16 dec0 (
        .address(write_addr),
        .select(write_select));

    // Register storage
    reg_file rf0 (.clk(clk), .reset(reset), .write_en(write_en), .write_select(write_select), .write_data(write_data), 
    .reg0(r0), .reg1(r1), .reg2(r2), .reg3(r3), .reg4(r4), .reg5(r5), .reg6(r6), .reg7(r7), .reg8(r8), .reg9(r9), .reg10(r10), .reg11(r11), .reg12(r12), .reg13(r13), .reg14(r14), .reg15(r15));

  	 // Read reg A
    mux16to1 mux_a (.sel(read_addr_a), 
    .d0(r0), .d1(r1), .d2(r2), .d3(r3), .d4(r4), .d5(r5), .d6(r6), .d7(r7), .d8(r8), .d9(r9), .d10(r10), .d11(r11), .d12(r12), .d13(r13), .d14(r14), .d15(r15), .y(read_data_a));

    // Read reg B
    mux16to1 mux_b (.sel(read_addr_b), 
    .d0(r0), .d1(r1), .d2(r2), .d3(r3), .d4(r4), .d5(r5), .d6(r6), .d7(r7), .d8(r8), .d9(r9), .d10(r10), .d11(r11), .d12(r12), .d13(r13), .d14(r14), .d15(r15), .y(read_data_b));

endmodule
