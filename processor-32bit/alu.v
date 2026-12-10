module alu (
    input  [31:0] src1, src2, // 2 inputs for operations     
    input  [15:0] imm,
    input  [3:0]  opcode, // operation
    input  [3:0]  cond,  // conditional execution
    input  [2:0]  shift_ctrl, // Shift/Rotate instructions
    input         s,  // indicates whether to save flags
    input  [3:0]  flags_in, // old flags (NZCV)
    output reg [31:0] result, // final result after completed opertaions
    output [3:0]  flags_out, // updated flags
    output        execute
);

    localparam ADD  = 4'b0000;
    localparam SUB  = 4'b0001;
    localparam MUL  = 4'b0010;
    localparam ORR  = 4'b0011;
    localparam AND  = 4'b0100;
    localparam EOR  = 4'b0101;
    localparam MOVImm = 4'b0110;   // MOV imm
    localparam COPYR2toR1 = 4'b0111;   // copy R2 into R1
    localparam CMP  = 4'b1011;
    localparam LDR  = 4'b1101;
    localparam STR  = 4'b1110;
    localparam NOP  = 4'b1111;
    
    //shift only applies to R2 and must be done before operations
    wire [4:0]  shift_ROR_amt = imm[7:3];          
    wire [31:0] src2_shifted;
    shifter32 u_shift (.a(src2), .n(shift_ROR_amt), .shift_ctrl(shift_ctrl), .y(src2_shifted));
    
    // decalre a wire for each operation
    wire [31:0] add_sum, sub_diff, mul_y, or_y, and_y, xor_y, movimm_y, copyR2_y;
    wire        add_cout, sub_cout, mul_cout;
    
    // operations will be completed in parallel 
    adder32      add_unit   (.a(src1), .b(src2_shifted), .sum(add_sum),   .cout(add_cout));
    subtractor32 sub_unit   (.a(src1), .b(src2_shifted), .diff(sub_diff), .cout(sub_cout));
    multiplier32 mul_unit   (.a(src1), .b(src2_shifted), .y(mul_y), .cout(mul_cout));
    or32         or_unit    (.a(src1), .b(src2_shifted), .y(or_y));
    and32        and_unit   (.a(src1), .b(src2_shifted), .y(and_y));
    xor32        xor_unit   (.a(src1), .b(src2_shifted), .y(xor_y));
    mov_32       movimm_unit(.imm(imm), .y(movimm_y));
    copy_reg32   copyR2_unit(.a(src2_shifted), .y(copyR2_y));
    
    condcheck cond_unit (.cond(cond), .flags(flags_in), .executecheck(execute)); 
    
    // all results now we can assign it to result depending on opcode
    always @(*) begin
        case (opcode)
            ADD:  result = add_sum;
            SUB:  result = sub_diff;
            MUL:  result = mul_y;
            ORR:  result = or_y;
            AND:  result = and_y;
            EOR:  result = xor_y;
            MOVImm: result = movimm_y;
            COPYR2toR1: result = copyR2_y;
            CMP:  result = sub_diff;   
            default: result = 32'd0;      
        endcase
    end
    
    // check if the operation code required the ALU
    wire no_alu = (opcode == NOP) || (opcode == LDR) || (opcode == STR);
    // check if compare was used
    wire is_cmp   = (opcode == CMP);
    // apply an and statement so flags are only set if excute and s or CMp are true and that alu
    wire setflags = execute && !no_alu && (s || is_cmp);

    // check whether to feed add or subtract carry into the flag check
    wire cout_sel = (opcode == ADD) ? add_cout :(opcode == MUL) ? mul_cout : sub_cout;

    flags u_flags (
        .result(result),
        .ain_msb(src1[31]),
        .bin_msb(src2_shifted[31]),
        .cout(cout_sel),
        .opcode(opcode),
        .setflags(setflags),
        .oldflags(flags_in),
        .newflags(flags_out)
    );

endmodule
