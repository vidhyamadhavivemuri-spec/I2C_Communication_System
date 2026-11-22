

module i2c_start (
    input wire clk,
    input wire reset,
    input wire start_request,
    input wire scl,
    input wire scl_fall_tick,

    output reg sda_low,
    output reg start_done,
    output reg busy
);

    localparam IDLE = 2'd0;
    localparam START_CONDITION = 2'd1;
    localparam WAIT_FALL = 2'd2;

    reg [1:0] state;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            sda_low <= 1'b0;
            start_done <= 1'b0;
            busy <= 1'b0;
        end
        else begin
            start_done <= 1'b0;

            case (state)

                IDLE: begin
                    sda_low <= 1'b0;
                    busy <= 1'b0;

                    if (start_request && scl) begin
                        sda_low <= 1'b1;
                        busy <= 1'b1;
                        state <= WAIT_FALL;
                    end
                end

                WAIT_FALL: begin
                    sda_low <= 1'b1;
                    busy <= 1'b1;

                    if (scl_fall_tick) begin
                        sda_low <= 1'b1;
                        start_done <= 1'b1;
                        busy <= 1'b0;
                        state <= IDLE;
                    end
                end

                default: state <= IDLE;

            endcase
        end
    end

endmodule
