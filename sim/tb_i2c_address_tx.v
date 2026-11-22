`timescale 1ns/1ps

module tb_i2c_address_tx;

    reg clk;
    reg reset;
    reg load;
    reg shift_en;

    reg [6:0] slave_address;
    reg rw;

    wire sda_low;
    wire busy;
    wire done;

    reg [7:0] expected_byte;
    integer i;

    i2c_address_tx dut (
        .clk(clk),
        .reset(reset),
        .load(load),
        .shift_en(shift_en),
        .slave_address(slave_address),
        .rw(rw),
        .sda_low(sda_low),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        load = 0;
        shift_en = 0;

        slave_address = 7'h50;
        rw = 1'b0;
        expected_byte = 8'hA0;

        #12;
        reset = 0;

        // Load address and R/W bit
        @(negedge clk);
        load = 1;

        @(negedge clk);
        load = 0;

        if (busy !== 1'b1)
            $fatal(1, "FAIL: Transmitter did not start");

        $display("PASS: Address byte loaded");

        // Verify transmission MSB first
        for (i = 0; i < 8; i = i + 1) begin

            if (sda_low !== ~expected_byte[7-i])
                $fatal(1, "FAIL: Incorrect bit at position %0d", i);

            $display("PASS: Address bit %0d = %b",
                     i, expected_byte[7-i]);

            shift_en = 1;
            @(negedge clk);
            shift_en = 0;

        end

        #1;

        if (busy !== 1'b0)
            $fatal(1, "FAIL: Busy should be LOW");

        if (done !== 1'b1)
            $fatal(1, "FAIL: Done was not asserted");

        if (sda_low !== 1'b0)
            $fatal(1, "FAIL: SDA should be released");

        $display("PASS: All 8 address bits transmitted");
        $display("PASS: Transmitter completed successfully");

        $finish;

    end

endmodule
