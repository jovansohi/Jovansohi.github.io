module condcheck (
    input  [3:0] cond,     // instruction bits 31-28
    input  [3:0] flags,    // flags {N,Z,C,V}
    output reg   executecheck      // 1 indicates to execute the instruction
    );
    
    wire V = flags[0];
    wire C = flags[1];
    wire Z = flags[2];
    wire N = flags[3];
    
    always @(*) begin
        case (cond)
            4'b0000: executecheck = 1'b1; // no condition so run
            4'b0001: executecheck = Z;   // checks z flag for eqaulity
            4'b0010: executecheck = ~Z & (N == V); // GT - checks non zero, neg and no overflow
            4'b0011: executecheck = (N != V); // LT - means clean negtive or there was a neg overflow
            4'b0100: executecheck = (N == V); // GE - means clean pos or large pos that rolled into a neg
            4'b0101: executecheck = Z | (N != V); // LE - checks if zero or less than
            4'b0110: executecheck = C & ~Z;   // HI - checks if c = 1 (no borrow) and z = 0 not zero 
            4'b0111: executecheck = ~C;  // LO of C is = 0 then a borrow was triggered meaning a < b
            4'b1000: executecheck = C;  // HS - checks if c = 1 (no borrow)
            default: executecheck = 1'b0;               
        endcase
    end
endmodule
