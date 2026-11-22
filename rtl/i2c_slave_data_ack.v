module i2c_slave_data_ack (
    input wire data_valid,
    input wire ack_phase,

    output wire sda_low
);

    // Pull SDA LOW only during the data ACK phase
    assign sda_low = data_valid && ack_phase;

endmodule
