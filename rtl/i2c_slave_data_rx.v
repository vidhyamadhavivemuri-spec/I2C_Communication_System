module i2c_slave_data_rx (
    input wire clk,
    input wire reset,
    input wire data_start,
    input wire scl_rising,
    input wire sda_in,

    output reg [7:0] received_data,
    output reg data_valid
);

    reg [7:0] shift_reg;
    reg [3:0] bit_count;
    reg receiving;

    always @(posedge clk or posedge reset) begin
        if (reset) begin
            shift_reg <= 8'b0;
            received_data <= 8'b0;
            bit_count <= 4'b0;
            data_valid <= 1'b0;
            receiving <= 1'b0;
        end
        else begin

            if (data_start) begin
                shift_reg <= 8'b0;
                bit_count <= 4'b0;
                data_valid <= 1'b0;
                receiving <= 1'b1;
            end

            else if (receiving && scl_rising) begin

                shift_reg <= {shift_reg[6:0], sda_in};

                if (bit_count == 4'd7) begin
                    received_data <= {shift_reg[6:0], sda_in};
                    data_valid <= 1'b1;
                    receiving <= 1'b0;
                end
                else begin
                    bit_count <= bit_count + 1'b1;
                end

            end
        end
    end

endmodule
