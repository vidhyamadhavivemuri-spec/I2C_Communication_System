`timescale 1ns/1ps

module tb_i2c_slave_address_rx;

    reg clk;
    reg reset;
    reg start;
    reg scl_rising;
    reg sda_in;

    wire [6:0] received_address;
    wire rw;
    wire address_valid;

    i2c_slave_address_rx uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .scl_rising(scl_rising),
        .sda_in(sda_in),
        .received_address(received_address),
        .rw(rw),
        .address_valid(address_valid)
    );

    always #5 clk = ~clk;

    task send_bit(input bit_value);
        begin
            @(negedge clk);
            sda_in = bit_value;
            scl_rising = 1;

            @(negedge clk);
            scl_rising = 0;
        end
    endtask

    integer i;
    reg [7:0] test_address;

    initial begin

        clk = 0;
        reset = 1;
        start = 0;
        scl_rising = 0;
        sda_in = 1;
        test_address = 8'hA0;

        $display("Starting I2C Slave Address Receiver Test");

        repeat (2) @(negedge clk);
        reset = 0;

        // Generate START condition
        start = 1;
        @(negedge clk);
        start = 0;

        // Send address 0xA0, MSB first
        for (i = 7; i >= 0; i = i - 1)
            send_bit(test_address[i]);

        @(negedge clk);

        if (address_valid)
            $display("PASS: Address reception completed");
        else
            $display("FAIL: Address not valid");

        if (received_address == 7'h50)
            $display("PASS: Correct slave address received");
        else
            $display("FAIL: Incorrect slave address");

        if (rw == 1'b0)
            $display("PASS: Write operation detected");
        else
            $display("FAIL: Incorrect R/W bit");

        $display("Received address = %h", received_address);
        $display("R/W bit = %b", rw);

        $display("Address receiver tests completed.");

        $finish;

    end

endmodule
