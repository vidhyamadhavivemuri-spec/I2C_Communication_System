
`timescale 1ns/1ps

module tb_i2c_timing_detail;

    reg clk;
    reg reset;
    reg enable;

    wire scl;
    wire shift_tick;
    wire ack_sample;

    time last_scl_rise;
    time last_scl_fall;
    time high_duration;
    time low_duration;

    integer shift_count;
    integer ack_count;
    integer errors;

    i2c_timing_gen #(
        .CLK_FREQ(50000000),
        .I2C_FREQ(100000)
    ) dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .scl(scl),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample)
    );

    always #10 clk = ~clk;

    // Measure SCL HIGH duration.
    always @(posedge scl) begin
        if (last_scl_fall != 0) begin
            low_duration = $time - last_scl_fall;

            if (low_duration == 5000)
                $display("PASS: SCL LOW duration = 5000 ns");
            else begin
                $display("FAIL: SCL LOW duration = %0t ns",
                         low_duration);
                errors = errors + 1;
            end
        end

        last_scl_rise = $time;
    end

    // Measure SCL LOW duration.
    always @(negedge scl) begin
        if (last_scl_rise != 0) begin
            high_duration = $time - last_scl_rise;

            if (high_duration == 5000)
                $display("PASS: SCL HIGH duration = 5000 ns");
            else begin
                $display("FAIL: SCL HIGH duration = %0t ns",
                         high_duration);
                errors = errors + 1;
            end
        end

        last_scl_fall = $time;
    end

    // Check timing pulses.
    always @(posedge clk) begin
        if (shift_tick) begin
    shift_count = shift_count + 1;

    if (scl !== 1'b0) begin
        $display("FAIL: shift_tick not sampled at SCL LOW");
        errors = errors + 1;
    end
    else begin
        $display("PASS: shift_tick aligned with SCL LOW");
    end
end
        if (ack_sample) begin
            ack_count = ack_count + 1;

            if (scl !== 1'b1) begin
                $display("FAIL: ACK sample occurred while SCL LOW");
                errors = errors + 1;
            end
        end
    end

    initial begin
        clk = 0;
        reset = 1;
        enable = 0;

        last_scl_rise = 0;
        last_scl_fall = 0;
        high_duration = 0;
        low_duration = 0;

        shift_count = 0;
        ack_count = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        reset = 0;
        enable = 1;

        // Observe several complete SCL cycles.
        #65000;

        if (shift_count > 0)
            $display("PASS: Shift pulses detected");
        else begin
            $display("FAIL: No shift pulses");
            errors = errors + 1;
        end

        if (ack_count > 0)
            $display("PASS: ACK sample pulses detected");
        else begin
            $display("FAIL: No ACK sample pulses");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL TIMING CHECKS PASSED");
        else
            $display("TIMING ERRORS: %0d", errors);

        $finish;
    end

endmodule
