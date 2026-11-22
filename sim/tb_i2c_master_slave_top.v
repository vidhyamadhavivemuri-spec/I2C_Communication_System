`timescale 1ns/1ps

module tb_i2c_master_slave_top;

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

    i2c_master_slave_top dut (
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
        $dumpfile("sim/i2c_master_slave_top.vcd");
        $dumpvars(0, tb_i2c_master_slave_top);

        $display("------------------------------------");
        $display("I2C MASTER-SLAVE INTEGRATION TEST");
        $display("------------------------------------");

        // Reset
        repeat (5) @(negedge clk);
        reset = 0;

        // Allow the design to settle
        repeat (5) @(negedge clk);

        // Start transaction
        $display("Starting I2C transaction...");
        start = 1;

        @(negedge clk);
        start = 0;

        // Wait for transaction completion
        wait (done === 1'b1);

        repeat (2) @(negedge clk);

        $display("");
        $display("Transaction completed.");
        $display("Slave address : %h", received_address);
        $display("R/W bit       : %b", received_rw);
        $display("Address match : %b", address_match);
        $display("Received data : %h", received_data);
        $display("Data valid    : %b", data_valid);
        $display("Error         : %b", error);
        $display("SCL           : %b", scl);
        $display("SDA           : %b", sda);

        // Verify address
        if (received_address !== 7'h50)
            $fatal(1, "FAIL: Incorrect slave address");

        if (received_rw !== 1'b0)
            $fatal(1, "FAIL: Incorrect R/W bit");

        if (address_match !== 1'b1)
            $fatal(1, "FAIL: Slave address was not matched");

        // Verify received data
        if (received_data !== 8'hA5)
            $fatal(1, "FAIL: Incorrect received data");

        if (data_valid !== 1'b1)
            $fatal(1, "FAIL: Data valid was not asserted");

        // Verify controller status
        if (error !== 1'b0)
            $fatal(1, "FAIL: Controller reported an error");

        if (busy !== 1'b0)
            $fatal(1, "FAIL: Controller is still busy");

        if (scl !== 1'b1 || sda !== 1'b1)
            $fatal(1, "FAIL: Bus did not return to idle");

        $display("");
        $display("PASS: Slave address matched.");
        $display("PASS: Data 0xA5 received correctly.");
        $display("PASS: No controller error.");
        $display("PASS: Bus returned to idle.");
        $display("------------------------------------");
        $display("ALL INTEGRATION TESTS PASSED!");
        $display("------------------------------------");

        $finish;
    end

    // Watchdog: prevent an indefinitely stalled simulation.
    initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
