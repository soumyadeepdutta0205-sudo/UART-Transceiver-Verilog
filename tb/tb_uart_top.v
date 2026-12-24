`timescale 1ns/1ps

module tb_uart_top;

    parameter CLK_FREQ   = 10_000_000;
    parameter BAUD_RATE  = 1_000_000;
    parameter DATA_WIDTH = 8;
    parameter PARITY_MODE = 1;

    reg clk;

    reg rst;

    reg  [DATA_WIDTH-1:0] tx_data;
    reg                   tx_start;
    wire                  tx;
    wire                  tx_busy;
    wire                  tx_done;

    wire [DATA_WIDTH-1:0] rx_data;
    wire                  rx_valid;
    wire                  rx_busy;
    wire                  rx_error;

    wire rx;

    assign rx = tx;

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
        .rx_error(rx_error)
    );


    initial begin

        rst      = 1'b1;
        tx_data  = 8'h00;
        tx_start = 1'b0;


        #500;

        rst = 1'b0;

        #500;

        $display("--------------------------------------------");
        $display(" UART VERIFICATION STARTED");
        $display("--------------------------------------------");


        send_byte(8'hA5);
        wait_for_rx(8'hA5);


        send_byte(8'h5A);
        wait_for_rx(8'h5A);


        send_byte(8'h0F);
        wait_for_rx(8'h0F);


        send_byte(8'hF0);
        wait_for_rx(8'hF0);


        send_byte(8'h00);
        wait_for_rx(8'h00);


        send_byte(8'hFF);
        wait_for_rx(8'hFF);


        send_byte(8'h01);
        wait_for_rx(8'h01);


        send_byte(8'h80);
        wait_for_rx(8'h80);


        send_byte(8'h3C);
        wait_for_rx(8'h3C);


        send_byte(8'h55);
        wait_for_rx(8'h55);

        #1000;

        $display("--------------------------------------------");
        $display(" ALL 10 UART TESTS COMPLETED SUCCESSFULLY");
        $display("--------------------------------------------");

        $finish;

    end


    task send_byte(input [7:0] data);
        begin

            @(posedge clk);

            while (tx_busy)
                @(posedge clk);

            tx_data  <= data;
            tx_start <= 1'b1;

            @(posedge clk);

            tx_start <= 1'b0;

            $display("[%0t] TX DATA = %h", $time, data);
        end
    endtask


    task wait_for_rx(input [7:0] expected);
        begin

            @(posedge rx_valid);

            if (rx_data == expected) begin

                $display(
                    "[%0t] RX DATA = %h  PASS",
                    $time,
                    rx_data
                );

            end
            else begin

                $display(
                    "[%0t] RX DATA = %h  EXPECTED = %h  FAIL",
                    $time,
                    rx_data,
                    expected
                );

                $stop;
            end

            if (rx_error) begin

                $display(
                    "[%0t] ERROR: RX framing error detected",
                    $time
                );

                $stop;
            end
        end
    endtask

endmodule
