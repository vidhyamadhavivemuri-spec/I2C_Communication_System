
`timescale 1ns/1ps

module tb_i2c_master_ctrl;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;

    reg address_ack = 0;
    reg data_ack = 0;
    reg shift_tick = 0;
    reg ack_sample = 0;
    reg scl_fall_tick = 0;

    reg start_done = 0;
    reg stop_done = 0;

    wire start_enable;
    wire load_addr;
    wire shift_addr;
    wire load_data;
    wire shift_data;
    wire stop_enable;

    wire busy;
    wire done;
    wire error;

    integer i;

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

    task pulse_shift;
        begin
            @(negedge clk);
            shift_tick = 1;
            @(negedge clk);
            shift_tick = 0;
        end
    endtask

    initial begin
        $dumpfile("sim/tb_i2c_master_ctrl.vcd");
        $dumpvars(0, tb_i2c_master_ctrl);

        $display("--------------------------------");
        $display("I2C MASTER CONTROLLER TEST");
        $display("--------------------------------");

        repeat (2) @(negedge clk);
        reset = 0;

        // Start transaction
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        #1;
        if (start_enable && busy)
            $display("PASS: START state");
        else
            $fatal(1, "FAIL: START state");

        // Complete START condition
        @(negedge clk);
        start_done = 1;
        @(negedge clk);
        start_done = 0;

        #1;
        if (load_addr)
            $display("PASS: Address load");
        else
            $fatal(1, "FAIL: Address load");

        // Send eight address bits
        @(negedge clk);
        for (i = 0; i < 8; i = i + 1)
            pulse_shift();

        // Address ACK
        @(negedge clk);
        address_ack = 1;
        ack_sample = 1;
        @(negedge clk);
        ack_sample = 0;
        address_ack = 0;

        // Wait for SCL falling edge
        @(negedge clk);
        scl_fall_tick = 1;
        @(negedge clk);
        scl_fall_tick = 0;

        #1;
        if (load_data)
            $display("PASS: Data load");
        else
            $fatal(1, "FAIL: Data load");

        // Send eight data bits
        @(negedge clk);
        for (i = 0; i < 8; i = i + 1)
            pulse_shift();

        // Data ACK
        @(negedge clk);
        data_ack = 1;
        ack_sample = 1;
        @(negedge clk);
        ack_sample = 0;
        data_ack = 0;

        #1;
        if (stop_enable)
            $display("PASS: STOP state");
        else
            $fatal(1, "FAIL: STOP state");

        // Complete STOP
        @(negedge clk);
        stop_done = 1;
        @(negedge clk);
        stop_done = 0;

        #1;
        if (done && !busy && !error)
            $display("PASS: DONE state");
        else
            $fatal(1, "FAIL: DONE state or unexpected error");

        $display("--------------------------------");
        $display("ALL MASTER CONTROLLER TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
