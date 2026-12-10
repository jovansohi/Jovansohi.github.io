# 32-bit processor in Verilog

Group project for ENGR 468 (Advanced Digital System Design) at UBC Okanagan, fall 2026.

A 32-bit processor that runs each instruction in two clock cycles, fetch then execute. It has an ARM-style instruction set: every instruction carries a 4-bit condition code that is checked against the N, Z, C and V flags before it runs.

**My parts:** the memory-access module and its testbench (`memory_access.v`, `testbench_memory_access.v`), contributions to the top-level processor (`processor.v`), and the top-level testbench (`processor_tb.v`). My teammates built the other modules.

A write-up with a waveform of the test program is on my [projects page](https://jovansohi.github.io/projects.html#processor).

## Instruction format

| Bits | Field |
|---|---|
| 31–28 | Condition: 0000 always, 0001 EQ, 0010 GT, 0011 LT, 0100 GE, 0101 LE, 0110 HI, 0111 LO, 1000 HS |
| 27–24 | Opcode |
| 23 | S: update the flags |
| 22–19 | Destination register |
| 18–15 | Source register 1 |
| 14–11 | Source register 2 |
| 18–3 | 16-bit immediate (MOV) |
| 10–6 | Shift amount |
| 2–0 | Shift type: 001 LSR, 010 LSL, 011 ROR |

Opcodes: 0000 ADD, 0001 SUB, 0010 MUL, 0011 ORR, 0100 AND, 0101 EOR, 0110 MOV immediate, 0111 MOV register, 1011 CMP, 1101 LDR, 1110 STR, 1111 NOP.

## Files

- **Top level:** `processor.v`, `program_counter.v`, `ram.v` (2<sup>16</sup> × 32)
- **Memory access:** `memory_access.v`
- **Datapath:** `aludatapath.v`, `register_bank.v`, `decoder4to16.v`, `reg_file.v`, `mux16to1.v`
- **ALU:** `alu.v`, `adder32.v`, `subtractor32.v`, `multiplier32.v`, `and32.v`, `or32.v`, `xor32.v`, `mov_32.v`, `copy_reg32.v`, `shifter32.v`, `leftshift.v`, `rightshift.v`, `rightrotate.v`, `flags.v`, `condcheck.v`
- **Testbenches:** one per module, plus `processor_tb.v` for the whole processor
- **Test program:** `data.txt`, twelve instructions that `processor_tb.v` loads into RAM

## Run the full-processor test

With [Icarus Verilog](https://steveicarus.github.io/iverilog/):

```
iverilog -g2005 -s processor_tb -o cpu.vvp processor_tb.v processor.v program_counter.v ram.v memory_access.v aludatapath.v register_bank.v decoder4to16.v reg_file.v mux16to1.v alu.v adder32.v subtractor32.v multiplier32.v and32.v or32.v xor32.v mov_32.v copy_reg32.v shifter32.v leftshift.v rightshift.v rightrotate.v flags.v condcheck.v
vvp cpu.vvp
```

The testbench prints one trace line per instruction, then checks all 16 registers, the flags and the two RAM locations the program stores to. It ends with `ALL CHECKS PASSED`.

| # | Instruction | Result |
|---|---|---|
| 1 | `MOV R5, #13` | R5 = 13 |
| 2 | `MOV R2, #4` | R2 = 4 |
| 3 | `ADD R3, R5, R2, LSR #1` | R3 = 15 |
| 4 | `MULS R4, R3, R5` | R4 = 195 |
| 5 | `MOV R10, #256` | R10 = 256 |
| 6 | `MOV R7, #512` | R7 = 512 |
| 7 | `CMP R5, R2` | flags NZCV = 0010 |
| 8 | `EOR R12, R5, R2` | R12 = 9 |
| 9 | `SUB R11, R2, R5` | R11 = -9 |
| 10 | `STRGT R12, [R7]` | RAM[512] = 9 |
| 11 | `STRLE R11, [R10]` | skipped: LE is false |
| 12 | `LDR R9, [R10]` | R9 = RAM[256] = 0 |

## Notes for this public copy

I removed review notes and personal details from comments. I also updated two unit testbenches, `cond_checktb.v` and `pc_tb.v`, so they compile against the final modules. All the testbenches compile and run in Icarus Verilog 12.
