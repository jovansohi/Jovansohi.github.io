module test_memory_access;
reg [31:0] src1, src2, result, DataLDR, expected_DataSTR, expected_write_data;
reg [7:0] program_counter;
reg [3:0] opcode;
reg expected_ReadWrite;
reg [15:0] expected_Mem_Addr_Bus; 

wire [15:0] Mem_Addr_Bus; 
wire ReadWrite; //1= Write, 0 = read
wire [31:0] DataSTR, write_data;   // DataSTR: data to RAM on a store
wire match_RW, match_Addr, match_DataSTR, match_writedata;

assign match_RW      = (ReadWrite    === expected_ReadWrite);
assign match_Addr    = (Mem_Addr_Bus === expected_Mem_Addr_Bus);
assign match_DataSTR = (DataSTR      === expected_DataSTR);
assign match_writedata  = (write_data  === expected_write_data);

    memory_access dut (
        .Mem_Addr_Bus (Mem_Addr_Bus),
        .ReadWrite    (ReadWrite),
        .DataSTR      (DataSTR),
        .write_data  (write_data),
        .src1         (src1),
        .src2         (src2),
        .result       (result),
        .DataLDR      (DataLDR),
        .opcode       (opcode),
        .program_counter       (program_counter)
    );

initial
begin

        src1 = 32'h0000_1234;        // address = 4660
        src2 = 32'hBBBB_BBBB;       // store data = 3149642683
        result = 32'hAAAA_AAAA;   // ALU Result = 2863311530
        DataLDR = 32'hDDDD_DDDD;     // data from RAM = 3722304989
        program_counter = 8'hFF; 	    //PC = 255
        opcode = 4'b1101;      // LDR
        expected_ReadWrite = 1'b0; 
	expected_Mem_Addr_Bus = 16'h1234; 
	expected_DataSTR = 32'hBBBB_BBBB; 
	expected_write_data = 32'hDDDD_DDDD;
    #10 opcode = 4'b1110;      // STR
        expected_ReadWrite = 1'b1; 
	expected_Mem_Addr_Bus = 16'h1234; 
	expected_DataSTR = 32'hBBBB_BBBB; 
	expected_write_data = 32'hAAAA_AAAA;
    #10 opcode = 4'b0000;      // ADD
        expected_ReadWrite = 1'b0; 
	expected_Mem_Addr_Bus = 16'h00FF; 
	expected_DataSTR = 32'hBBBB_BBBB; 
	expected_write_data = 32'hAAAA_AAAA;
    #10 opcode = 4'b1111;      // NOP
        expected_ReadWrite = 1'b0; 
	expected_Mem_Addr_Bus = 16'h00FF; 
	expected_DataSTR = 32'hBBBB_BBBB; 
	expected_write_data = 32'hAAAA_AAAA;
    #10 $finish;
    end
 
        initial
        $monitor($time, " opcode=%b RW=%b Addr=%h DataSTR=%h writedata=%h | match: RW=%b Addr=%b DataSTR=%b writedata=%b",
                 opcode, ReadWrite, Mem_Addr_Bus, DataSTR, write_data,
                 match_RW, match_Addr, match_DataSTR, match_writedata);
endmodule

