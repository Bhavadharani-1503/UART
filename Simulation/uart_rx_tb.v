`timescale 1ns / 1ps

module uart_rx_tb;

    reg        clk;
    reg        reset;
    reg        rx;
    wire [7:0] rx_data;
    wire       rx_done;
    wire       parity_error;

    // 1 bit time at 9600 bps = 104,160 ns (10,416 cycles * 10 ns)
    localparam integer BIT_PERIOD = 104160;

    uart_receiver #(
        .CLK_FREQ(100_000_000),
        .BAUD_RATE(9600)
    ) dut (
        .clk          (clk),
        .reset        (reset),
        .rx           (rx),
        .rx_data      (rx_data),
        .rx_done      (rx_done),
        .parity_error (parity_error)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    // Task to send a single 8E1 serial frame on rx
    task send_frame;
        input [7:0] data;
        input       inject_parity_err;
        integer i;
        reg parity_bit;
        begin
            parity_bit = inject_parity_err ? ~(^data) : (^data);

            // Start bit (0)
            rx = 1'b0;
            #(BIT_PERIOD);

            // 8 Data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i];
                #(BIT_PERIOD);
            end

            // Even Parity bit
            rx = parity_bit;
            #(BIT_PERIOD);

            // Stop bit (1)
            rx = 1'b1;
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        reset = 1'b1;
        rx    = 1'b1; // Idle line is high
        #100;
        reset = 1'b0;
        #1000;

        // --- Test 1: Valid 8E1 Frame (0xA6 = 8'b10100110) ---
        $display("RX Test 1: Sending valid frame 0xA6...");
        send_frame(8'hA6, 1'b0);
        if (rx_data === 8'hA6 && parity_error === 1'b0)
            $display("PASS RX Test 1: Received 0x%h, parity_error = %b", rx_data, parity_error);
        else
            $display("FAIL RX Test 1: Got 0x%h, parity_error = %b", rx_data, parity_error);

        #50000;

        // --- Test 2: Corrupted Parity Frame (0x55 with bad parity) ---
        $display("RX Test 2: Sending 0x55 with intentional parity error...");
        send_frame(8'h55, 1'b1);
        if (rx_data === 8'h55 && parity_error === 1'b1)
            $display("PASS RX Test 2: Received 0x%h, parity_error correctly flagged (%b)", rx_data, parity_error);
        else
            $display("FAIL RX Test 2: Got 0x%h, parity_error = %b", rx_data, parity_error);

        $display("-----------------------------------------");
        $display("STANDALONE UART RECEIVER TEST COMPLETED");
        $display("-----------------------------------------");
        #1000;
        $finish;
    end

endmodule