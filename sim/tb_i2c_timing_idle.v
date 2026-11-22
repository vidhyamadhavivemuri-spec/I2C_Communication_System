
`timescale 1ns/1ps

module tb_i2c_timing_idle;

    reg clk;
    reg reset;
    reg enable;

    wire scl;
    wire shift_tick;
    wire ack_sample;

    integer shift_count;
    integer falling_count;
    integer errors;

    i2c_timing_gen dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .scl(scl),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample)
    );

    always #10 clk = ~clk;

    always @(negedge scl)
        falling_count = falling_count + 1;

    always @(posedge clk) begin
        if (shift_tick)
            shift_count = shift_count + 1;
    end

    initial begin
        clk = 0;
        reset = 1;
        enable = 0;

        shift_count = 0;
        falling_count = 0;
        errors = 0;

        repeat (3) @(negedge clk);
        reset = 0;

        repeat (2) @(negedge clk);
        #1;

        if (scl == 1'b1)
            $display("PASS: SCL HIGH while disabled");
        else begin
            $display("FAIL: SCL not HIGH while disabled");
            errors = errors + 1;
        end

        enable = 1;

        // Observe the first SCL falling edge.
        wait(falling_count == 1);
        repeat (2) @(posedge clk);
        #1;

        if (shift_count == 0)
            $display("PASS: No shift pulse on first falling edge");
        else begin
            $display("FAIL: Unexpected first shift pulse");
            errors = errors + 1;
        end

        // Observe the next falling edge.
        wait(falling_count == 2);
        repeat (2) @(posedge clk);
        #1;

        if (shift_count == 1)
            $display("PASS: Shift pulse generated on subsequent falling edge");
        else begin
            $display("FAIL: Expected one shift pulse, got %0d",
                     shift_count);
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL IDLE AND FIRST-PULSE CHECKS PASSED");
        else
            $display("TOTAL ERRORS: %0d", errors);

        $finish;
    end

    initial begin
        #50000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
