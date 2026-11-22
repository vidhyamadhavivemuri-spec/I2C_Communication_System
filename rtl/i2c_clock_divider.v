
module i2c_clock_divider #(
    parameter integer CLK_FREQ = 50_000_000,
    parameter integer I2C_FREQ = 100_000
)(
    input  wire clk,
    input  wire reset,
    output reg  scl_clk
);

    localparam integer HALF_PERIOD =
        CLK_FREQ / (2 * I2C_FREQ);

    integer counter;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            counter <= 0;
            scl_clk <= 1'b1;
        end
        else begin
            if (counter == HALF_PERIOD - 1) begin
                counter <= 0;
                scl_clk <= ~scl_clk;
            end
            else begin
                counter <= counter + 1;
            end
        end
    end

endmodule
