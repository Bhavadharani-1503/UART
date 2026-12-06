`timescale 1ns / 1ps

module uart_tb;

    reg        clk;
    reg        reset;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx;
    wire       tx_busy;
    wire       tx_done;

    wire [7:0] rx_data;
    wire       rx_done;
    wire       parity_error;

    // Instantiate Top Module (Loopback: tx connected directly to rx)
    uart_top #(
        .CLK_FREQ(100_000_000),
        .BAUD_RATE(9600)
    ) dut (
        .clk          (clk),
        .reset        (reset),
        .tx_start     (tx_start),
        .tx_data      (tx_data),
        .tx           (tx),
        .tx_busy      (tx_busy),
        .tx_done      (tx_done),
        .rx           (tx),          // Loopback connection
        .rx_data      (rx_data),
        .rx_done      (rx_done),
        .parity_error (parity_error)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    // Test Sequence
    initial begin
        reset    = 1;
        tx_start = 0;
        tx_data  = 8'h00;

        #100;
        reset = 0;
        #100;

        // --- Test Case 1: Send 8'b10100110 (0xA6) ---
        $display("Starting Test 1: Sending 8'b10100110 (0xA6)...");
        @(posedge clk);
        tx_data  <= 8'b10100110;
        tx_start <= 1'b1;
        @(posedge clk);
        tx_start <= 1'b0;

        // Wait for receiver to finish
        @(posedge rx_done);
        #20;
        if (rx_data === 8'b10100110 && parity_error === 1'b0)
            $display("PASS Test 1: Received %b (0x%h) with no parity error!", rx_data, rx_data);
        else
            $display("FAIL Test 1: Expected 10100110, Got %b, Parity Error = %b", rx_data, parity_error);

        #200000; // Wait 200 us between frames

        // --- Test Case 2: Send 8'b01010101 (0x55) ---
        $display("Starting Test 2: Sending 8'b01010101 (0x55)...");
        @(posedge clk);
        tx_data  <= 8'h55;
        tx_start <= 1'b1;
        @(posedge clk);
        tx_start <= 1'b0;

        @(posedge rx_done);
        #20;
        if (rx_data === 8'h55 && parity_error === 1'b0)
            $display("PASS Test 2: Received %b (0x%h) with no parity error!", rx_data, rx_data);
        else
            $display("FAIL Test 2: Expected 01010101, Got %b, Parity Error = %b", rx_data, parity_error);

        $display("-----------------------------------------");
        $display("FULL-SYSTEM UART SIMULATION COMPLETED");
        $display("-----------------------------------------");
        #1000;
        $finish;
    end

endmodule