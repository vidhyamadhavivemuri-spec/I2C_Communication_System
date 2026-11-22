`timescale 1ns/1ps

module tb_i2c_master_slave_data_nack;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;

    reg [6:0] slave_address = 7'h50;
    reg [7:0] data_in = 8'hA5;

    wire scl;
    wire sda;
    wire busy;
    wire done;
    wire error;

    wire [6:0] received_address;
    wire received_rw;
    wire address_match;

    wire [7:0] received_data;
    wire data_valid;

    i2c_master_slave_top #(
        .SLAVE_ADDRESS(7'h50),
        .DATA_ACK_ENABLE(1'b0)
    ) dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .slave_address(slave_address),
        .data_in(data_in),
        .scl(scl),
        .sda(sda),
        .busy(busy),
        .done(done),
        .error(error),
        .received_address(received_address),
        .received_rw(received_rw),
        .address_match(address_match),
        .received_data(received_data),
        .data_valid(data_valid)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("sim/i2c_master_slave_data_nack.vcd");
        $dumpvars(0, tb_i2c_master_slave_data_nack);

        $display("------------------------------------");
        $display("I2C DATA NACK INTEGRATION TEST");
        $display("------------------------------------");

        // Reset
        repeat (5) @(negedge clk);
        reset = 0;

        repeat (5) @(negedge clk);

        // Start transaction
        $display("Sending address 0x50...");
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for transaction completion
        wait (done === 1'b1);

        repeat (2) @(negedge clk);

        $display("");
        $display("Transaction completed.");
        $display("Received address : %h", received_address);
        $display("Address match    : %b", address_match);
        $display("Received data    : %h", received_data);
        $display("Data valid       : %b", data_valid);
        $display("Error            : %b", error);
        $display("Busy             : %b", busy);
        $display("SCL              : %b", scl);
        $display("SDA              : %b", sda);

        // Address must be accepted.
        if (received_address !== 7'h50)
            $fatal(1, "FAIL: Incorrect received address");

        if (address_match !== 1'b1)
            $fatal(1, "FAIL: Address was not acknowledged");

        // Data must still be received correctly.
        if (received_data !== 8'hA5)
            $fatal(1, "FAIL: Incorrect received data");

        if (data_valid !== 1'b1)
            $fatal(1, "FAIL: Data was not received");

        // Slave releases SDA for data ACK.
        // Master must detect NACK.
        if (error !== 1'b1)
            $fatal(1, "FAIL: Data NACK was not detected");

        // Transaction must terminate correctly.
        if (busy !== 1'b0)
            $fatal(1, "FAIL: Master is still busy");

        if (scl !== 1'b1 || sda !== 1'b1)
            $fatal(1, "FAIL: Bus did not return to idle");

        $display("");
        $display("PASS: Slave address was acknowledged.");
        $display("PASS: Data 0xA5 was received.");
        $display("PASS: Slave released SDA during data ACK.");
        $display("PASS: Master detected data NACK.");
        $display("PASS: STOP completed successfully.");
        $display("PASS: Bus returned to idle.");
        $display("------------------------------------");
        $display("ALL DATA NACK TESTS PASSED!");
        $display("------------------------------------");

        $finish;
    end

    // Watchdog
    initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
