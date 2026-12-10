// Testbench for the full processor: loads data.txt into RAM, runs the 12 instructions,
// then prints and checks all registers, the flags and the RAM locations used by STR/LDR
`timescale 1ns/1ps
module processor_tb;
    parameter [31:0] PRELOAD = 32'd0; // value placed in RAM[256] before program runs 
    reg clk, reset;
    integer i;
    integer errors;
    
    reg [31:0] exp_reg [0:15]; //expected final valueso f each registers

    processor cpu (.clk(clk), .reset(reset));

    // 10 ns clock, rising edges at 5, 15, 25 ...
    initial clk = 0;
    always #5 clk = ~clk;

    // trace: one line per instruction, printed in the middle of its execute cycle
    always @(negedge clk)
        if (!reset && cpu.phase)
            $display("t=%0t  PC=%0d  IR=%h  op=%b  exec=%b  addr=%h  ram_out=%h  store=%b",
                     $time, cpu.pc, cpu.ir, cpu.ir[27:24], cpu.execute,
                     cpu.mem_addr, cpu.ram_out, cpu.do_store);

//checking tasks, x or z in design will count as failure
 task check_reg;
        input integer num;
        input [31:0]  actual;
        input [31:0]  expected;
        begin
            if (actual !== expected) begin
                errors = errors + 1;
                $display("FAIL R%0d: got %h (%0d), expected %h (%0d)",
                         num, actual, $signed(actual), expected, $signed(expected));
            end else
                $display("PASS R%0d = %h (%0d)", num, actual, $signed(actual));
        end
    endtask

    task check_word;
        input [8*10-1:0] name;
        input [31:0]     actual;
        input [31:0]     expected;
        begin
            if (actual !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: got %h, expected %h", name, actual, expected);
            end else
                $display("PASS %0s = %h", name, actual);
        end
    endtask

    task check_bit;
        input [8*10-1:0] name;
        input            actual;
        input            expected;
        begin
            if (actual !== expected) begin
                errors = errors + 1;
                $display("FAIL %0s: got %b, expected %b", name, actual, expected);
            end else
                $display("PASS %0s = %b", name, actual);
        end
    endtask

   initial begin
        $dumpfile("wave.vcd");            // waveform file for the VS Code viewer
        $dumpvars(0, processor_tb);
        errors = 0;

        // Expected final registers, worked out from the program. Anything not listed stays 0.
        for (i = 0; i < 16; i = i + 1)
            exp_reg[i] = 32'd0;
        exp_reg[2]  = 32'd4;            // MOV R2, 4
        exp_reg[3]  = 32'd15;           // ADD R3, R5, R2 LSR 1  ->  13 + (4 >> 1)
        exp_reg[4]  = 32'd195;          // MULS R4, R3, R5       ->  15 * 13
        exp_reg[5]  = 32'd13;           // MOV R5, 13
        exp_reg[7]  = 32'd512;          // MOV R7, 512
        exp_reg[9]  = PRELOAD;          // LDR R9, [R10]         ->  whatever RAM[256] holds (STR LE is skipped)
        exp_reg[10] = 32'd256;          // MOV R10, 256
        exp_reg[11] = 32'hFFFF_FFF7;    // SUB R11, R2, R5       ->  4 - 13 = -9
        exp_reg[12] = 32'd9;            // EOR R12, R5, R2       ->  13 xor 4
        // R15 must stay 0: CMP and the two STRs have 1111 in their destination field but must not write back

        // clear the RAM, load the program, then place the PRELOAD value at address 256
        for (i = 0; i < 65536; i = i + 1)
            cpu.u_ram.mem[i] = 32'd0;
        $readmemb("data.txt", cpu.u_ram.mem, 0, 11);   // the 12 program words go in addresses 0 to 11
        cpu.u_ram.mem[256] = PRELOAD;

        // hold reset through the first rising edge
        reset = 1;
        @(posedge clk);
        #1 reset = 0;

        // 12 instructions x 2 cycles each
        repeat (24) @(posedge clk);
        #1;

        // results
        $display("---------------- registers ----------------");
        for (i = 0; i < 16; i = i + 1)
            check_reg(i, cpu.u_dp.rb.rf0.regs[i], exp_reg[i]);

        // flags are {N,Z,C,V}. The last instruction that sets them is CMP R5, R2 (13 - 4 = 9):
        // positive and non-zero, no overflow. That is also why GT is true and LE is false.
        $display("---------------- flags ----------------");
        $display("flags NZCV = %b", cpu.u_dp.flags);
        check_bit("flag N", cpu.u_dp.flags[3], 1'b0);
        check_bit("flag Z", cpu.u_dp.flags[2], 1'b0);
        // C (flags[1]) is printed above but not checked: it depends on your subtract carry convention
        check_bit("flag V", cpu.u_dp.flags[0], 1'b0);

        $display("---------------- RAM ----------------");
        check_word("RAM[512]", cpu.u_ram.mem[512], 32'd9);   // STR GT R12, [R7] executed: R12 = 9
        check_word("RAM[256]", cpu.u_ram.mem[256], PRELOAD); // STR LE R11, [R10] skipped: unchanged

        $display("-------------------------------------------");
        if (errors == 0) $display("ALL CHECKS PASSED");
        else             $display("%0d CHECK(S) FAILED", errors);

        $writememh("ram_out.txt", cpu.u_ram.mem, 0, 15);   // program area
        $finish;
    end
endmodule
