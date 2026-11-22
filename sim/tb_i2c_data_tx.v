`timescale 1ns/1ps

module tb_i2c_data_tx;

    reg clk;
    reg reset;
    reg load;
    reg shift_en;
    reg [7:0] data_in;

    wire sda_low;
    wire busy;
    wire done;

    reg [7:0] captured_data;
    integer i;

    i2c_data_tx uut (
        .clk(clk),
        .reset(reset),
        .load(load),
        .shift_en(shift_en),
        .data_in(data_in),
        .sda_low(sda_low),
        .busy(busy),
        .done(done)
    );

    always #5 clk = ~clk;

    initial begin

        clk = 0;
        reset = 1;
        load = 0;
        shift_en = 0;
        data_in = 8'hA5;
        captured_data = 8'b0;

        $display("Starting I2C Master Data Transmitter Test");

        repeat (2) @(negedge clk);
        reset = 0;

        // Load data byte
        @(negedge clk);
        load = 1;

        @(negedge clk);
        load = 0;

        if (busy)
            $display("PASS: Data transmitter started");
        else
            $display("FAIL: Transmitter did not start");

        // Transmit eight bits, MSB first
        for (i = 7; i >= 0; i = i - 1) begin

            if (sda_low)
                captured_data[i] = 1'b0;
            else
                captured_data[i] = 1'b1;

            shift_en = 1;

            @(negedge clk);
            shift_en = 0;

            if (i > 0)
                @(negedge clk);

        end

        if (captured_data == 8'hA5)
            $display("PASS: Correct data byte transmitted");
        else
            $display("FAIL: Incorrect transmitted data");

        if (done && !busy)
            $display("PASS: Data transmission completed");
        else
            $display("FAIL: Completion signal incorrect");

        $display("Captured data = %h", captured_data);

        $display("Master data transmitter tests completed.");

        $finish;

    end

endmodule
