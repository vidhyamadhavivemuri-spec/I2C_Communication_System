module i2c_slave_address_unit #(
    parameter [6:0] SLAVE_ADDRESS = 7'h50
)(
    input wire clk,
    input wire reset,
    input wire start,
    input wire scl_rising,
    input wire sda_in,
    input wire ack_phase,

    output wire [6:0] received_address,
    output wire rw,
    output wire address_valid,
    output wire address_match,
    output wire sda_low
);

    i2c_slave_address_rx receiver (
        .clk(clk),
        .reset(reset),
        .start(start),
        .scl_rising(scl_rising),
        .sda_in(sda_in),
        .received_address(received_address),
        .rw(rw),
        .address_valid(address_valid)
    );

    i2c_slave_ack #(
        .SLAVE_ADDRESS(SLAVE_ADDRESS)
    ) ack_generator (
        .received_address(received_address),
        .address_valid(address_valid),
        .ack_phase(ack_phase),
        .address_match(address_match),
        .sda_low(sda_low)
    );

endmodule
