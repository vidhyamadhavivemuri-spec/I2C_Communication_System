
module i2c_timing_gen #(
    parameter integer CLK_FREQ = 50000000,
    parameter integer I2C_FREQ = 100000
)(
    input wire clk,
    input wire reset,
    input wire enable,

    output reg scl,
    output reg shift_tick,
    output reg ack_sample,
    output reg scl_rise_tick,
    output reg scl_fall_tick
);

    localparam integer HALF_PERIOD =
        CLK_FREQ / (2 * I2C_FREQ);

    reg [31:0] phase_count;
    reg first_fall;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            phase_count  <= 0;
            scl          <= 1'b1;
            shift_tick   <= 0;
            ack_sample   <= 0;
            scl_rise_tick <= 0;
            scl_fall_tick <= 0;
            first_fall   <= 1'b1;
        end
        else if (!enable) begin
            phase_count  <= 0;
            scl          <= 1'b1;
            shift_tick   <= 0;
            ack_sample   <= 0;
            scl_rise_tick <= 0;
            scl_fall_tick <= 0;
            first_fall   <= 1'b1;
        end
        else begin
            shift_tick    <= 0;
            ack_sample    <= 0;
            scl_rise_tick <= 0;
            scl_fall_tick <= 0;

            // Sample ACK during SCL HIGH
            if (scl && phase_count == (HALF_PERIOD / 2) - 1)
                ack_sample <= 1'b1;

            if (phase_count == HALF_PERIOD - 1) begin
                phase_count <= 0;
                scl <= ~scl;

                if (scl) begin
                    // SCL is transitioning HIGH to LOW
                    scl_fall_tick <= 1'b1;

                    if (first_fall)
                        first_fall <= 1'b0;
                    else
                        shift_tick <= 1'b1;
                end
                else begin
                    // SCL is transitioning LOW to HIGH
                    scl_rise_tick <= 1'b1;
                end
            end
            else begin
                phase_count <= phase_count + 1'b1;
            end
        end
    end

endmodule
