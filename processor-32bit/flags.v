module flags ( 
  input [31:0] result, 
  input ain_msb,
  input bin_msb,
  input cout, 
  input [3:0] opcode, 
  input setflags, 
  input [3:0] oldflags,
  output reg [3:0] newflags 
  );
  
  // n and z are independent of the operation 
  wire n = result[31]; // check for negative signed bit
  wire z = (result== 32'd0); // check if 0 
  reg c, v; 
  
  always @(*) begin 
    case(opcode) 
      4'b0000: begin 
        c = cout;
        // check if the signs are the same if the msb is different that indicates overflow
        v = (ain_msb == bin_msb) && (result[31] != ain_msb);
      end
      4'b0010: begin
        // product overflowed 32 bits
        c = cout;
        v = 1'b0;   // V not defined for multiplication
      end
      4'b0001, 4'b1011: begin 
        // same logic block for subtraction and compare as compare uses subtraction
        c = cout;
        // check if the signs are the different as for subtraction that causes overflow
        v = (ain_msb != bin_msb) && (result[31] != ain_msb);
      end 
      default: 
      begin
      //reset c and v for other operations
      c = 1'b0;
      v = 1'b0;
    end 
  endcase 
  
  if (setflags) 
    newflags = {n,z,c,v};
  else
    newflags = oldflags;
  end 
endmodule 
      
      
  
