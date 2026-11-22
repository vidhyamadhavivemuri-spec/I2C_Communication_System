
`timescale 1ns/1ps

module tb_i2c_timing_gen;

    reg clk;
    reg reset;
    reg enable;

    wire scl;
    wire shift_tick;
    wire ack_sample;
    wire scl_rise_tick;
    wire scl_fall_tick;

    integer rising_edges;
    integer falling_edges;
    integer shift_count;
    integer ack_count;

    time first_valid_rise;
    time second_valid_rise;

    i2c_timing_gen #(
        .CLK_FREQ(50000000),
        .I2C_FREQ(100000)
    ) dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .scl(scl),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample),
        .scl_rise_tick(scl_rise_tick),
        .scl_fall_tick(scl_fall_tick)
    );

    always #10 clk = ~clk;

    always @(posedge scl) begin
        rising_edges = rising_edges + 1;

        // Ignore the initial reset transition.
        if (rising_edges == 2)
            first_valid_rise = $time;

        if (rising_edges == 3)
            second_valid_rise = $time;
    end

    always @(negedge scl) begin
        falling_edges = falling_edges + 1;
    end

    always @(posedge clk) begin
        if (shift_tick)
            shift_count = shift_count + 1;

        if (ack_sample) begin
            ack_count = ack_count + 1;

            if (!scl)
                $fatal(1, "FAIL: ACK sample occurred while SCL LOW");
        end
    end

    initial begin
        clk = 0;
        reset = 1;
        enable = 0;

        rising_edges = 0;
        falling_edges = 0;
        shift_count = 0;
        ack_count = 0;

        first_valid_rise = 0;
        second_valid_rise = 0;

        $display("----------------------------------------");
        $display("I2C TIMING GENERATOR TEST");
        $display("----------------------------------------");

        repeat (3) @(negedge clk);
        reset = 0;
        enable = 1;

        // Wait for three rising edges, including the
        // initial reset transition.
        wait(rising_edges == 3);

        // Allow registered counters to settle.
        #1;

        if ((second_valid_rise - first_valid_rise) == 10000)
            $display("PASS: SCL frequency is 100 kHz");
        else
            $fatal(1, "FAIL: SCL rising-edge period = %0t ns",
                   second_valid_rise - first_valid_rise);

        if (falling_edges >= 2)
            $display("PASS: SCL falling edges detected");
        else
            $fatal(1, "FAIL: Insufficient SCL falling edges");

        if (shift_count >= 1)
            $display("PASS: Shift pulses generated");
        else
            $fatal(1, "FAIL: No shift pulses");

        if (ack_count >= 1)
            $display("PASS: ACK sample pulses generated");
        else
            $fatal(1, "FAIL: No ACK sample pulses");

        $display("----------------------------------------");
        $display("ALL TIMING GENERATOR TESTS PASSED");
        $display("----------------------------------------");

        $finish;
    end

    initial begin
        #250000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
