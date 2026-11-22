module i2c_slave_ack #(
    parameter [6:0] SLAVE_ADDRESS = 7'h50
)(
    input wire [6:0] received_address,
    input wire address_valid,
    input wire ack_phase,

    output wire address_match,
    output wire sda_low
);

    assign address_match =
        address_valid && (received_address == SLAVE_ADDRESS);

    // Pull SDA LOW only during ACK phase
    assign sda_low = address_match && ack_phase;

endmodule
