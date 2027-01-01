`timescale 1ns / 1ps

module tb_request_ack_cdc;

    logic src_clk;
    logic dst_clk;
    logic rst_n;
    logic src_pulse;

    logic dst_pulse;
    logic busy;

    integer pulse_count;

    request_ack_cdc dut (
        .src_clk   (src_clk),
        .dst_clk   (dst_clk),
        .rst_n     (rst_n),
        .src_pulse (src_pulse),
        .dst_pulse(dst_pulse),
        .busy      (busy)
    );

    // Source clock: 100 MHz
    initial begin
        src_clk = 0;
        forever #5 src_clk = ~src_clk;
    end

    // Destination clock: approximately 71.4 MHz
    initial begin
        dst_clk = 0;
        forever #7 dst_clk = ~dst_clk;
    end

    // Count destination pulses
    always @(posedge dst_clk) begin
        if (rst_n && dst_pulse)
            pulse_count = pulse_count + 1;
    end

    initial begin
        rst_n = 0;
        src_pulse = 0;
        pulse_count = 0;

        #30;
        rst_n = 1;

        // Test 1
        @(negedge src_clk);
        src_pulse = 1;
        @(negedge src_clk);
        src_pulse = 0;

        wait (busy == 0);
        repeat (3) @(posedge src_clk);

        // Test 2
        @(negedge src_clk);
        src_pulse = 1;
        @(negedge src_clk);
        src_pulse = 0;

        wait (busy == 0);
        repeat (3) @(posedge src_clk);

        // Test 3
        @(negedge src_clk);
        src_pulse = 1;
        @(negedge src_clk);
        src_pulse = 0;

        wait (busy == 0);
        repeat (3) @(posedge src_clk);

        if (pulse_count == 3)
            $display("PASS: All 3 requests received.");

        else
            $display("FAIL: Expected 3 pulses, received %0d",
                     pulse_count);

        $finish;
    end

endmodule