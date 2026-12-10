// Top level of the 32-bit processor: connects the PC, RAM, ALU datapath and memory access block
// Each instruction takes 2 clock cycles: fetch (phase 0) then execute (phase 1)
module processor (
    input clk,
    input reset
);

    localparam NOP = 32'h0F00_0000;   // cond 0000, opcode 1111: changes nothing

    // ---------------- fetch / execute control ----------------
    reg        phase;   // 0 = fetch, 1 = execute
    reg [31:0] ir;      // instruction register: holds the instruction during execute

    // ---------------- wires between modules ----------------
    wire [7:0]  pc;                 // program counter
    wire [31:0] ram_out;            // RAM data out (instruction or LDR data)
    wire [15:0] mem_addr;           // address bus into the RAM
    wire        mem_rw;             // from memory_access: 1 = write (STR)
    wire [31:0] data_str;           // data to store in RAM (source 2)
    wire [31:0] unused_write_data;  // memory_access output not needed, aludatapath picks LDR data itself

    wire [31:0] src1, src2, alu_result;
    wire [3:0]  opcode, flags;
    wire        execute;            // 1 if the instruction's condition passed

    // phase flips every clock; the instruction is latched at the end of fetch
    always @(posedge clk) begin
        if (reset) begin
            phase <= 1'b0;
            ir    <= NOP;
        end
        else begin
            if (phase == 1'b0)
                ir <= ram_out;      // save the fetched instruction
            phase <= ~phase;
        end
    end

    // PC only counts at the end of fetch, so it moves once per instruction
    program_counter u_pc (
        .clk(clk), .reset(reset),
        .enable(phase == 1'b0),
        .program_count(pc)
    );

    // datapath sees a NOP during fetch so registers and flags only change during execute
    wire [31:0] dp_instr = phase ? ir : NOP;

    aludatapath u_dp (
        .clk(clk), .reset(reset),
        .instr(dp_instr),
        .ldr_data(ram_out),
        .src1_out(src1), .src2_out(src2),
        .opcode_out(opcode),
        .execute(execute),
        .alu_result(alu_result),
        .flags(flags)
    );

    // during fetch, give memory_access a NOP opcode so the address bus picks the PC
    wire [3:0] mem_opcode = phase ? ir[27:24] : 4'b1111;

    memory_access u_mem (
        .Mem_Addr_Bus(mem_addr),
        .ReadWrite(mem_rw),
        .DataSTR(data_str),
        .write_data(unused_write_data),
        .src1(src1), .src2(src2),
        .result(alu_result),
        .DataLDR(ram_out),
        .opcode(mem_opcode),
        .program_counter(pc)
    );

    // only store when it is an STR, its condition passed, and we are in execute
    wire do_store = mem_rw && execute && phase;

    ram u_ram (
        .clk(clk),
        .enable(1'b1),
        .read_write(~do_store),     // ram uses 1 = read, 0 = write
        .address(mem_addr),
        .data_in(data_str),
        .data_out(ram_out)
    );

endmodule
