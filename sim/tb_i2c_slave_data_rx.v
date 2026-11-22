`timescale 1ns/1ps

module tb_i2c_slave_data_rx;

    reg clk;
    reg reset;
    reg data_start;
    reg scl_rising;
    reg sda_in;

    wire [7:0] received_data;
    wire data_valid;

    i2c_slave_data_rx uut (
        .clk(clk),
        .reset(reset),
        .data_start(data_start),
        .scl_rising(scl_rising),
        .sda_in(sda_in),
        .received_data(received_data),
        .data_valid(data_valid)
    );

    always #5 clk = ~clk;

    task send_bit(input bit bit_value);
        begin
            @(negedge clk);
            sda_in = bit_value;
            scl_rising = 1;

            @(negedge clk);
            scl_rising = 0;
        end
    endtask

    integer i;
    reg [7:0] test_data;

    initial begin

        clk = 0;
        reset = 1;
        data_start = 0;
        scl_rising = 0;
        sda_in = 1;
        test_data = 8'hA5;

        $display("Starting I2C Slave Data Receiver Test");

        repeat (2) @(negedge clk);
        reset = 0;

        // Start receiving data
        data_start = 1;
        @(negedge clk);
        data_start = 0;

        // Send 8 bits, MSB first
        for (i = 7; i >= 0; i = i - 1)
            send_bit(test_data[i]);

        @(negedge clk);

        if (data_valid)
            $display("PASS: Data reception completed");
        else
            $display("FAIL: Data not valid");

        if (received_data == 8'hA5)
            $display("PASS: Correct data received");
        else
            $display("FAIL: Incorrect data received");

        $display("Received data = %h", received_data);

        $display("Data receiver tests completed.");

        $finish;

    end

endmodule
