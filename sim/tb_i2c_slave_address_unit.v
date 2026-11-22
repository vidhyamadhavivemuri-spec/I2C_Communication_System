`timescale 1ns/1ps

module tb_i2c_slave_address_unit;

    reg clk;
    reg reset;
    reg start;
    reg scl_rising;
    reg sda_in;
    reg ack_phase;

    wire [6:0] received_address;
    wire rw;
    wire address_valid;
    wire address_match;
    wire sda_low;

    i2c_slave_address_unit uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .scl_rising(scl_rising),
        .sda_in(sda_in),
        .ack_phase(ack_phase),
        .received_address(received_address),
        .rw(rw),
        .address_valid(address_valid),
        .address_match(address_match),
        .sda_low(sda_low)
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

    task send_address(input [7:0] address_byte);
        integer i;
        begin
            @(negedge clk);
            start = 1;

            @(negedge clk);
            start = 0;

            for (i = 7; i >= 0; i = i - 1)
                send_bit(address_byte[i]);

            @(negedge clk);
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;
        start = 0;
        scl_rising = 0;
        sda_in = 1;
        ack_phase = 0;

        $display("Starting I2C Slave Integration Test");

        repeat (2) @(negedge clk);
        reset = 0;

        // Test 1: Correct address 0x50, write
        send_address(8'hA0);

        if (address_valid && address_match)
            $display("PASS: Correct address detected");
        else
            $display("FAIL: Address match failed");

        ack_phase = 1;
        #10;

        if (sda_low)
            $display("PASS: ACK generated during ninth clock");
        else
            $display("FAIL: ACK not generated");

        ack_phase = 0;
        #10;

        if (!sda_low)
            $display("PASS: SDA released outside ACK phase");
        else
            $display("FAIL: SDA not released");

        // Test 2: Wrong address 0x45
        send_address(8'h8A);

        if (address_valid && !address_match)
            $display("PASS: Wrong address detected");
        else
            $display("FAIL: Wrong address comparison");

        ack_phase = 1;
        #10;

        if (!sda_low)
            $display("PASS: NACK generated for wrong address");
        else
            $display("FAIL: Unexpected ACK");

        $display("Integration tests completed.");

        $finish;
    end

endmodule
