`timescale 1ns / 1ps

module tb_reset_synchronizer;

    logic clk;
    logic arst_n;
    logic srst_n;

    integer errors;

    reset_synchronizer dut (
        .clk    (clk),
        .arst_n (arst_n),
        .srst_n (srst_n)
    );

    // 10 ns clock
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        arst_n = 0;
        errors = 0;

        $display("--------------------------------");
        $display("Starting Reset Synchronizer Test");
        $display("--------------------------------");

        // Test 1: Reset assertion
        #2;

        if (srst_n !== 1'b0) begin
            $error("TEST 1 FAILED: Reset assertion");
            errors = errors + 1;
        end
        else
            $display("TEST 1 PASSED: Asynchronous reset assertion");

        // Release external reset away from clock edge
        #4;
        arst_n = 1;

        // Before first rising edge, reset must remain active
        #2;

        if (srst_n !== 1'b0) begin
            $error("TEST 2 FAILED: Reset released too early");
            errors = errors + 1;
        end
        else
            $display("TEST 2 PASSED: Reset remains active before clock");

        // First rising edge occurs at 5 ns, next at 15 ns
        @(posedge clk);
        #1;

        if (srst_n !== 1'b0) begin
            $error("TEST 3 FAILED: Reset released after first edge");
            errors = errors + 1;
        end
        else
            $display("TEST 3 PASSED: Reset active after first edge");

        // Second rising edge
        @(posedge clk);
        #1;

        if (srst_n !== 1'b1) begin
            $error("TEST 4 FAILED: Reset not released after second edge");
            errors = errors + 1;
        end
        else
            $display("TEST 4 PASSED: Synchronous reset release");

        // Assert reset again between clock edges
        @(negedge clk);
        #2;
        arst_n = 0;
        #1;

        if (srst_n !== 1'b0) begin
            $error("TEST 5 FAILED: Asynchronous reassertion");
            errors = errors + 1;
        end
        else
            $display("TEST 5 PASSED: Asynchronous reset reassertion");

        // Final result
        if (errors == 0)
            $display("PASS: All reset synchronizer tests passed.");
        else
            $error("FAIL: %0d tests failed.", errors);

        $display("--------------------------------");
        $display("Reset Synchronizer Test Completed");
        $display("--------------------------------");

        #10;
        $finish;
    end

endmodule