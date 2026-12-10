`timescale 1ns/1ps
module mov32_tb;
    reg  [15:0] imm;
    wire [31:0] y;

    // Instantiate the immediate mover module
    mov_32 uut (.imm(imm), .y(y));

    initial begin
        $monitor("t=%0d ns  imm=%h -> y=%h", $time, imm, y);
        // small test case
        imm = 16'h0019;  
        #10;
        // Largest 16 bit possibility
        imm = 16'hFFFF;  
        #10;
        // Test 0
        imm = 16'h0000;  
        #10;

        $stop;
    end
endmodule
