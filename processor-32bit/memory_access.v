module memory_access(Mem_Addr_Bus, ReadWrite, DataSTR, write_data, src1, src2, result, DataLDR, opcode, program_counter);

output [15:0] Mem_Addr_Bus; 
output ReadWrite; //1= Write, 0 = read
output [31:0] DataSTR, write_data;   // DataSTR: data to RAM on a store

input  [31:0] src1, src2, result, DataLDR;  // DataLDR: data from RAM on a load
input  [3:0]  opcode;
input  [7:0] program_counter; // Specified in project, feeds into mux with 16 bit inputs and outputs, but will automaticaly zero extend because PC counts from address 0


wire [15:0] Addr_Bus_Data;
wire Addr_Bus_Sel, is_LDR, is_STR;

assign is_LDR = opcode == 4'b1101;
assign is_STR = opcode == 4'b1110;

assign Addr_Bus_Sel = is_STR | is_LDR;
assign ReadWrite = is_STR;
assign write_data = (is_LDR==1'b1)? DataLDR : result;
assign Addr_Bus_Data = src1[15:0]; //2^16 words of ram so source1 only needs to be this wide
assign Mem_Addr_Bus = (Addr_Bus_Sel == 1'b1) ? Addr_Bus_Data : program_counter;
assign DataSTR = src2;
endmodule


