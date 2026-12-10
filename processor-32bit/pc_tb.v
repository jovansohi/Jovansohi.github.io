`timescale 1ns/1ps

module pc_tb; 
  reg clk;
  reg reset; 
  wire [7:0] count; 
  
  program_counter uut ( .clk(clk), .reset(reset), .enable(1'b1), .program_count(count)); 
  
  initial clk = 0;
  always #5 clk = ~clk; 
  
  initial begin 
    $monitor("t=%0d ns | reset=%b | count=%h", $time, reset, count);
    
    reset = 1; 
    #10; 
    reset = 0;
    #30;
    reset = 1; 
    #20;
    reset = 0; 
    #20;
    
    $stop;
  end 
endmodule 
