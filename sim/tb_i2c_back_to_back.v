
`timescale 1ns/1ps

module tb_i2c_back_to_back;

    reg clk = 0;
    reg reset = 1;
    reg start = 0;
    reg [6:0] slave_address = 7'h50;
    reg [7:0] data_in;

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

    task send_transaction;
        input [7:0] payload;
        begin
            @(negedge clk);
            data_in = payload;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            wait(done == 1'b1);
            #100;

            if (received_address !== 7'h50)
                $fatal(1, "FAIL: Incorrect address");

            if (received_data !== payload)
                $fatal(1, "FAIL: Incorrect received data");

            if (address_match !== 1'b1)
                $fatal(1, "FAIL: Address mismatch");

            if (data_valid !== 1'b1)
                $fatal(1, "FAIL: Data was not marked valid");

            if (error !== 1'b0)
                $fatal(1, "FAIL: Unexpected transaction error");

            if (busy !== 1'b0)
                $fatal(1, "FAIL: Master is still busy");

            if (scl !== 1'b1 || sda !== 1'b1)
                $fatal(1, "FAIL: Bus did not return to idle");

            $display("PASS: Transaction completed with data 0x%02h", payload);
        end
    endtask

    initial begin
        $dumpfile("sim/i2c_back_to_back.vcd");
        $dumpvars(0, tb_i2c_back_to_back);

        data_in = 8'h00;

        repeat (5) @(negedge clk);
        reset = 0;

        send_transaction(8'hA5);
        send_transaction(8'h3C);

        $display("------------------------------------");
        $display("ALL BACK-TO-BACK TESTS PASSED!");
        $display("------------------------------------");

        $finish;
    end

    initial begin
        #5000000;
        $fatal(1, "FAIL: Simulation timeout");
    end

endmodule
