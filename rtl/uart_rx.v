`timescale 1ns/1ps

module uart_rx #(
    parameter integer CLK_FREQ    = 10_000_000,
    parameter integer BAUD_RATE   = 1_000_000,
    parameter integer DATA_WIDTH  = 8,
    parameter integer PARITY_MODE = 0
)(
    input wire                  clk,
    input wire                  rst,
    input wire                  rx,

    output reg [DATA_WIDTH-1:0] rx_data,
    output reg                  rx_valid,
    output reg                  rx_busy,
    output reg                  rx_error,
    output reg                  parity_error
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam integer HALF_BIT     = CLKS_PER_BIT / 2;

    localparam integer COUNT_WIDTH =
        (CLKS_PER_BIT <= 1) ? 1 : $clog2(CLKS_PER_BIT);

    localparam integer BIT_WIDTH =
        (DATA_WIDTH <= 1) ? 1 : $clog2(DATA_WIDTH);

    localparam [2:0]
        IDLE   = 3'd0,
        START  = 3'd1,
        DATA   = 3'd2,
        PARITY = 3'd3,
        STOP   = 3'd4;

    reg [2:0] state;

    reg [COUNT_WIDTH-1:0] count;
    reg [BIT_WIDTH-1:0] bit_index;

    reg [DATA_WIDTH-1:0] data_reg;

    reg received_parity;

    reg rx_sync1;
    reg rx_sync2;

    always @(posedge clk) begin

        if (rst) begin

            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;

            state     <= IDLE;
            count     <= 0;
            bit_index <= 0;

            data_reg        <= 0;
            received_parity <= 0;

            rx_data      <= 0;
            rx_valid     <= 1'b0;
            rx_busy      <= 1'b0;
            rx_error     <= 1'b0;
            parity_error <= 1'b0;
        end

        else begin

            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;

            // One-cycle pulse
            rx_valid <= 1'b0;

            case (state)

                IDLE: begin

                    rx_busy      <= 1'b0;
                    rx_error     <= 1'b0;
                    parity_error <= 1'b0;

                    count     <= 0;
                    bit_index <= 0;

                    if (rx_sync2 == 1'b0) begin

                        rx_busy <= 1'b1;
                        count   <= 0;

                        state <= START;
                    end
                end


                START: begin

                    if (count == HALF_BIT-1) begin

                        count <= 0;

                        if (rx_sync2 == 1'b0) begin

                            bit_index <= 0;

                            state <= DATA;
                        end
                        else begin

                            rx_busy <= 1'b0;
                            state   <= IDLE;
                        end
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end


                DATA: begin

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

                        data_reg[bit_index] <= rx_sync2;

                        if (bit_index == DATA_WIDTH-1) begin

                            bit_index <= 0;

                            if (PARITY_MODE == 0)
                                state <= STOP;
                            else
                                state <= PARITY;
                        end
                        else begin

                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end


                PARITY: begin

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

                        received_parity <= rx_sync2;

                        // Check parity
                        if (PARITY_MODE == 1) begin

                            if (rx_sync2 != ^data_reg)
                                parity_error <= 1'b1;
                        end

                        else if (PARITY_MODE == 2) begin

                            if (rx_sync2 != ~^data_reg)
                                parity_error <= 1'b1;
                        end

                        state <= STOP;
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end



                STOP: begin

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

                        if (rx_sync2 == 1'b1) begin

                            rx_data  <= data_reg;
                            rx_valid <= 1'b1;

                            rx_error <= 1'b0;
                        end
                        else begin

                            rx_error <= 1'b1;
                        end

                        rx_busy <= 1'b0;

                        state <= IDLE;
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end


                default: begin

                    state <= IDLE;
                    count <= 0;
                    rx_busy <= 1'b0;

                end

            endcase
        end
    end

endmodule