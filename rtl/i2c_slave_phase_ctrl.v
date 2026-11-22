module i2c_slave_phase_ctrl (
    input wire clk,
    input wire reset,

    input wire start_detected,
    input wire scl_rise_tick,
    input wire scl_fall_tick,

    input wire address_match,
    input wire data_valid,

    output reg address_start,
    output wire address_scl_rising,
    output reg data_start,
    output wire data_scl_rising,

    output wire address_ack_phase,
    output wire data_ack_phase,

    output reg address_phase_done,
    output reg data_phase_done
);

    localparam IDLE                  = 3'd0;
    localparam ADDRESS_BITS          = 3'd1;
    localparam WAIT_ADDRESS_ACK_FALL = 3'd2;
    localparam ADDRESS_ACK           = 3'd3;
    localparam DATA_BITS             = 3'd4;
    localparam WAIT_DATA_ACK_FALL    = 3'd5;
    localparam DATA_ACK              = 3'd6;

    reg [2:0] state;
    reg [2:0] bit_count;

    // Enable receiver sampling only during the eight data clocks.
    assign address_scl_rising =
        (state == ADDRESS_BITS) && scl_rise_tick;

    assign data_scl_rising =
        (state == DATA_BITS) && scl_rise_tick;

    // ACK is active only during the ninth clock.
    assign address_ack_phase = (state == ADDRESS_ACK);
    assign data_ack_phase = (state == DATA_ACK);

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state <= IDLE;
            bit_count <= 0;

            address_start <= 0;
            data_start <= 0;

            address_phase_done <= 0;
            data_phase_done <= 0;
        end
        else begin
            // Default pulse outputs.
            address_start <= 0;
            data_start <= 0;
            address_phase_done <= 0;
            data_phase_done <= 0;

            case (state)

                IDLE: begin
                    bit_count <= 0;

                    if (start_detected) begin
                        address_start <= 1;
                        state <= ADDRESS_BITS;
                    end
                end

                // Receive the eight address + R/W bits.
                ADDRESS_BITS: begin
                    if (scl_rise_tick) begin
                        if (bit_count == 3'd7) begin
                            bit_count <= 0;
                            state <= WAIT_ADDRESS_ACK_FALL;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                // Wait until the eighth bit's clock goes LOW.
                WAIT_ADDRESS_ACK_FALL: begin
                    if (scl_fall_tick)
                        state <= ADDRESS_ACK;
                end

                // Slave ACK/NACK is presented during clock nine.
                ADDRESS_ACK: begin
                    if (scl_fall_tick) begin
                        address_phase_done <= 1;

                        if (address_match) begin
                            data_start <= 1;
                            bit_count <= 0;
                            state <= DATA_BITS;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end
                end

                // Receive the eight data bits.
                DATA_BITS: begin
                    if (scl_rise_tick) begin
                        if (bit_count == 3'd7) begin
                            bit_count <= 0;
                            state <= WAIT_DATA_ACK_FALL;
                        end
                        else begin
                            bit_count <= bit_count + 1'b1;
                        end
                    end
                end

                // Wait until the eighth data bit's clock goes LOW.
                WAIT_DATA_ACK_FALL: begin
                    if (scl_fall_tick)
                        state <= DATA_ACK;
                end

                // Slave ACKs the received data during clock nine.
                DATA_ACK: begin
                    if (scl_fall_tick) begin
                        data_phase_done <= 1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    bit_count <= 0;
                end

            endcase
        end
    end

endmodule
