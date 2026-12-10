module program_counter ( 
  input clk, 
  input reset, 
  input enable,
  output reg [7:0] program_count 
  ); 
  
  always @(posedge clk) begin 
    if (reset) 
      program_count <= 8'd0;
    else if (enable)
      program_count <= program_count + 8'b1;
    end 
  endmodule 
