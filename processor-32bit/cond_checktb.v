`timescale 1ns/1ps
module cond_check_tb;
    reg  [3:0] cond, flags;
    wire       executecheck;

    condcheck uut (.cond(cond), .flags(flags), .executecheck(executecheck));

    initial begin
        $monitor("t=%0d ns  cond=%b flags(NZCV)=%b  executecheck=%b",
                 $time, cond, flags, executecheck);

        // Each condition gets one case that should run (exec=1)
        // and one that should be skipped (exec=0).
        cond=4'b0000; flags=4'b0000; #10;  // test 0 condition with 0 flags output 1
        cond=4'b0000; flags=4'b1111; #10;  // test 0 condition with 1 flags output 1
        cond=4'b0001; flags=4'b0100; #10;  // tests EQ,  Z=1 output 1
        cond=4'b0001; flags=4'b0000; #10;  // tests EQ,  Z=0 output 0
        cond=4'b0010; flags=4'b0000; #10;  // tests GT,  Z=0 N=V  output 1
        cond=4'b0010; flags=4'b0100; #10;  // tests GT,  Z=1  output 0 
        cond=4'b0011; flags=4'b1000; #10;  // tests LT,  N!=V output 1
        cond=4'b0011; flags=4'b0000; #10;  // tests LT,  N=V  output 0
        cond=4'b0100; flags=4'b0000; #10;  // tests GE,  N=V output 1
        cond=4'b0100; flags=4'b1000; #10;  // tests GE,  N!=V  output 0
        cond=4'b0101; flags=4'b0100; #10;  // tests LE,  Z=1  output 1
        cond=4'b0101; flags=4'b0000; #10;  // tests LE,  Z=0 N=V  output 0
        cond=4'b0110; flags=4'b0010; #10;  // tests HI,  C=1 Z=0  output 1
        cond=4'b0110; flags=4'b0110; #10;  // tests HI,  Z=1  ouput 0
        cond=4'b0111; flags=4'b0000; #10;  // tests LO,  C=0  output 1
        cond=4'b0111; flags=4'b0010; #10;  // tests LO,  C=1  output 0
        cond=4'b1000; flags=4'b0010; #10;  // tests HS,  C=1  output 1
        cond=4'b1000; flags=4'b0000; #10;  // tests HS,  C=0  output 0

        $stop;
    end
endmodule
