module uart_transmitter (
    input wire clk,
    input wire reset,
    input wire baud_tick,
    input wire tx_start,
    input wire [7:0] tx_data,

    output reg tx,
    output reg tx_busy,
    output reg tx_done
);

    // FSM State Declaration
    localparam IDLE   = 3'b000,
               START  = 3'b001,
               DATA   = 3'b010,
               PARITY = 3'b011,
               STOP   = 3'b100;

    reg [2:0] state;

    // Internal Registers
    reg [7:0] shift_reg;
    reg [2:0] bit_count;
    reg parity_bit;

    // UART Transmitter FSM
    always @(posedge clk or posedge reset)
    begin
        if (reset)
        begin
            state      <= IDLE;
            tx         <= 1'b1;
            tx_busy    <= 1'b0;
            tx_done    <= 1'b0;
            shift_reg  <= 8'b0;
            bit_count  <= 3'b0;
            parity_bit <= 1'b0;
        end

        else
        begin
            tx_done <= 1'b0;

            case (state)

                // IDLE State
                IDLE:
                begin
                    tx <= 1'b1;
                    tx_busy <= 1'b0;

                    if (tx_start)
                    begin
                        shift_reg  <= tx_data;
                        parity_bit <= ^tx_data;
                        bit_count  <= 0;
                        tx         <= 1'b0;
                        tx_busy    <= 1'b1;
                        state      <= START;
                    end
                end

                // START Bit
                START:
                begin
                    if (baud_tick)
                    begin
                        tx <= shift_reg[0];
                        shift_reg <= {1'b0, shift_reg[7:1]};
                        bit_count <= 1;
                        state <= DATA;
                    end
                end

                // DATA Bits (LSB First)
                DATA:
                begin
                    if (baud_tick)
                    begin
                        if (bit_count < 7)
                        begin
                            tx <= shift_reg[0];
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            bit_count <= bit_count + 1'b1;
                        end

                        else
                        begin
                            tx <= shift_reg[0];
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            state <= PARITY;
                        end
                    end
                end

                // EVEN PARITY Bit
                PARITY:
                begin
                    if (baud_tick)
                    begin
                        tx <= parity_bit;
                        state <= STOP;
                    end
                end

                // STOP Bit
                STOP:
                begin
                    if (baud_tick)
                    begin
                        tx <= 1'b1;
                        tx_busy <= 1'b0;
                        tx_done <= 1'b1;
                        state <= IDLE;
                    end
                end

                default:
                begin
                    state <= IDLE;
                    tx <= 1'b1;
                    tx_busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
