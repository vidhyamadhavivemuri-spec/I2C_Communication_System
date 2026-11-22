`timescale 1ns/1ps

module tb_i2c_slave_phase_ctrl;

    reg clk = 0;
    reg reset = 1;

    reg start_detected = 0;
    reg scl_rise_tick = 0;
    reg scl_fall_tick = 0;

    reg address_match = 1;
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
        $dumpfile("sim/i2c_slave_phase_ctrl.vcd");
        $dumpvars(0, tb_i2c_slave_phase_ctrl);

        // Reset
        repeat (3) @(negedge clk);
        reset = 0;

        // Generate START
        start_detected = 1;
        @(negedge clk);
        start_detected = 0;

        // Check address receiver start
        repeat (2) @(negedge clk);

        if (!address_scl_rising && address_count != 0)
            $display("Address reception started.");

        // Send eight address clock pulses
        for (i = 0; i < 8; i = i + 1)
            rise_tick();

        if (address_count != 8)
            $fatal(1, "FAIL: Expected 8 address samples, got %0d",
                   address_count);

        // ACK must not be active before the eighth falling edge
        if (address_ack_phase)
            $fatal(1, "FAIL: Address ACK activated too early");

        fall_tick();

        if (!address_ack_phase)
            $fatal(1, "FAIL: Address ACK phase did not activate");

        $display("PASS: Address ACK phase activated on ninth clock.");

        // Complete address ACK clock
        fall_tick();

        if (address_ack_phase)
            $fatal(1, "FAIL: Address ACK phase did not finish");

        // Data reception should now be enabled
        repeat (2) @(negedge clk);

        for (i = 0; i < 8; i = i + 1)
            rise_tick();

        if (data_count != 8)
            $fatal(1, "FAIL: Expected 8 data samples, got %0d",
                   data_count);

        fall_tick();

        if (!data_ack_phase)
            $fatal(1, "FAIL: Data ACK phase did not activate");

        $display("PASS: Data ACK phase activated on ninth clock.");

        // Complete data ACK clock
        fall_tick();

        if (data_ack_phase)
            $fatal(1, "FAIL: Data ACK phase did not finish");

        $display("--------------------------------");
        $display("Address samples: %0d", address_count);
        $display("Data samples:    %0d", data_count);
        $display("ALL PHASE TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

endmodule
