
`timescale 1ns / 1ps

module tb_toggle_pulse_sync;

    logic aclk = 0;
    logic bclk = 0;
    logic rst_n;
    logic pulse_in;
    logic pulse_out;

    integer pulse_count = 0;

    // Source clock: 100 MHz
    always #5 aclk = ~aclk;

    // Destination clock: approximately 58.8 MHz
    always #8.5 bclk = ~bclk;

    // DUT instantiation
    cdc_top dut (
        .aclk(aclk),
        .bclk(bclk),
        .rst_n(rst_n),
        .pulse_in(pulse_in),
        .pulse_out(pulse_out)
    );

    // Count output pulses
    always @(posedge pulse_out)
        pulse_count = pulse_count + 1;

    // Self-checking task
    task automatic check(
        input logic expected,
        input string test_name
    );
        if (pulse_out === expected)
            $display("PASS: %s", test_name);
        else
            $fatal(1, "FAIL: %s | Expected=%b Got=%b",
                   test_name, expected, pulse_out);
    endtask

    // Generate one source clock cycle pulse
    task automatic send_pulse;
        begin
            @(negedge aclk);
            pulse_in = 1'b1;

            @(negedge aclk);
            pulse_in = 1'b0;
        end
    endtask

    initial begin

        // Test 1: Reset
        rst_n = 0;
        pulse_in = 0;

        #12;
        check(0, "Reset");

        rst_n = 1;

        // Test 2: Single pulse transfer
        send_pulse();

        @(posedge pulse_out);
        #1;
        check(1, "Single pulse detected");

        // Test 3: Output pulse width
        @(posedge bclk);
        #1;
        check(0, "Output pulse width - One destination clock");

        // Test 4: Second pulse transfer
        send_pulse();

        @(posedge pulse_out);
        #1;
        check(1, "Second pulse detected");

        @(posedge bclk);
        #1;
        check(0, "Second pulse cleared");

        // Test 5: Multiple pulses
        repeat (3) begin
            send_pulse();

            @(posedge pulse_out);
            #1;
            check(1, "Multiple pulse transfer");

            @(posedge bclk);
            #1;
            check(0, "Pulse returned low");

            repeat (3) @(posedge bclk);
        end

        // Test 6: Asynchronous reset
        send_pulse();

        @(posedge pulse_out);
        #1;
        check(1, "Output high before reset");

        #2;
        rst_n = 0;
        #1;
        check(0, "Asynchronous reset");

        $display("Total pulses detected = %0d", pulse_count);
        $display("ALL TESTS PASSED");

        $finish;

    end

endmodule
