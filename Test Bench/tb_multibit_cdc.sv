
`timescale 1ns / 1ps

module tb_multibit_cdc;

    logic src_clk;
    logic dst_clk;
    logic rst_n;

    logic src_valid;
    logic [31:0] src_data;

    logic src_busy;
    logic dst_valid;
    logic [31:0] dst_data;

    integer received_count;

    // DUT
    multibit_cdc dut (
        .src_clk   (src_clk),
        .dst_clk   (dst_clk),
        .rst_n     (rst_n),
        .src_valid (src_valid),
        .src_data  (src_data),
        .src_busy  (src_busy),
        .dst_valid (dst_valid),
        .dst_data  (dst_data)
    );

    // Source clock: 10 ns period
    initial begin
        src_clk = 0;
        forever #5 src_clk = ~src_clk;
    end

    // Destination clock: 14 ns period
    initial begin
        dst_clk = 0;
        forever #7 dst_clk = ~dst_clk;
    end

    // Monitor and verify received data
    // Sampling at negedge avoids NBA scheduling issues.
    always @(negedge dst_clk) begin
        if (rst_n && dst_valid) begin
            received_count = received_count + 1;

            case (received_count)

                1: begin
                    if (dst_data !== 32'hA5B2_C3D4)
                        $error("TEST 1 FAILED: Expected A5B2C3D4, Got %h",
                               dst_data);
                    else
                        $display("TEST 1 PASSED: %h", dst_data);
                end

                2: begin
                    if (dst_data !== 32'h1234_5678)
                        $error("TEST 2 FAILED: Expected 12345678, Got %h",
                               dst_data);
                    else
                        $display("TEST 2 PASSED: %h", dst_data);
                end

                3: begin
                    if (dst_data !== 32'hDEAD_BEEF)
                        $error("TEST 3 FAILED: Expected DEADBEEF, Got %h",
                               dst_data);
                    else
                        $display("TEST 3 PASSED: %h", dst_data);
                end

                default:
                    $error("Unexpected extra transfer: %h", dst_data);

            endcase
        end
    end

    // Task to send one 32-bit word
    task automatic send_data(input logic [31:0] data);
        @(negedge src_clk);

        wait (src_busy == 0);

        src_data  = data;
        src_valid = 1'b1;

        @(negedge src_clk);
        src_valid = 1'b0;

        // Wait until transfer completes
        wait (src_busy == 1);
        wait (src_busy == 0);

        repeat (2) @(posedge src_clk);
    endtask

    // Main test sequence
    initial begin

        rst_n = 0;
        src_valid = 0;
        src_data = 32'b0;
        received_count = 0;

        // Apply reset
        #30;
        rst_n = 1;

        $display("--------------------------------");
        $display("Starting Multi-bit CDC Test");
        $display("--------------------------------");

        // Transfer 1
        send_data(32'hA5B2_C3D4);

        // Transfer 2
        send_data(32'h1234_5678);

        // Transfer 3
        send_data(32'hDEAD_BEEF);

        // Final verification
        #20;

        if (received_count == 3)
            $display("PASS: All 3 data transfers successful.");
        else
            $error("FAIL: Expected 3 transfers, received %0d",
                   received_count);

        $display("--------------------------------");
        $display("Multi-bit CDC Test Completed");
        $display("--------------------------------");

        #20;
        $finish;

    end

endmodule
