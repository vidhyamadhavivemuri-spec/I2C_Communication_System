`timescale 1ns/1ps

module tb_i2c_slave_core;

    reg clk;
    reg reset;

    reg address_start;
    reg address_scl_rising;

    reg data_start;
    reg data_scl_rising;

    reg sda_in;

    reg address_ack_phase;
    reg data_ack_phase;

    wire [6:0] received_address;
    wire rw;
    wire address_valid;
    wire address_match;

    wire [7:0] received_data;
    wire data_valid;

    wire sda_low;

    integer i;
    reg [7:0] address_byte;
    reg [7:0] data_byte;

    i2c_slave_core uut (
        .clk(clk),
        .reset(reset),

        .address_start(address_start),
        .address_scl_rising(address_scl_rising),

        .data_start(data_start),
        .data_scl_rising(data_scl_rising),

        .sda_in(sda_in),

        .address_ack_phase(address_ack_phase),
        .data_ack_phase(data_ack_phase),

        .received_address(received_address),
        .rw(rw),
        .address_valid(address_valid),
        .address_match(address_match),

        .received_data(received_data),
        .data_valid(data_valid),

        .sda_low(sda_low)
    );

    always #5 clk = ~clk;

    task send_address_bit(input bit bit_value);
        begin
            @(negedge clk);
            sda_in = bit_value;
            address_scl_rising = 1;

            @(negedge clk);
            address_scl_rising = 0;
        end
    endtask

    task send_data_bit(input bit bit_value);
        begin
            @(negedge clk);
            sda_in = bit_value;
            data_scl_rising = 1;

            @(negedge clk);
            data_scl_rising = 0;
        end
    endtask

    initial begin

        clk = 0;
        reset = 1;

        address_start = 0;
        address_scl_rising = 0;

        data_start = 0;
        data_scl_rising = 0;

        sda_in = 1;

        address_ack_phase = 0;
        data_ack_phase = 0;

        address_byte = 8'hA0;
        data_byte = 8'hA5;

        $display("Starting Complete I2C Slave Integration Test");

        repeat (2) @(negedge clk);
        reset = 0;

        // --------------------------------
        // Receive address 0xA0
        // --------------------------------

        @(negedge clk);
        address_start = 1;

        @(negedge clk);
        address_start = 0;

        for (i = 7; i >= 0; i = i - 1)
            send_address_bit(address_byte[i]);

        @(negedge clk);

        if (address_valid && address_match &&
            received_address == 7'h50 && rw == 0)
            $display("PASS: Slave received correct address 0x50");
        else
            $display("FAIL: Slave address reception");

        // Address ACK phase
        address_ack_phase = 1;
        #10;

        if (sda_low)
            $display("PASS: Slave generated address ACK");
        else
            $display("FAIL: Address ACK missing");

        address_ack_phase = 0;
        #10;

        if (!sda_low)
            $display("PASS: SDA released after address ACK");
        else
            $display("FAIL: SDA not released");

        // --------------------------------
        // Receive data 0xA5
        // --------------------------------

        @(negedge clk);
        data_start = 1;

        @(negedge clk);
        data_start = 0;

        for (i = 7; i >= 0; i = i - 1)
            send_data_bit(data_byte[i]);

        @(negedge clk);

        if (data_valid && received_data == 8'hA5)
            $display("PASS: Slave received data 0xA5");
        else
            $display("FAIL: Slave data reception");

        // Data ACK phase
        data_ack_phase = 1;
        #10;

        if (sda_low)
            $display("PASS: Slave generated data ACK");
        else
            $display("FAIL: Data ACK missing");

        data_ack_phase = 0;
        #10;

        if (!sda_low)
            $display("PASS: SDA released after data ACK");
        else
            $display("FAIL: SDA not released");

        $display("Complete I2C Slave Integration Test Finished");

        $finish;

    end

endmodule
