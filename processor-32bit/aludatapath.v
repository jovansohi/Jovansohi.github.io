module aludatapath (
    input         clk,
    input         reset,
    input  [31:0] instr,        // current instruction from RAM later
    input  [31:0] ldr_data,     // load register 

    // outputs for memory control block
    output [31:0] src1_out,     // Source 1 value 
    output [31:0] src2_out,     // Source 2 value  
    output [3:0]  opcode_out,
    output        execute,      // cond passed memory control 

    // outputs needed for testbench
    output [31:0] alu_result,
    output [3:0]  flags         // {N,Z,C,V}
);

    localparam LDR = 4'b1101;

    // instruction decode
    wire [3:0]  cond       = instr[31:28];
    wire [3:0]  opcode     = instr[27:24];
    wire        s_bit      = instr[23];
    wire [3:0]  rd         = instr[22:19];
    wire [3:0]  src1_reg        = instr[18:15];   // address into reg bank
    wire [3:0]  src2_reg        = instr[14:11];   // address into reg bank
    wire [15:0] imm        = instr[18:3];
    wire [2:0]  shift_ctrl = instr[2:0];

    assign opcode_out = opcode;

    // register bank
    wire [31:0] src1, src2;
    wire [31:0] write_data;
    wire        write_en;

    register_bank rb (
        .clk(clk), .reset(reset),
        .write_en(write_en),
        .write_addr(rd),
        .read_addr_a(src1_reg),
        .read_addr_b(src2_reg),
        .write_data(write_data),
        .read_data_a(src1),
        .read_data_b(src2)
    );

    assign src1_out = src1;
    assign src2_out = src2;

    //flags register 
    // The ALU's flags module already holds the old value when it isn't updating,
    // so this register can simply load flags_next every clock.
    reg  [3:0] flags_reg; //starts empty
    wire [3:0] flags_next; // flasg alu computes for new flags

    always @(posedge clk) begin
        if (reset) flags_reg <= 4'b0000;
        else       flags_reg <= flags_next; //pushes new flags in at poseedge
    end

    // connects stored vakue to output port for testbench
    assign flags = flags_reg;

    //ALU
    wire [31:0] result;

    alu alu_unit (
        .src1(src1), .src2(src2),
        .imm(imm),
        .opcode(opcode),
        .cond(cond),
        .shift_ctrl(shift_ctrl),
        .s(s_bit),
        .flags_in(flags_reg), // stored flag from previous instruction
        .result(result),
        .flags_out(flags_next), // new flags
        .execute(execute)
    );
    assign alu_result = result;

    // data-processing ops (opcode[3] = 0) and LDR write back to a register
    wire writes_reg = (opcode[3] == 1'b0) || (opcode == LDR);

    assign write_en   = execute && writes_reg;           // condition must pass
    assign write_data = (opcode == LDR) ? ldr_data : result;

endmodule

