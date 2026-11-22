
`timescale 1ns/1ps

module tb_i2c_master_timing;

    reg clk, reset, start;
    reg address_ack, data_ack;
    reg shift_tick, ack_sample, scl_fall_tick;
    reg start_done, stop_done;

    wire start_enable, load_addr, shift_addr;
    wire load_data, shift_data, stop_enable;
    wire busy, done, error;

    integer addr_load_count, data_load_count;
    integer addr_shift_count, data_shift_count;

    i2c_master_ctrl uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .address_ack(address_ack),
        .data_ack(data_ack),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample),
        .scl_fall_tick(scl_fall_tick),
        .start_done(start_done),
        .stop_done(stop_done),
        .start_enable(start_enable),
        .load_addr(load_addr),
        .shift_addr(shift_addr),
        .load_data(load_data),
        .shift_data(shift_data),
        .stop_enable(stop_enable),
        .busy(busy),
        .done(done),
        .error(error)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (load_addr)
            addr_load_count = addr_load_count + 1;

        if (shift_addr)
            addr_shift_count = addr_shift_count + 1;

        if (load_data)
            data_load_count = data_load_count + 1;

        if (shift_data)
            data_shift_count = data_shift_count + 1;
    end

    task pulse_shift;
        begin
            @(negedge clk);
            shift_tick = 1;
            @(negedge clk);
            shift_tick = 0;
        end
    endtask

    task pulse_ack_sample;
        begin
            @(negedge clk);
            ack_sample = 1;
            @(negedge clk);
            ack_sample = 0;
        end
    endtask

    initial begin
        clk = 0;
        reset = 1;
        start = 0;

        address_ack = 0;
        data_ack = 0;
        shift_tick = 0;
        ack_sample = 0;
        scl_fall_tick = 0;
        start_done = 0;
        stop_done = 0;

        addr_load_count = 0;
        addr_shift_count = 0;
        data_load_count = 0;
        data_shift_count = 0;

        $display("----------------------------------------");
        $display("MASTER LOAD/SHIFT TIMING TEST");
        $display("----------------------------------------");

        repeat (2) @(negedge clk);
        reset = 0;

        // Start transaction
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        wait(start_enable);
        @(negedge clk);
        start_done = 1;
        @(negedge clk);
        start_done = 0;

        // Address load
        wait(load_addr);
        @(negedge clk);
        repeat (2) @(negedge clk);

        if (addr_load_count == 1)
            $display("PASS: Address loaded exactly once");
        else
            $fatal(1, "FAIL: Address load count = %0d", addr_load_count);

        // Address shifts
        repeat (8)
            pulse_shift();

        if (addr_shift_count == 8)
            $display("PASS: Exactly eight address shifts occurred");
        else
            $fatal(1, "FAIL: Address shift count = %0d", addr_shift_count);

        // Address ACK
        address_ack = 1;
        pulse_ack_sample();

        // Wait for falling edge before data transmission
        @(negedge clk);
        scl_fall_tick = 1;
        @(negedge clk);
        scl_fall_tick = 0;

        // Data load
        wait(load_data);
        @(negedge clk);
        repeat (2) @(negedge clk);

        if (data_load_count == 1)
            $display("PASS: Data loaded exactly once");
        else
            $fatal(1, "FAIL: Data load count = %0d", data_load_count);

        // Data shifts
        repeat (8)
            pulse_shift();

        if (data_shift_count == 8)
            $display("PASS: Exactly eight data shifts occurred");
        else
            $fatal(1, "FAIL: Data shift count = %0d", data_shift_count);

        // Data ACK
        data_ack = 1;
        pulse_ack_sample();

        // STOP
        wait(stop_enable);

        if (busy && !done)
            $display("PASS: Controller remains busy during STOP");
        else
            $fatal(1, "FAIL: Incorrect STOP state outputs");

        @(negedge clk);
        stop_done = 1;
        @(negedge clk);
        stop_done = 0;

        wait(done);

        if (!error && !busy)
            $display("PASS: Transaction completed without errors");
        else
            $fatal(1, "FAIL: Incorrect DONE state outputs");

        if (addr_load_count == 1 &&
            data_load_count == 1 &&
            addr_shift_count == 8 &&
            data_shift_count == 8)
            $display("PASS: All load and shift counts verified");

        $display("----------------------------------------");
        $display("ALL MASTER TIMING TESTS PASSED");
        $display("----------------------------------------");

        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
