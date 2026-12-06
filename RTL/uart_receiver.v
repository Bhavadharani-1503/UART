`timescale 1ns / 1ps

module uart_receiver #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       rx,
    output reg  [7:0] rx_data,
    output reg        rx_done,
    output reg        parity_error
);

    localparam integer BAUD_COUNT = CLK_FREQ / BAUD_RATE;      // 10416
    localparam integer HALF_BAUD  = BAUD_COUNT / 2;            // 5208

    // FSM States
    localparam [2:0] IDLE   = 3'd0,
                     START  = 3'd1,
                     DATA   = 3'd2,
                     PARITY = 3'd3,
                     STOP   = 3'd4;

    reg [2:0]  state;
    reg [13:0] clk_cnt;
    reg [2:0]  bit_idx;
    reg [7:0]  rx_shift;
    reg        rx_sync1, rx_sync2;

    // 2-FF Synchronizer to prevent metastability on asynchronous rx input
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            rx_sync1 <= 1'b1;
            rx_sync2 <= 1'b1;
        end else begin
            rx_sync1 <= rx;
            rx_sync2 <= rx_sync1;
        end
    end

    // Receiver FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            state        <= IDLE;
            clk_cnt      <= 14'd0;
            bit_idx      <= 3'd0;
            rx_shift     <= 8'd0;
            rx_data      <= 8'd0;
            rx_done      <= 1'b0;
            parity_error <= 1'b0;
        end else begin
            rx_done <= 1'b0; // Default single-cycle pulse

            case (state)
                IDLE: begin
                    clk_cnt <= 14'd0;
                    bit_idx <= 3'd0;
                    if (rx_sync2 == 1'b0) begin // Start bit falling edge detected
                        state <= START;
                    end
                end

                START: begin
                    if (clk_cnt == HALF_BAUD - 1) begin
                        if (rx_sync2 == 1'b0) begin // Valid start bit at midpoint
                            clk_cnt <= 14'd0;
                            state   <= DATA;
                        end else begin
                            state   <= IDLE; // False start / glitch
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1'b1;
                    end
                end

                DATA: begin
                    if (clk_cnt == BAUD_COUNT - 1) begin
                        clk_cnt           <= 14'd0;
                        rx_shift[bit_idx] <= rx_sync2; // Sample LSB first
                        if (bit_idx == 3'd7) begin
                            bit_idx <= 3'd0;
                            state   <= PARITY;
                        end else begin
                            bit_idx <= bit_idx + 1'b1;
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1'b1;
                    end
                end

                PARITY: begin
                    if (clk_cnt == BAUD_COUNT - 1) begin
                        clk_cnt      <= 14'd0;
                        // Even parity: reduction XOR of data bits must equal received parity bit
                        parity_error <= (^rx_shift != rx_sync2);
                        state        <= STOP;
                    end else begin
                        clk_cnt <= clk_cnt + 1'b1;
                    end
                end

                STOP: begin
                    if (clk_cnt == BAUD_COUNT - 1) begin
                        clk_cnt <= 14'd0;
                        if (rx_sync2 == 1'b1) begin // Valid stop bit
                            rx_data <= rx_shift;
                            rx_done <= 1'b1;
                        end else begin
                            parity_error <= 1'b1; // Framing error
                        end
                        state <= IDLE;
                    end else begin
                        clk_cnt <= clk_cnt + 1'b1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule