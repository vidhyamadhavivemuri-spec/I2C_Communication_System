
`timescale 1ns/1ps

module tb_i2c_master_nack;

    reg clk, reset, start;
    reg address_ack, data_ack;
    reg shift_tick, ack_sample, scl_fall_tick;
    reg start_done, stop_done;

    wire start_enable, load_addr, shift_addr;
    wire load_data, shift_data, stop_enable;
    wire busy, done, error;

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

    task reset_controller;
        begin
            reset = 1;
            start = 0;
            address_ack = 0;
            data_ack = 0;
            shift_tick = 0;
            ack_sample = 0;
            scl_fall_tick = 0;
            start_done = 0;
            stop_done = 0;

            repeat (2) @(negedge clk);
            reset = 0;
        end
    endtask

    task complete_start;
        begin
            wait(start_enable);
            @(negedge clk);
            start_done = 1;
            @(negedge clk);
            start_done = 0;
        end
    endtask

    task send_address;
        begin
            wait(load_addr);
            repeat (2) @(negedge clk);

            for (i = 0; i < 8; i = i + 1) begin
                shift_tick = 1;
                @(negedge clk);
                shift_tick = 0;
                @(negedge clk);
            end
        end
    endtask

    task send_data;
        begin
            wait(load_data);
            repeat (2) @(negedge clk);

            for (i = 0; i < 8; i = i + 1) begin
                shift_tick = 1;
                @(negedge clk);
                shift_tick = 0;
                @(negedge clk);
            end
        end
    endtask

    task sample_ack;
        begin
            @(negedge clk);
            ack_sample = 1;
            @(negedge clk);
            ack_sample = 0;
        end
    endtask

    task tick_scl_fall;
        begin
            @(negedge clk);
            scl_fall_tick = 1;
            @(negedge clk);
            scl_fall_tick = 0;
        end
    endtask

    task complete_stop;
        begin
            wait(stop_enable);
            repeat (2) @(negedge clk);

            if (!done)
                $display("PASS: Controller waits for STOP completion");

            stop_done = 1;
            @(negedge clk);
            stop_done = 0;

            wait(done);
        end
    endtask

    initial begin
        clk = 0;

        $display("--------------------------------");
        $display("I2C MASTER NACK TESTS");
        $display("--------------------------------");

        // TEST 1: ADDRESS NACK
        reset_controller();

        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        complete_start();
        send_address();

        address_ack = 0;
        sample_ack();

        wait(stop_enable);

        if (error && !load_data)
            $display("PASS: Address NACK detected; data transmission skipped");
        else
            $fatal(1, "FAIL: Address NACK handling");

        complete_stop();

        if (done && error)
            $display("PASS: Address NACK error retained through DONE");
        else
            $fatal(1, "FAIL: Address NACK DONE state");

        // TEST 2: DATA NACK
        reset_controller();

        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        complete_start();
        send_address();

        address_ack = 1;
        sample_ack();

        // Controller waits for the SCL falling-edge event.
        tick_scl_fall();

        send_data();

        data_ack = 0;
        sample_ack();

        wait(stop_enable);

        if (error)
            $display("PASS: Data NACK detected; STOP initiated");
        else
            $fatal(1, "FAIL: Data NACK handling");

        complete_stop();

        if (done && error)
            $display("PASS: Data NACK error retained through DONE");
        else
            $fatal(1, "FAIL: Data NACK DONE state");

        $display("--------------------------------");
        $display("ALL NACK TESTS PASSED");
        $display("--------------------------------");

        $finish;
    end

    initial begin
        #20000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
