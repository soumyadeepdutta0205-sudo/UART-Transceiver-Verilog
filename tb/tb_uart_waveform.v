`timescale 1ns/1ps

module tb_uart_waveform;

    // ---------------------------------------------------------
    // Simulation-scaled clock
    // 100 kHz clock
    // ---------------------------------------------------------
    localparam CLK_FREQ  = 100_000;
    localparam BAUD_RATE = 2_000;

    reg clk;
    reg rst;

    reg [7:0] tx_data;
    reg tx_start;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire rx_error;
    wire parity_error;

    // ---------------------------------------------------------
    // DUT
    // ---------------------------------------------------------

    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(8),
        .PARITY_MODE(0)
    ) dut (
        .clk(clk),
        .rst(rst),

        .tx_data(tx_data),
        .tx_start(tx_start),

        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),

        .rx(tx),              // loopback

        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .rx_error(rx_error),
        .parity_error(parity_error)
    );

    // ---------------------------------------------------------
    // Clock = 100 kHz
    // Period = 10 us
    // ---------------------------------------------------------

    initial begin
        clk = 0;
        forever #5000 clk = ~clk;
    end

    // ---------------------------------------------------------
    // Test
    // ---------------------------------------------------------

    initial begin

        tx_data  = 8'b10100101;
        tx_start = 0;
        rst      = 1;

        #20000;
        rst = 0;

        // Start transmission
        #10000;
        tx_start = 1;

        #10000;
        tx_start = 0;

        // Wait for complete UART frame
        #6_000_000;

        $display("---------------------------------------");
        $display("TX DATA      = %b", tx_data);
        $display("RX DATA      = %b", rx_data);
        $display("RX VALID     = %b", rx_valid);
        $display("RX ERROR     = %b", rx_error);
        $display("PARITY ERROR = %b", parity_error);
        $display("---------------------------------------");

        $finish;
    end

    // ---------------------------------------------------------
    // Waveform file
    // ---------------------------------------------------------

    initial begin
        $dumpfile("uart_waveform.vcd");
        $dumpvars(0, tb_uart_waveform);
    end

endmodule