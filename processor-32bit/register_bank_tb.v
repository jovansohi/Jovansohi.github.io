`timescale 1ns/1ps

module register_bank_tb;
    reg clk, reset, write_en;
    reg [3:0] write_addr, read_addr_a, read_addr_b;
    reg [31:0] write_data, alu_result;
    wire [31:0] read_data_a, read_data_b;

    register_bank dut (
        .clk(clk),
        .reset(reset),
        .write_en(write_en),
        .write_addr(write_addr),
        .write_data(write_data),
        .read_addr_a(read_addr_a),
        .read_addr_b(read_addr_b),
        .read_data_a(read_data_a),
        .read_data_b(read_data_b)
    );

    // Clock period = 10 ns
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        // Initialize inputs
        reset = 1;
        write_en = 0;
        write_addr = 0;
        write_data = 0;
        read_addr_a = 0;
        read_addr_b = 0;
        alu_result = 0;

        // Reset is high at the rising edge at 5 ns
        #7;
        reset = 0;

        // At 8 ns: prepare R2 = 10 as next posedge clk is 15ns
        #1;
        write_en = 1;
        write_addr = 2;
        write_data = 32'd10;

        // At 18 ns: prepare R3 = 20
        #10;
        write_addr = 3;
        write_data = 32'd20;

        // At 28 ns: prepare R15 = 7
        #10;
        write_addr = 15;
        write_data = 32'd7;

        // At 38 ns: select source1 = R2, source2 = R3
        #10;
        write_en = 0;
        read_addr_a = 2;
        read_addr_b = 3;

        #1;
        if (read_data_a !== 32'd10)
            $display("FAIL: source1 R2 = %0d", read_data_a);
        else
            $display("PASS: source1 R2 = %0d", read_data_a);

        if (read_data_b !== 32'd20)
            $display("FAIL: source2 R3 = got %0d", read_data_b);
        else
            $display("PASS: source2 R3 = %0d", read_data_b);

        // R15 = R2 + R3 = 10 + 20 = 30
        #1;
        alu_result = read_data_a + read_data_b;

        // At 42 ns: prepare write before posedge clk at 45 ns
        #2;
        write_en = 1;
        write_addr = 15;
        write_data = alu_result;

        // At 47 ns: write has occurred; select destination R15
        #5;
        write_en = 0;
        read_addr_a = 15;

        #1;
        if (read_data_a !== 32'd30)
            $display("FAIL: destination R15 = %0d", read_data_a);
        else
            $display("PASS: destination R15 = %0d", read_data_a);

        // R2 = R3 + R15 = 20 + 30 = 50
        #1;
        read_addr_a = 3;
        read_addr_b = 15;

        #1;
        if (read_data_a !== 32'd20)
            $display("FAIL: source1 R3 expected 20 =%0d", read_data_a);
        else
            $display("PASS: source1 R3 = %0d", read_data_a);

        if (read_data_b !== 32'd30)
            $display("FAIL: source2 R15 = %0d", read_data_b);
        else
            $display("PASS: source2 R15 = %0d", read_data_b);

        #1;
        alu_result = read_data_a + read_data_b;

        // At 52 ns: prepare write before rising edge at 55 ns
        #1;
        write_en = 1;
        write_addr = 2;
        write_data = alu_result;

        // At 57 ns: select destination R2
        #5;
        write_en = 0;
        read_addr_a = 2;

        #1;
        if (read_data_a !== 32'd50)
            $display("FAIL: destination R2 expected 50, got %0d", read_data_a);
        else
            $display("PASS: destination R2 = %0d", read_data_a);

        $finish;
    end

endmodule
