
module i2c_master_ctrl (
    input wire clk,
    input wire reset,
    input wire start,

    input wire address_ack,
    input wire data_ack,
    input wire shift_tick,
    input wire ack_sample,
    input wire scl_fall_tick,

    input wire start_done,
    input wire stop_done,

    output reg start_enable,
    output reg load_addr,
    output reg shift_addr,
    output reg load_data,
    output reg shift_data,
    output reg stop_enable,

    output reg busy,
    output reg done,
    output wire error
);

    localparam IDLE           = 4'd0;
    localparam START          = 4'd1;
    localparam SEND_ADDRESS   = 4'd2;
    localparam ADDRESS_ACK    = 4'd3;
    localparam WAIT_DATA_FALL = 4'd4;
    localparam SEND_DATA      = 4'd5;
    localparam DATA_ACK       = 4'd6;
    localparam STOP           = 4'd7;
    localparam DONE           = 4'd8;

    reg [3:0] state;
    reg [2:0] addr_bit_count;
    reg [2:0] data_bit_count;

    reg addr_loaded;
    reg data_loaded;
    reg error_flag;

    assign error = error_flag;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state          <= IDLE;
            addr_bit_count <= 3'd0;
            data_bit_count <= 3'd0;
            addr_loaded    <= 1'b0;
            data_loaded    <= 1'b0;
            error_flag     <= 1'b0;
        end
        else begin
            case (state)

                IDLE: begin
                    if (start) begin
                        state <= START;
                        error_flag <= 1'b0;
                    end
                end

                START: begin
                    if (start_done)
                        state <= SEND_ADDRESS;
                end

                SEND_ADDRESS: begin
                    if (!addr_loaded) begin
                        addr_loaded <= 1'b1;
                        addr_bit_count <= 3'd0;
                    end
                    else if (shift_tick) begin
                        if (addr_bit_count == 3'd7) begin
                            state <= ADDRESS_ACK;
                            addr_loaded <= 1'b0;
                            addr_bit_count <= 3'd0;
                        end
                        else begin
                            addr_bit_count <= addr_bit_count + 1'b1;
                        end
                    end
                end

                ADDRESS_ACK: begin
                    if (ack_sample) begin
                        if (address_ack)
                            state <= WAIT_DATA_FALL;
                        else begin
                            error_flag <= 1'b1;
                            state <= STOP;
                        end
                    end
                end

                WAIT_DATA_FALL: begin
                    if (scl_fall_tick)
                        state <= SEND_DATA;
                end

                SEND_DATA: begin
                    if (!data_loaded) begin
                        data_loaded <= 1'b1;
                        data_bit_count <= 3'd0;
                    end
                    else if (shift_tick) begin
                        if (data_bit_count == 3'd7) begin
                            state <= DATA_ACK;
                            data_loaded <= 1'b0;
                            data_bit_count <= 3'd0;
                        end
                        else begin
                            data_bit_count <= data_bit_count + 1'b1;
                        end
                    end
                end

                DATA_ACK: begin
                    if (ack_sample) begin
                        if (!data_ack)
                            error_flag <= 1'b1;

                        state <= STOP;
                    end
                end

                STOP: begin
                    if (stop_done)
                        state <= DONE;
                end

                DONE: begin
                    state <= IDLE;
                end

                default: begin
                    state <= IDLE;
                    addr_loaded <= 1'b0;
                    data_loaded <= 1'b0;
                end

            endcase
        end
    end

    always @(*) begin
        start_enable = 1'b0;
        load_addr    = 1'b0;
        shift_addr   = 1'b0;
        load_data    = 1'b0;
        shift_data   = 1'b0;
        stop_enable  = 1'b0;

        busy = 1'b1;
        done = 1'b0;

        case (state)

            IDLE: begin
                busy = 1'b0;
            end

            START: begin
                start_enable = 1'b1;
            end

            SEND_ADDRESS: begin
                load_addr  = !addr_loaded;
                shift_addr = addr_loaded && shift_tick;
            end

            SEND_DATA: begin
                load_data  = !data_loaded;
                shift_data = data_loaded && shift_tick;
            end

            STOP: begin
                stop_enable = 1'b1;
            end

            DONE: begin
                busy = 1'b0;
                done = 1'b1;
            end

        endcase
    end

endmodule
