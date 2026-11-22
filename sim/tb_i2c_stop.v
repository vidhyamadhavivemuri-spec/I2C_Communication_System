
`timescale 1ns/1ps

module tb_i2c_stop;

    reg clk = 0;
    reg reset = 1;
    reg stop_request = 0;
    reg scl = 0;
    reg scl_rise_tick = 0;

    wire sda_release;
    wire stop_done;
    wire busy;

    i2c_stop dut (
        .clk(clk),
        .reset(reset),
        .stop_request(stop_request),
        .scl(scl),
        .scl_rise_tick(scl_rise_tick),
        .sda_release(sda_release),
        .stop_done(stop_done),
        .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin
        // Reset
        repeat (2) @(negedge clk);
        reset = 0;

        // Request STOP while SCL is LOW
        @(negedge clk);
        stop_request = 1;

        @(negedge clk);
        stop_request = 0;

        if (sda_release || !busy) begin
            $display("FAIL: SDA was released before SCL rising edge");
            $finish;
        end

        $display("PASS: SDA held LOW while SCL LOW");

        // Keep SDA LOW while waiting
        repeat (3) begin
            @(negedge clk);
            if (sda_release) begin
                $display("FAIL: SDA released too early");
                $finish;
            end
        end

        // Generate SCL rising edge event
        scl = 1;
        scl_rise_tick = 1;
        @(negedge clk);
        scl_rise_tick = 0;

        // Allow one more clock cycle for RELEASE_SDA state
        @(negedge clk);

        if (!sda_release || !stop_done || busy) begin
                   $display("FAIL: STOP completion incorrect");
            $finish;
        end

        $display("PASS: SDA released after SCL rising edge");
        $display("ALL STOP CHECKS PASSED");

        $finish;
    end

endmodule
