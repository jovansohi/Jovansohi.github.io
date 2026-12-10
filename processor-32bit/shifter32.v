module shifter32 ( 
  input  [31:0] a,         
  input  [4:0]  n,         // shift amount
  input  [2:0]  shift_ctrl,   
  output reg [31:0] y
  );
  
  wire [31:0] y_lsr, y_lsl, y_ror;
    rightshift u_lsr (.a(a), .n(n), .y(y_lsr));
    leftshift u_lsl (.a(a), .n(n), .y(y_lsl));
    rightrotate u_ror (.a(a), .n(n), .y(y_ror));
    
    always @(*) begin 
      case(shift_ctrl)
        3'b001: y = y_lsr; 
        3'b010: y = y_lsl; 
        3'b011: y = y_ror;
        default: y = a; 
      endcase 
    end 
  endmodule
