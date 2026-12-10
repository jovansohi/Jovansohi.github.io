`timescale 1ns/1ps
module copy_reg32tb;
    reg  [31:0] a;
    wire [31:0] y;
    
    copy_reg32 uut (.a(a), .y(y));

    initial begin
        $monitor("t=%0d ns  a=%h -> y=%h", $time, a, y);

        // test mixed bits
        a = 32'h12341234;  
        #10;
        // test full bits
        a = 32'hFFFFFFFF; 
        #10; 
        // test msb
        a = 32'h80000000;  
        #10;
        $stop;
    end
endmodule
