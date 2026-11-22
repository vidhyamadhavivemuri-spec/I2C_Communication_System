
`timescale 1ns/1ps

module tb_i2c_start;

    reg clk = 0;
    reg reset = 1;
    reg start_request = 0;
    reg scl = 1;
    reg scl_fall_tick = 0;

    wire sda_low;
    wire start_done;
    wire busy;

    i2c_start dut (
        .clk(clk),
        .reset(reset),
        .start_request(start_request),
        .scl(scl),
        .scl_fall_tick(scl_fall_tick),
        .sda_low(sda_low),
        .start_done(start_done),
        .busy(busy)
    );

    always #5 clk = ~clk;

    initial begin
        // Reset
        repeat (2) @(negedge clk);
        reset = 0;

        // Request START while SCL is HIGH
        @(negedge clk);
        start_request = 1;

        @(negedge clk);
        start_request = 0;

        if (!sda_low || !busy) begin
            $display("FAIL: START condition not generated");
            $finish;
        end

        $display("PASS: SDA pulled LOW while SCL HIGH");

        // Hold SDA LOW until SCL falling edge
        repeat (3) begin
            @(negedge clk);
            if (!sda_low) begin
                $display("FAIL: SDA released before SCL falling edge");
                $finish;
            end
        end

        $display("PASS: SDA held LOW before SCL falling edge");

        // Generate SCL falling edge event
        scl = 0;
        scl_fall_tick = 1;

        @(negedge clk);
        scl_fall_tick = 0;

        if (!sda_low || !start_done || busy) begin
            $display("FAIL: START completion incorrect");
            $finish;
        end

        $display("PASS: START completed after SCL falling edge");
        $display("ALL START CHECKS PASSED");

        $finish;
    end

endmodule
