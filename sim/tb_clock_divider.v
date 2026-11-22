`timescale 1ns/1ps

module tb_clock_divider;

    reg clk;
    reg reset;
    wire scl_clk;

    integer transitions;

    i2c_clock_divider #(
        .CLK_FREQ(50_000_000),
        .I2C_FREQ(100_000)
    ) dut (
        .clk(clk),
        .reset(reset),
        .scl_clk(scl_clk)
    );

    always #10 clk = ~clk;

    initial begin
        clk = 0;
        reset = 1;
        transitions = 0;

        #40;
        reset = 0;

        repeat (10) begin
            @(negedge scl_clk);
            transitions = transitions + 1;
            $display("SCL transition %0d at %0t ns",
                     transitions, $time);
        end

        $display("PASS: Clock divider generated SCL transitions");
        $finish;
    end

endmodule
