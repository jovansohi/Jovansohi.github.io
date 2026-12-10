// 2^16 x 32 RAM - reads are combinational, writes happen on the rising clock edge
module ram (
    input         clk,        // processor clock
    input         enable,     // 1 = RAM active
    input         read_write, // 1 = read, 0 = write (R=LDR / W=STR)
    input  [15:0] address,    // 16 bit memory addresses (2^16 locations)
    input  [31:0] data_in,    // 32 bit data to store (STR)
    output [31:0] data_out    // 32 bit data out (instruction fetch / LDR)
);

    reg [31:0] mem [0:65535]; // 32 bit memory, 2^16 address locations

    // read: data_out follows the address right away, high impedance if not enabled
    assign data_out = enable ? mem[address] : 32'bz;

    // write: only on the rising clock edge, so lines that are still settling can't cause stray writes
    always @(posedge clk) begin
        if (enable && !read_write)
            mem[address] <= data_in;
    end

endmodule
