
`timescale 1ns/1ps

module tb_i2c_bus_conditions;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;
    reg [6:0] slave_address = 7'h50;
    reg [7:0] data_in = 8'hA5;

    wire scl, sda, busy, done, error;
    wire [6:0] received_address;
    wire received_rw, address_match;
    wire [7:0] received_data;
    wire data_valid;

    integer start_count = 0;
    integer stop_count = 0;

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

    // Monitor START and STOP conditions on the bus.
    always @(negedge sda) begin
        if (reset == 0 && scl === 1'b1) begin
            start_count = start_count + 1;
            $display("START detected at %0t", $time);
        end
    end

    always @(posedge sda) begin
        if (reset == 0 && scl === 1'b1) begin
            stop_count = stop_count + 1;
            $display("STOP detected at %0t", $time);
        end
    end

    initial begin
        $dumpfile("sim/i2c_bus_conditions.vcd");
        $dumpvars(0, tb_i2c_bus_conditions);

        repeat (5) @(negedge clk);
        reset = 0;

        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        wait(done == 1);
        #100;

        if (start_count != 1)
            $fatal(1, "FAIL: Expected 1 START, detected %0d", start_count);

        if (stop_count != 1)
            $fatal(1, "FAIL: Expected 1 STOP, detected %0d", stop_count);

        if (received_data !== 8'hA5)
            $fatal(1, "FAIL: Data transfer incorrect");

        if (error !== 0)
            $fatal(1, "FAIL: Unexpected transaction error");

        $display("------------------------------------");
        $display("PASS: Exactly one START condition");
        $display("PASS: Exactly one STOP condition");
        $display("PASS: Correct data transfer");
        $display("ALL BUS CONDITION TESTS PASSED!");
        $display("------------------------------------");

        $finish;
    end

    initial begin
        #1000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
