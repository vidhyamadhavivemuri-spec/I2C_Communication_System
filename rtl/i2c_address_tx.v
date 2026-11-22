module i2c_address_tx (
    input  wire       clk,
    input  wire       reset,
    input  wire       load,
    input  wire       shift_en,

    input  wire [6:0] slave_address,
    input  wire       rw,

    output wire       sda_low,
    output reg        busy,
    output reg        done
);

    reg [7:0] shift_reg;
    reg [2:0] bit_count;

    // Open-drain control:
    // 0 in shift register -> pull SDA LOW
    // 1 in shift register -> release SDA
    assign sda_low = busy && ~shift_reg[7];

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            shift_reg <= 8'b0;
            bit_count <= 3'b0;
            busy      <= 1'b0;
            done      <= 1'b0;
        end

        else begin

            done <= 1'b0;

            if (load && !busy) begin
                shift_reg <= {slave_address, rw};
                bit_count <= 3'b0;
                busy      <= 1'b1;
            end

            else if (shift_en && busy) begin

                if (bit_count == 3'd7) begin
                    busy <= 1'b0;
                    done <= 1'b1;
                end

                else begin
                    shift_reg <= {shift_reg[6:0], 1'b1};
                    bit_count <= bit_count + 1'b1;
                end

            end
        end
    end

endmodule
