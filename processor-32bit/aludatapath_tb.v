
`timescale 1ns/1ps

module aludatapath_tb;

reg clk, reset;
reg [31:0] instr;
reg [31:0] ldr_data;

wire [31:0] src1_out, src2_out;
wire [3:0] opcode_out;
wire execute;
wire [31:0] alu_result;
wire [3:0] flags;

// Connect the actual ALU datapath to the testbench
aludatapath dut (
    .clk(clk),
    .reset(reset),
    .instr(instr),
    .ldr_data(ldr_data),
    .src1_out(src1_out),
    .src2_out(src2_out),
    .opcode_out(opcode_out),
    .execute(execute),
    .alu_result(alu_result),
    .flags(flags)
);

// Generate a clock with a 10 ns period
always #5 clk = ~clk;

// Check the value stored in a register
task check_reg;
    input [3:0] reg_num;
    input [31:0] expected;
    begin
        // Use a NOP instruction to select the register for reading
        instr = {4'b0000, 4'b1111, 1'b0, 4'b0000, reg_num, 4'd0, 5'd0, 3'b000, 3'b000};
        #1;

        if (src1_out !== expected)
            $display("FAIL");
        else
            $display("PASS: R%0d = %0d", reg_num, src1_out);
    end
endtask

initial begin

    // Initialize signals and reset the datapath
    clk = 0;
    reset = 1;
    instr = 32'b0;
    ldr_data = 32'b0;

    #10;
    reset = 0;

    // Load 10 into register R1 using MOV immediate
    instr = {4'b0000, 4'b0110, 1'b0, 4'd1, 16'd10, 3'b000};
    @(posedge clk);
    #1;

    // Load 20 into register R2 using MOV immediate
    instr = {4'b0000, 4'b0110, 1'b0, 4'd2, 16'd20, 3'b000};
    @(posedge clk);
    #1;

    // ADD: R3 = R1 + R2 = 10 + 20 = 30
    instr = {4'b0000, 4'b0000, 1'b0, 4'd3, 4'd1, 4'd2, 5'd0, 3'b000, 3'b000};
    @(posedge clk);
    #1;

    // SUB: R4 = R2 - R1 = 20 - 10 = 10
    instr = {4'b0000, 4'b0001, 1'b0, 4'd4, 4'd2, 4'd1, 5'd0, 3'b000, 3'b000};
    @(posedge clk);
    #1;

    // MUL: R5 = R1 * R2 = 10 * 20 = 200
    instr = {4'b0000, 4'b0010, 1'b0, 4'd5, 4'd1, 4'd2, 5'd0, 3'b000, 3'b000};
    @(posedge clk);
    #1;

    // check the values stored in the registers
    check_reg(4'd1, 32'd10);
    check_reg(4'd2, 32'd20);
    check_reg(4'd3, 32'd30);
    check_reg(4'd4, 32'd10);
    check_reg(4'd5, 32'd200);

    $display("done");
    $finish;

end

endmodule
