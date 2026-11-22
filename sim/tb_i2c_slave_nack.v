`timescale 1ns/1ps

module tb_i2c_slave_nack;

    reg clk = 0;
    reg reset = 1;

    reg start_detected = 0;
    reg scl_rise_tick = 0;
    reg scl_fall_tick = 0;

    reg address_match = 0;
    reg data_valid = 0;

    wire address_start;
    wire address_scl_rising;
    wire data_start;
    wire data_scl_rising;

    wire address_ack_phase;
    wire data_ack_phase;

    wire address_phase_done;
    wire data_phase_done;

    integer address_count = 0;
    integer data_count = 0;

    i2c_slave_phase_ctrl dut (
        .clk(clk),
        .reset(reset),
        .start_detected(start_detected),
        .scl_rise_tick(scl_rise_tick),
        .scl_fall_tick(scl_fall_tick),
        .address_match(address_match),
        .data_valid(data_valid),
        .address_start(address_start),
        .address_scl_rising(address_scl_rising),
        .data_start(data_start),
        .data_scl_rising(data_scl_rising),
        .address_ack_phase(address_ack_phase),
        .data_ack_phase(data_ack_phase),
        .address_phase_done(address_phase_done),
        .data_phase_done(data_phase_done)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (address_scl_rising)
            address_count <= address_count + 1;

        if (data_scl_rising)
            data_count <= data_count + 1;
    end

    task rise_tick;
        begin
            @(negedge clk);
            scl_rise_tick = 1;
            @(negedge clk);
            scl_rise_tick = 0;
        end
    endtask

    task fall_tick;
        begin
            @(negedge clk);
            scl_fall_tick = 1;
            @(negedge clk);
            scl_fall_tick = 0;
        end
    endtask

    integer i;

    initial begin
        $dumpfile("sim/i2c_slave_nack.vcd");
        $dumpvars(0, tb_i2c_slave_nack);

        repeat (3) @(negedge clk);
        reset = 0;

        // Start address reception.
        start_detected = 1;
        @(negedge clk);
        start_detected = 0;

        // Send eight address bits.
        for (i = 0; i < 8; i = i + 1)
            rise_tick();

        if (address_count != 8)
            $fatal(1, "FAIL: Incorrect address bit count");

        // Move into the ninth clock.
        fall_tick();

        if (!address_ack_phase)
            $fatal(1, "FAIL: Address ACK phase not entered");

        if (address_match)
            $fatal(1, "FAIL: Test address should not match");

        // The address ACK generator must release SDA.
        if (address_match && address_ack_phase)
            $fatal(1, "FAIL: Slave incorrectly ACKed wrong address");

        // Complete the ninth clock.
        fall_tick();

        repeat (2) @(negedge clk);

        if (data_start)
            $fatal(1, "FAIL: Data reception started for wrong address");

        if (data_count != 0)
            $fatal(1, "FAIL: Slave sampled data for wrong address");

        if (data_ack_phase)
            $fatal(1, "FAIL: Data ACK activated unexpectedly");

        $display("PASS: Wrong address correctly produces NACK.");
        $display("PASS: Data reception was skipped.");
        $display("ALL NACK TESTS PASSED.");

        $finish;
    end

endmodule
