`timescale 1ns / 1ps

module baud_generator_tb;

    reg  clk;
    reg  reset;
    wire baud_tick;

    baud_generator dut (
        .clk       (clk),
        .reset     (reset),
        .baud_tick (baud_tick)
    );

    // 100 MHz Clock (10 ns period)
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        reset = 1'b1;
        #100;
        reset = 1'b0;

        // Wait for 3 baud ticks (~312.5 us total)
        repeat (3) begin
            @(posedge baud_tick);
            $display("PASS: baud_tick pulse detected at time %0t ns", $time);
        end

        $display("BAUD GENERATOR TEST COMPLETED");
        #1000;
        $finish;
    end

endmodule
