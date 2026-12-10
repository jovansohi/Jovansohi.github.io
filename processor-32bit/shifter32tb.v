`timescale 1ns/1ps
module shifter32_tb;
    reg  [31:0] a;
    reg  [4:0]  n;
    reg  [2:0]  shift_ctrl;
    wire [31:0] y;
    
    shifter32 uut (.a(a), .n(n), .shift_ctrl(shift_ctrl), .y(y));

    initial begin
        $monitor("t=%0d ns  a=%h n=%0d shift_ctrl=%b  y=%h", $time, a, n, shift_ctrl, y);

        a = 32'h80000001; // chose as it has a bit at the start and end 1000 --- 0001
        n = 5'd4;

        // no shift
        shift_ctrl = 3'b000;  
        #10;
        // LSR by 4 
        shift_ctrl = 3'b001;  
        #10;
        // LSL by 4
        shift_ctrl = 3'b010;  
        #10;
        // ROR by 4.
        shift_ctrl = 3'b011;  
        #10;
        

        $stop;
    end
endmodule
