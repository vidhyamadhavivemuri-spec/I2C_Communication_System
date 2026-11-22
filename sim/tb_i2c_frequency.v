
`timescale 1ns/1ps

module tb_i2c_frequency;

    reg clk = 0;
    reg enable = 0;

    wire scl;
    wire shift_tick;
    wire ack_sample;
    wire scl_rise_tick;
    wire scl_fall_tick;

    realtime rise_time;
    realtime fall_time;
    realtime period;
    realtime high_time;
    realtime low_time;

    integer measurements = 0;

    i2c_timing_gen #(
        .CLK_FREQ(50000000),
        .I2C_FREQ(100000)
    ) dut (
        .clk(clk),
        .reset(1'b0),
        .enable(enable),
        .scl(scl),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample),
        .scl_rise_tick(scl_rise_tick),
        .scl_fall_tick(scl_fall_tick)
    );

    always #10 clk = ~clk;

    initial begin
        enable = 0;
        #100;
        enable = 1;

        @(posedge scl);
        rise_time = $realtime;

        @(negedge scl);
        fall_time = $realtime;
        high_time = fall_time - rise_time;

        @(posedge scl);
        rise_time = $realtime;
        period = rise_time - (fall_time - high_time);
        low_time = rise_time - fall_time;

        $display("SCL HIGH duration = %0.3f us", high_time / 1000.0);
        $display("SCL LOW duration  = %0.3f us", low_time / 1000.0);
        $display("SCL period        = %0.3f us", period / 1000.0);

        if (high_time != 5000.0)
            $fatal(1, "FAIL: Incorrect SCL HIGH duration");

        if (low_time != 5000.0)
            $fatal(1, "FAIL: Incorrect SCL LOW duration");

        if (period != 10000.0)
            $fatal(1, "FAIL: Incorrect SCL period");

        $display("------------------------------------");
        $display("PASS: SCL frequency is 100 kHz");
        $display("ALL FREQUENCY TESTS PASSED!");
        $display("------------------------------------");

        $finish;
    end

    initial begin
        #100000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
