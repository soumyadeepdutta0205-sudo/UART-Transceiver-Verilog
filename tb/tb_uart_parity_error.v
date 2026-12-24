`timescale 1ns/1ps

module tb_uart_parity_error;

    parameter CLK_FREQ    = 10_000_000;
    parameter BAUD_RATE   = 1_000_000;
    parameter DATA_WIDTH  = 8;
    parameter PARITY_MODE = 1;      

    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    reg clk;
    reg rst;

    reg  [DATA_WIDTH-1:0] tx_data;
    reg                   tx_start;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [DATA_WIDTH-1:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire rx_error;
    wire parity_error;

    reg parity_fault;

    wire rx;

    assign rx = tx ^ parity_fault;



    initial begin
        clk = 1'b0;
        forever #50 clk = ~clk;
    end



    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_MODE(PARITY_MODE)
    ) dut (
        .clk(clk),
        .rst(rst),

        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done),

        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .rx_error(rx_error),
        .parity_error(parity_error)
    );



    initial begin

        rst         = 1'b1;
        tx_data     = 8'h00;
        tx_start    = 1'b0;
        parity_fault = 1'b0;

        #500;

        rst = 1'b0;

        #500;

        $display("--------------------------------------------");
        $display(" UART PARITY ERROR TEST");
        $display("--------------------------------------------");



        @(posedge clk);

        while (tx_busy)
            @(posedge clk);

        tx_data  <= 8'hA5;
        tx_start <= 1'b1;

        @(posedge clk);

        tx_start <= 1'b0;

        $display("[%0t] TX DATA = A5", $time);


        repeat ((CLKS_PER_BIT * 9) - 1)
            @(posedge clk);

        parity_fault <= 1'b1;

        $display("[%0t] PARITY BIT CORRUPTED", $time);

        repeat (CLKS_PER_BIT)
            @(posedge clk);

        parity_fault <= 1'b0;

        $display("[%0t] PARITY FAULT REMOVED", $time);



        @(posedge rx_valid);

        $display(
            "[%0t] RX DATA = %h",
            $time,
            rx_data
        );

        if (rx_data == 8'hA5)
            $display("DATA CHECK = PASS");
        else
            $display("DATA CHECK = FAIL");


        if (parity_error) begin

            $display("PARITY ERROR = DETECTED");
            $display("--------------------------------------------");
            $display(" PARITY ERROR TEST PASSED");
            $display("--------------------------------------------");

        end
        else begin

            $display("PARITY ERROR = NOT DETECTED");
            $display("--------------------------------------------");
            $display(" PARITY ERROR TEST FAILED");
            $display("--------------------------------------------");

        end


        #1000;

        $finish;

    end

endmodule
