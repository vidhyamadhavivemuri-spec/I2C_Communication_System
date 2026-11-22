module i2c_slave_core #(
    parameter [6:0] SLAVE_ADDRESS = 7'h50,
    parameter DATA_ACK_ENABLE = 1'b1
)(
    input wire clk,
    input wire reset,

    input wire address_start,
    input wire address_scl_rising,

    input wire data_start,
    input wire data_scl_rising,

    input wire sda_in,

    input wire address_ack_phase,
    input wire data_ack_phase,

    output wire [6:0] received_address,
    output wire rw,
    output wire address_valid,
    output wire address_match,

    output wire [7:0] received_data,
    output wire data_valid,

    output wire sda_low
);

    wire address_sda_low;
    wire data_sda_low;

    // Slave address receiver
    i2c_slave_address_rx address_receiver (
        .clk(clk),
        .reset(reset),
        .start(address_start),
        .scl_rising(address_scl_rising),
        .sda_in(sda_in),
        .received_address(received_address),
        .rw(rw),
        .address_valid(address_valid)
    );

    // Address comparator and ACK generator
    i2c_slave_ack #(
        .SLAVE_ADDRESS(SLAVE_ADDRESS)
    ) address_ack_generator (
        .received_address(received_address),
        .address_valid(address_valid),
        .ack_phase(address_ack_phase),
        .address_match(address_match),
        .sda_low(address_sda_low)
    );

    // Slave data receiver
    i2c_slave_data_rx data_receiver (
        .clk(clk),
        .reset(reset),
        .data_start(data_start),
        .scl_rising(data_scl_rising),
        .sda_in(sda_in),
        .received_data(received_data),
        .data_valid(data_valid)
    );

    // Data ACK generator
    i2c_slave_data_ack data_ack_generator (
        .data_valid(data_valid),
        .ack_phase(data_ack_phase),
        .sda_low(data_sda_low)
    );

    // Select the active acknowledgement
    assign sda_low =
    address_sda_low |
    (DATA_ACK_ENABLE && data_sda_low);
endmodule
