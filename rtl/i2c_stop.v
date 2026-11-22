
module i2c_stop (
    input wire clk,
    input wire reset,
    input wire stop_request,
    input wire scl,
    input wire scl_rise_tick,

    output reg sda_release,
    output reg stop_done,
    output reg busy
);

    localparam IDLE = 2'd0;
    localparam WAIT_RISE = 2'd1;
    localparam RELEASE_SDA = 2'd2;

    reg [1:0] state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            sda_release <= 1'b0;
            stop_done <= 1'b0;
            busy <= 1'b0;
        end
        else begin
            stop_done <= 1'b0;

            case (state)

                IDLE: begin
                    sda_release <= 1'b0;
                    busy <= 1'b0;

                    if (stop_request && !scl) begin
                        sda_release <= 1'b0;
                        busy <= 1'b1;
                        state <= WAIT_RISE;
                    end
                end

                WAIT_RISE: begin
                    sda_release <= 1'b0;
                    busy <= 1'b1;

                    if (scl_rise_tick)
                        state <= RELEASE_SDA;
                end

                RELEASE_SDA: begin
                    sda_release <= 1'b1;
                    busy <= 1'b0;
                    stop_done <= 1'b1;
                    state <= IDLE;
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
