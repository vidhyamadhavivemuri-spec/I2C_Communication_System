
`timescale 1ns/1ps

module tb_i2c_scl_edges;

    reg clk = 0;
    reg reset = 1;
    reg enable = 0;

    wire scl;
    wire shift_tick;
    wire ack_sample;
    wire scl_rise_tick;
    wire scl_fall_tick;

    integer rise_count = 0;
    integer fall_count = 0;

    i2c_timing_gen dut (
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

    always @(posedge clk) begin
        #1;
        if (scl_rise_tick)
            rise_count = rise_count + 1;

        if (scl_fall_tick)
            fall_count = fall_count + 1;
    end

    initial begin
        repeat (2) @(posedge clk);
        #2 reset = 0;

        enable = 1;

        repeat (1100) @(posedge clk);
        #2;

        if (rise_count < 1 || fall_count < 1) begin
            $display("FAIL: Missing SCL edge pulses");
            $finish;
        end

        if (rise_count != fall_count) begin
            $display("FAIL: Unequal rise/fall counts");
            $finish;
        end

        $display("PASS: SCL rising-edge pulses = %0d", rise_count);
        $display("PASS: SCL falling-edge pulses = %0d", fall_count);
        $display("ALL SCL EDGE CHECKS PASSED");

        $finish;
    end

endmodule
