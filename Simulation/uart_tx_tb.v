`timescale 1ns / 1ps

module uart_tx_tb;

    reg clk;
    reg reset;
    reg baud_tick;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    // Instantiate UART Transmitter
    uart_transmitter uut (
        .clk(clk),
        .reset(reset),
        .baud_tick(baud_tick),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .tx_done(tx_done)
    );

    // 100 MHz Clock
    always #5 clk = ~clk;

    // Generate one baud tick
    task generate_tick;
    begin
        @(negedge clk);
        baud_tick = 1;

        @(negedge clk);
        baud_tick = 0;

        #1;
    end
    endtask

    initial
    begin
        // Initialize signals
        clk = 0;
        reset = 1;
        baud_tick = 0;
        tx_start = 0;
        tx_data = 8'b10100110;

        // Apply reset
        #20;
        reset = 0;

        // Start transmission
        @(negedge clk);
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        // Check START bit
        #1;
        if (tx !== 0)
            $display("ERROR: Start bit incorrect");
        else
            $display("PASS: Start bit");

        // Check 8 DATA bits (LSB first)
        generate_tick(); if (tx !== 0) $display("ERROR: D0");
        else $display("PASS: D0");

        generate_tick(); if (tx !== 1) $display("ERROR: D1");
        else $display("PASS: D1");

        generate_tick(); if (tx !== 1) $display("ERROR: D2");
        else $display("PASS: D2");

        generate_tick(); if (tx !== 0) $display("ERROR: D3");
        else $display("PASS: D3");

        generate_tick(); if (tx !== 0) $display("ERROR: D4");
        else $display("PASS: D4");

        generate_tick(); if (tx !== 1) $display("ERROR: D5");
        else $display("PASS: D5");

        generate_tick(); if (tx !== 0) $display("ERROR: D6");
        else $display("PASS: D6");

        generate_tick(); if (tx !== 1) $display("ERROR: D7");
        else $display("PASS: D7");

        // Check EVEN PARITY
        generate_tick();
        if (tx !== 0)
            $display("ERROR: Parity bit");
        else
            $display("PASS: Even parity");

        // Check STOP bit
        generate_tick();
        if (tx !== 1)
            $display("ERROR: Stop bit");
        else
            $display("PASS: Stop bit");

        // Check transmission completion
        if (tx_done !== 1)
            $display("ERROR: tx_done not asserted");
        else
            $display("PASS: Transmission completed");

        if (tx_busy !== 0)
            $display("ERROR: tx_busy not cleared");
        else
            $display("PASS: Transmitter idle");

        #20;

        $display("--------------------------------");
        $display("UART TRANSMITTER TEST COMPLETED");
        $display("--------------------------------");

        $finish;
    end

endmodule
