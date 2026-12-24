`timescale 1ns/1ps

module uart_top #(
    parameter integer CLK_FREQ   = 50_000_000,
    parameter integer BAUD_RATE  = 9600,
    parameter integer DATA_WIDTH = 8,
    parameter integer PARITY_MODE = 0
)(
    input wire                   clk,
    input wire                   rst,

    // Transmitter interface
    input wire [DATA_WIDTH-1:0]  tx_data,
    input wire                   tx_start,
    output wire                  tx,
    output wire                  tx_busy,
    output wire                  tx_done,

    // Receiver interface
    input wire                   rx,
    output wire [DATA_WIDTH-1:0] rx_data,
    output wire                  rx_valid,
    output wire                  rx_busy,
    output wire                  rx_error,
    output wire                  parity_error
);

    wire baud_tick;


    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_gen_inst (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    uart_tx #(
        .CLK_FREQ(CLK_FREQ),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_MODE(PARITY_MODE)
    ) tx_inst (
        .clk(clk),
        .rst(rst),

        .tx_data(tx_data),
        .tx_start(tx_start),

        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );


    uart_rx #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_MODE(PARITY_MODE)
    ) rx_inst (
        .clk(clk),
        .rst(rst),

        .rx(rx),

        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .rx_error(rx_error),
        .parity_error(parity_error)
    );

endmodule
