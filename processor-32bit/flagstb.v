`timescale 1ns/1ps

module flagstb;
    // Inputs matching your module
    reg [31:0] result;
    reg        ain_msb;
    reg        bin_msb;
    reg        cout;
    reg [3:0]  opcode;
    reg        setflags;
    reg [3:0]  oldflags;

    // Output
    wire [3:0] newflags;

    // Instantiate the Unit Under Test (UUT)
    flags uut ( .result(result), .ain_msb(ain_msb), .bin_msb(bin_msb),.cout(cout),.opcode(opcode),.setflags(setflags),.oldflags(oldflags),.newflags(newflags)
    );

    initial begin
        $monitor("t=%0d ns | op=%b | set=%b | result=%h | flags(N,Z,C,V)=%b", 
                 $time, opcode, setflags, result, newflags);
        // set up intitial values
        result   = 32'd0;
        ain_msb  = 0;
        bin_msb  = 0;
        cout     = 0;
        opcode   = 4'b0000;
        setflags = 0;
        oldflags = 4'b1100; //test the hold 

        #10;

        //test small positive addition, n = 0, z = 0, 
        opcode   = 4'b0000;
        result   = 32'd7;   
        ain_msb  = 0;
        bin_msb  = 0;
        cout     = 0;
        setflags = 1;        //enable flag update
        #10;

        //test addition overflow msb result is 1
        opcode   = 4'b0000;
        result   = 32'h80000000; // Bit 31 is 1 (Negative) -> N=1
        ain_msb  = 0;            // a is positive so msb 0
        bin_msb  = 0;            // b is positive so msb 0
        setflags = 1;
        #10;

        // test subtraction with 0 result
        opcode   = 4'b0001;
        result   = 32'd0;        // test zero result so z = 0
        ain_msb  = 1;
        bin_msb  = 1;
        cout     = 1;             
        setflags = 1;
        #10;

        // test that C and V are cleared to 0 for non-arithmetic operations
        opcode   = 4'b0011;
        result   = 32'h0000000A;
        setflags = 1;
        #10;

        // tests flags don't change when select line is low
        setflags = 0;
        opcode   = 4'b0000; //addition so high result will trigger data change if select line is set
        result   = 32'hFFFFFFFF; // test data
        ain_msb  = 0;
        bin_msb  = 0;
        oldflags = 4'b1100;      // old flag that need to be held
        #10;

        $stop;
    end

endmodule 