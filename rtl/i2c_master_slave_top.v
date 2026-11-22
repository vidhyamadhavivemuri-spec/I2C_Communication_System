module i2c_master_slave_top #(
    parameter integer CLK_FREQ = 50000000,
    parameter integer I2C_FREQ = 100000,
    parameter [6:0] SLAVE_ADDRESS = 7'h50,
    parameter DATA_ACK_ENABLE = 1'b1
)(
    input wire clk,
    input wire reset,
    input wire start,

    input wire [6:0] slave_address,
    input wire [7:0] data_in,

    output wire scl,
    output wire sda,

    output wire busy,
    output wire done,
    output wire error,

    output wire [6:0] received_address,
    output wire received_rw,
    output wire address_match,

    output wire [7:0] received_data,
    output wire data_valid
);

    // ------------------------------------------------
    // Internal timing signals
    // ------------------------------------------------

    wire shift_tick;
    wire ack_sample;
    wire scl_rise_tick;
    wire scl_fall_tick;

    // ------------------------------------------------
    // Master controller signals
    // ------------------------------------------------

    wire start_enable;
    wire load_addr;
    wire shift_addr;
    wire load_data;
    wire shift_data;
    wire stop_enable;

    wire master_busy;
    wire start_done;
    wire stop_done;

    // ------------------------------------------------
    // Master transmitter signals
    // ------------------------------------------------

    wire start_sda_low;

    wire addr_sda_low;
    wire addr_busy;
    wire addr_done;

    wire data_sda_low;
    wire data_busy;
    wire data_done;

    // ------------------------------------------------
    // STOP generator signals
    // ------------------------------------------------

    wire stop_sda_release;
    wire stop_busy;
    wire stop_sda_low;

    // ------------------------------------------------
    // Slave phase controller signals
    // ------------------------------------------------

    wire address_start;
    wire address_scl_rising;

    wire data_start;
    wire data_scl_rising;

    wire address_ack_phase;
    wire data_ack_phase;

    wire address_phase_done;
    wire data_phase_done;

    wire slave_sda_low;

    // ------------------------------------------------
    // Shared open-drain SDA bus
    // ------------------------------------------------

    tri1 sda_bus;

    wire master_sda_low;

    assign stop_sda_low = stop_busy && !stop_sda_release;

    assign master_sda_low =
        start_sda_low |
        addr_sda_low |
        data_sda_low |
        stop_sda_low;

    assign sda_bus = master_sda_low ? 1'b0 : 1'bz;
    assign sda_bus = slave_sda_low ? 1'b0 : 1'bz;

    assign sda = sda_bus;

    // ------------------------------------------------
    // I2C Timing Generator
    // ------------------------------------------------

    i2c_timing_gen #(
        .CLK_FREQ(CLK_FREQ),
        .I2C_FREQ(I2C_FREQ)
    ) timing_generator (
        .clk(clk),
        .reset(reset),
        .enable(master_busy),
        .scl(scl),
        .shift_tick(shift_tick),
        .ack_sample(ack_sample),
        .scl_rise_tick(scl_rise_tick),
        .scl_fall_tick(scl_fall_tick)
    );

    // ------------------------------------------------
    // Master Controller
    // ------------------------------------------------

    i2c_master_ctrl master_controller (
        .clk(clk),
        .reset(reset),
        .start(start),

        .address_ack(~sda_bus),
        .data_ack(~sda_bus),

        .shift_tick(shift_tick),
        .ack_sample(ack_sample),
        .scl_fall_tick(scl_fall_tick),

        .start_done(start_done),
        .stop_done(stop_done),

        .start_enable(start_enable),
        .load_addr(load_addr),
        .shift_addr(shift_addr),
        .load_data(load_data),
        .shift_data(shift_data),
        .stop_enable(stop_enable),

        .busy(master_busy),
        .done(done),
        .error(error)
    );

    assign busy = master_busy;

    // ------------------------------------------------
    // START Generator
    // ------------------------------------------------

    i2c_start start_generator (
        .clk(clk),
        .reset(reset),
        .start_request(start_enable),
        .scl(scl),
        .scl_fall_tick(scl_fall_tick),

        .sda_low(start_sda_low),
        .start_done(start_done),
        .busy()
    );

    // ------------------------------------------------
    // Address Transmitter
    // ------------------------------------------------

    i2c_address_tx address_transmitter (
        .clk(clk),
        .reset(reset),
        .load(load_addr),
        .shift_en(shift_addr),
        .slave_address(slave_address),
        .rw(1'b0),

        .sda_low(addr_sda_low),
        .busy(addr_busy),
        .done(addr_done)
    );

    // ------------------------------------------------
    // Data Transmitter
    // ------------------------------------------------

    i2c_data_tx data_transmitter (
        .clk(clk),
        .reset(reset),
        .load(load_data),
        .shift_en(shift_data),
        .data_in(data_in),

        .sda_low(data_sda_low),
        .busy(data_busy),
        .done(data_done)
    );

    // ------------------------------------------------
    // STOP Generator
    // ------------------------------------------------

    i2c_stop stop_generator (
        .clk(clk),
        .reset(reset),
        .stop_request(stop_enable),
        .scl(scl),
        .scl_rise_tick(scl_rise_tick),

        .sda_release(stop_sda_release),
        .stop_done(stop_done),
        .busy(stop_busy)
    );

    // ------------------------------------------------
    // Slave Phase Controller
    // ------------------------------------------------

    i2c_slave_phase_ctrl slave_phase_controller (
        .clk(clk),
        .reset(reset),

        .start_detected(start_done),
        .scl_rise_tick(scl_rise_tick),
        .scl_fall_tick(scl_fall_tick),

        .address_match(address_match),
        .data_valid(data_valid),

        .address_start(address_start),
        .address_scl_rising(address_scl_rising),

        .data_start(data_start),
        .data_scl_rising(data_scl_rising),

        .address_ack_phase(address_ack_phase),
        .data_ack_phase(data_ack_phase),

        .address_phase_done(address_phase_done),
        .data_phase_done(data_phase_done)
    );

    // ------------------------------------------------
    // Slave Core
    // ------------------------------------------------

    i2c_slave_core #(
        .SLAVE_ADDRESS(SLAVE_ADDRESS),
        .DATA_ACK_ENABLE(DATA_ACK_ENABLE)
    ) slave_core (
        .clk(clk),
        .reset(reset),

        .address_start(address_start),
        .address_scl_rising(address_scl_rising),

        .data_start(data_start),
        .data_scl_rising(data_scl_rising),

        .sda_in(sda_bus),

        .address_ack_phase(address_ack_phase),
        .data_ack_phase(data_ack_phase),

        .received_address(received_address),
        .rw(received_rw),
        .address_valid(),
        .address_match(address_match),

        .received_data(received_data),
        .data_valid(data_valid),

        .sda_low(slave_sda_low)
    );

endmodule
