`timescale 1ns/1ps

module tb_i2c_slave_ack;

    reg [6:0] received_address;
    reg address_valid;
    reg ack_phase;

    wire address_match;
    wire sda_low;

    i2c_slave_ack uut (
        .received_address(received_address),
        .address_valid(address_valid),
        .ack_phase(ack_phase),
        .address_match(address_match),
        .sda_low(sda_low)
    );

    initial begin

        $display("Starting I2C Slave ACK/NACK Test");

        // Test 1: Matching address, ACK phase
        received_address = 7'h50;
        address_valid = 1;
        ack_phase = 1;
        #10;

        if (address_match && sda_low)
            $display("PASS: Matching address generates ACK");
        else
            $display("FAIL: ACK not generated");

        // Test 2: Wrong address, NACK phase
        received_address = 7'h45;
        address_valid = 1;
        ack_phase = 1;
        #10;

        if (!address_match && !sda_low)
            $display("PASS: Wrong address generates NACK");
        else
            $display("FAIL: NACK not generated");

        // Test 3: Matching address, but not ACK phase
        received_address = 7'h50;
        address_valid = 1;
        ack_phase = 0;
        #10;

        if (address_match && !sda_low)
            $display("PASS: SDA released outside ACK phase");
        else
            $display("FAIL: SDA incorrectly driven");

        // Test 4: Address not yet valid
        received_address = 7'h50;
        address_valid = 0;
        ack_phase = 1;
        #10;

        if (!address_match && !sda_low)
            $display("PASS: No ACK before address validation");
        else
            $display("FAIL: Unexpected ACK");

        $display("All tests completed.");
        $finish;

    end

endmodule
