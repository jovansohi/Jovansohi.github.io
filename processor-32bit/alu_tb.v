`timescale 1ns / 1ps

module alu_tb;

    reg  [31:0] src1;
    reg  [31:0] src2;
    reg  [15:0] imm;
    reg  [3:0]  opcode;
    reg  [3:0]  cond;
    reg  [2:0]  shift_ctrl;
    reg         s;
    reg  [3:0]  flags_in;
    wire [31:0] result;
    wire [3:0]  flags_out;

    alu uut (
        .src1(src1),
        .src2(src2),
        .imm(imm),
        .opcode(opcode),
        .cond(cond),
        .shift_ctrl(shift_ctrl),
        .s(s),
        .flags_in(flags_in),
        .result(result),
        .flags_out(flags_out)
    );

    localparam ADD        = 4'b0000;
    localparam SUB        = 4'b0001;
    localparam MUL        = 4'b0010;
    localparam ORR        = 4'b0011;
    localparam AND        = 4'b0100;
    localparam EOR        = 4'b0101;
    localparam MOVImm     = 4'b0110;
    localparam COPYR2toR1 = 4'b0111;
    localparam CMP        = 4'b1011;
    localparam NOP        = 4'b1111;
    localparam COND_AL    = 4'b0000; 

    initial begin
        $monitor("Time=%0d ns | Op=%b | Src1=%0b | Src2=%0b | Result=%0b | Flags in={%b} Flags={%b}", 
                 $time, opcode, src1, src2, result, flags_in, flags_out);

        // Initialize inputs
        src1       = 32'd0;
        src2       = 32'd0;
        imm        = 16'd0;
        opcode     = NOP;
        cond       = COND_AL;
        shift_ctrl = 3'b000;
        s          = 1'b0;
        flags_in   = 4'b0101;

        #10;
                // test small positive addition, n = 0, z = 0,
        src1   = 32'd20;
        src2   = 32'd10;
        opcode = ADD;
        s      = 1'b1;
        #10;

        // test SUB Z=1 flag check
        src1   = 32'd10;
        src2   = 32'd10;
        opcode = SUB;
        s      = 1'b1;
        #10;

        // test SUB resulting in Negative, N=1
        src1   = 32'd10;
        src2   = 32'd20;
        opcode = SUB;
        s      = 1'b1;
        #10;

        //test ADD Overflow, V=1 flag check
        src1   = 32'h7FFFFFFF;
        src2   = 32'h00000001;
        opcode = ADD;
        s      = 1'b1;
        #10;

        //test SUB Overflow V=1 flag check
        src1   = 32'h7FFFFFFF;
        src2   = 32'h80000000;
        opcode = SUB;
        s      = 1'b1;
        #10;

        // test Multiplication
        src1   = 32'd4;
        src2   = 32'd2;
        opcode = MUL;
        s      = 1'b0; // test old flags are held
        #10;

        // test bit operations: ORR, AND, EOR
        src1   = 32'h0F0F0F0F;
        src2   = 32'h33333333;
        opcode = ORR;
        #10;
        opcode = AND;
        #10;
        opcode = EOR;
        #10;

        // test MOV Immediate
        imm    = 16'd1234;
        opcode = MOVImm;
        #10;

        // test Copy Register 
        src2   = 32'h12345678;
        opcode = COPYR2toR1;
        #10;

        // test CMP Instruction
        src1   = 32'd50;
        src2   = 32'd30;
        opcode = CMP;
        #10;

        // test Shift Integration Logical Shift Left on src2)
        src2       = 32'd4;
        imm        = 16'b0000000000011000; // bits [7:3] corresponding witha shift amount 3
        shift_ctrl = 3'b010;                  // LSL
        opcode     = COPYR2toR1;
        #10;
        
        // test whether false cond skips instruction
        cond = 4'b0001; 
        s = 1'b1; 
        flags_in = 4'b1010;
        #10;
        
        // test whether condition passes
        flags_in = 4'b0100;
        #10;
        
        $stop;
    end

endmodule
        