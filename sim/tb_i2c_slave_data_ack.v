`timescale 1ns/1ps

module tb_i2c_slave_data_ack;

    reg data_valid;
    reg ack_phase;

    wire sda_low;

    i2c_slave_data_ack uut (
        .data_valid(data_valid),
        .ack_phase(ack_phase),
        .sda_low(sda_low)
    );

    initial begin

        $display("Starting I2C Slave Data ACK Test");

        // Test 1: Valid data and ACK phase
        data_valid = 1;
        ack_phase = 1;
        #10;

        if (sda_low)
            $display("PASS: ACK generated for valid data");
        else
            $display("FAIL: ACK not generated");

        // Test 2: Valid data but outside ACK phase
        data_valid = 1;
        ack_phase = 0;
        #10;

        if (!sda_low)
            $display("PASS: SDA released outside ACK phase");
        else
            $display("FAIL: SDA incorrectly pulled LOW");

        // Test 3: Invalid data during ACK phase
        data_valid = 0;
        ack_phase = 1;
        #10;

        if (!sda_low)
            $display("PASS: No ACK for invalid data");
        else
            $display("FAIL: Unexpected ACK");

        // Test 4: Neither data valid nor ACK phase
        data_valid = 0;
        ack_phase = 0;
        #10;

        if (!sda_low)
            $display("PASS: SDA remains released");
        else
            $display("FAIL: SDA incorrectly driven");

        $display("Data ACK tests completed.");

        $finish;

    end

endmodule
