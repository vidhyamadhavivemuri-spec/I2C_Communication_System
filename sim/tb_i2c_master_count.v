
`timescale 1ns/1ps

module tb_i2c_master_count;

    reg clk, reset, start;
    reg address_ack, data_ack;
    reg shift_tick, ack_sample;
    reg scl_fall_tick;
    reg start_done, stop_done;

    wire start_enable, load_addr, shift_addr;
    wire load_data, shift_data, stop_enable;
    wire busy, done, error;

    integer addr_shifts, data_shifts;
    integer i;
    task tick_scl_fall;
    begin
        @(negedge clk);
        scl_fall_tick = 1'b1;

        @(negedge clk);
        scl_fall_tick = 1'b0;
    end
endtask
    i2c_master_ctrl dut (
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

    task tick_address;
        begin
            @(negedge clk);
            shift_tick = 1;
            #1;
            if (shift_addr)
                addr_shifts = addr_shifts + 1;
            @(posedge clk);
            @(negedge clk);
            shift_tick = 0;
        end
    endtask

    task tick_data;
        begin
            @(negedge clk);
            shift_tick = 1;
            #1;
            if (shift_data)
                data_shifts = data_shifts + 1;
            @(posedge clk);
            @(negedge clk);
            shift_tick = 0;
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

    initial begin
        clk = 0;
        reset = 1;
        start = 0;
        address_ack = 1;
        data_ack = 1;
        shift_tick = 0;
        ack_sample = 0;
        start_done = 0;
        stop_done = 0;
        addr_shifts = 0;
        data_shifts = 0;
        scl_fall_tick = 0;
        repeat (2) @(negedge clk);
        reset = 0;

        // Request transaction
        @(negedge clk);
        start = 1;
        @(negedge clk);
        start = 0;

        // Verify START waiting
        wait(start_enable);
        $display("PASS: START state entered");

        repeat (3) @(negedge clk);

        if (start_enable && !load_addr)
            $display("PASS: Controller waits for START completion");
        else begin
            $display("FAIL: START wait incorrect");
            $finish;
        end

        // Complete START
        start_done = 1;
        @(negedge clk);
        start_done = 0;

        wait(load_addr);
        $display("PASS: Address transmission begins after START");

        @(negedge clk);

        // Send eight address bits
        for (i = 0; i < 8; i = i + 1)
            tick_address();

        if (addr_shifts == 8)
            $display("PASS: Exactly 8 address shifts");
        else begin
            $display("FAIL: Address shifts = %0d", addr_shifts);
            $finish;
        end

        repeat (2) @(negedge clk);

        if (!load_data)
            $display("PASS: Controller waits for address ACK");
        else begin
            $display("FAIL: Unexpected data load");
            $finish;
        end

       // Address ACK
       sample_ack();

        // Wait for SCL falling edge before loading data
        tick_scl_fall();

        wait(load_data);
        $display("PASS: Address ACK accepted");

        @(negedge clk);

        // Send eight data bits
        for (i = 0; i < 8; i = i + 1)
            tick_data();

        if (data_shifts == 8)
            $display("PASS: Exactly 8 data shifts");
        else begin
            $display("FAIL: Data shifts = %0d", data_shifts);
            $finish;
        end

        repeat (2) @(negedge clk);

        if (!stop_enable)
            $display("PASS: Controller waits for data ACK");
        else begin
            $display("FAIL: Unexpected STOP before ACK");
            $finish;
        end

        // Data ACK
        sample_ack();

        wait(stop_enable);
        $display("PASS: STOP state entered");

        // Verify STOP waiting
        repeat (3) @(negedge clk);

        if (stop_enable && !done)
            $display("PASS: Controller waits for STOP completion");
        else begin
            $display("FAIL: STOP wait incorrect");
            $finish;
        end

        // Complete STOP
        stop_done = 1;
        @(negedge clk);
        stop_done = 0;

        wait(done);

        if (!error)
            $display("PASS: Transaction completed without error");
        else begin
            $display("FAIL: Unexpected error flag");
            $finish;
        end

        $display("ALL MASTER CONTROLLER CHECKS PASSED");
        $finish;
    end

    initial begin
        #10000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule
