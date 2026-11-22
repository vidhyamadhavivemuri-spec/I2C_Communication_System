module i2c_bus_smoke;

    tri1 sda;

    reg master_low;
    reg slave_low;

    assign sda = master_low ? 1'b0 : 1'bz;
    assign sda = slave_low  ? 1'b0 : 1'bz;

    initial begin
        master_low = 0;
        slave_low  = 0;

        #10;
        if (sda !== 1'b1)
            $fatal(1, "FAIL: Bus should be HIGH when released");
        $display("PASS: Pull-up makes released SDA HIGH");

        master_low = 1;
        #10;
        if (sda !== 1'b0)
            $fatal(1, "FAIL: Master cannot pull SDA LOW");
        $display("PASS: Master can pull SDA LOW");

        master_low = 0;
        slave_low  = 1;
        #10;
        if (sda !== 1'b0)
            $fatal(1, "FAIL: Slave cannot pull SDA LOW");
        $display("PASS: Slave can pull SDA LOW");

        slave_low = 0;
        #10;
        if (sda !== 1'b1)
            $fatal(1, "FAIL: Bus should return HIGH");

        $display("PASS: Open-drain bus smoke test completed");
        $finish;
    end

endmodule
