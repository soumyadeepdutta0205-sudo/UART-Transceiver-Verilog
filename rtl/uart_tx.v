`timescale 1ns/1ps

module uart_tx #(
    parameter integer CLK_FREQ   = 10_000_000,
    parameter integer BAUD_RATE  = 1_000_000,
    parameter integer DATA_WIDTH = 8,
    parameter integer PARITY_MODE = 0
)(
    input wire                  clk,
    input wire                  rst,
    input wire [DATA_WIDTH-1:0] tx_data,
    input wire                  tx_start,

    output reg                  tx,
    output reg                  tx_busy,
    output reg                  tx_done
);

    localparam integer CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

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
    reg [BIT_WIDTH-1:0]   bit_index;

    reg [DATA_WIDTH-1:0] data_reg;

    reg parity_bit;

    always @(posedge clk) begin

        if (rst) begin

            state     <= IDLE;
            count     <= 0;
            bit_index <= 0;
            data_reg  <= 0;
            parity_bit <= 0;

            tx        <= 1'b1;
            tx_busy   <= 1'b0;
            tx_done   <= 1'b0;
        end

        else begin

            tx_done <= 1'b0;

            case (state)


                IDLE: begin

                    tx        <= 1'b1;
                    tx_busy   <= 1'b0;
                    count     <= 0;
                    bit_index <= 0;

                    if (tx_start) begin

                        data_reg <= tx_data;

                        // Calculate parity when transmission starts
                        if (PARITY_MODE == 1)
                            parity_bit <= ^tx_data;       // Even
                        else if (PARITY_MODE == 2)
                            parity_bit <= ~^tx_data;      // Odd
                        else
                            parity_bit <= 1'b1;

                        tx       <= 1'b0;
                        tx_busy  <= 1'b1;
                        count    <= 0;

                        state <= START;
                    end
                end


                START: begin

                    tx <= 1'b0;

                    if (count == CLKS_PER_BIT-1) begin

                        count     <= 0;
                        bit_index <= 0;

                        state <= DATA;
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end



                DATA: begin

                    // LSB first
                    tx <= data_reg[bit_index];

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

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

                    tx <= parity_bit;

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

                        state <= STOP;
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end


                STOP: begin

                    tx <= 1'b1;

                    if (count == CLKS_PER_BIT-1) begin

                        count <= 0;

                        tx_busy <= 1'b0;
                        tx_done <= 1'b1;

                        state <= IDLE;
                    end
                    else begin

                        count <= count + 1'b1;
                    end
                end



                default: begin

                    state     <= IDLE;
                    tx        <= 1'b1;
                    tx_busy   <= 1'b0;
                    count     <= 0;
                    bit_index <= 0;
                end

            endcase
        end
    end

endmodule
