//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.12.2026 21:42:32
// Design Name: 
// Module Name: tb_two_flop_sync
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


`timescale 1ns / 1ps

module tb_two_flop_sync;

    logic clk = 0;
    logic rst_n;
    logic async_in;
    logic sync_out;

    // Destination clock: 100 MHz
    always #5 clk = ~clk;

    // DUT instantiation
    two_flop_sync dut (
        .clk(clk),
        .rst_n(rst_n),
        .async_in(async_in),
        .sync_out(sync_out)
    );

    // Self-checking task
    task automatic check(
        input logic expected,
        input string test_name
    );
        if (sync_out === expected) //case equiality
            $display("PASS: %s", test_name);
        else
            $fatal(1, "FAIL: %s | Expected=%b Got=%b",
                   test_name, expected, sync_out);
    endtask

    initial begin

        // Test 1: Reset
        rst_n = 0;
        async_in = 0;

        #12;
        check(0, "Reset");// at 12 reset 1
        rst_n = 1;

        // Test 2: Rising input
        #6;
        async_in = 1;// at 18 in 1

        @(posedge clk);
        #1;
        check(0, "Rising input - First clock edge");

        @(posedge clk);// at 35
        #1;
        check(1, "Rising input - Second clock edge");

        // Test 3: Stable input
        repeat (3) @(posedge clk);// at 65
        #1;
        check(1, "Stable high input");

        // Test 4: Falling input
        #2;
        async_in = 0;// at 67 in 0

        @(posedge clk);
        #1;
        check(1, "Falling input - First clock edge");

        @(posedge clk);// at 85
        #1;
        check(0, "Falling input - Second clock edge");

        // Test 5: Asynchronous reset
        #2;
        async_in = 1;// at 87 in 1

        repeat (2) @(posedge clk);// at 105
        #1;
        check(1, "Output high before reset");

        #2;
        rst_n = 0;// at 108
        #1;
        check(0, "Asynchronous reset");

        $display("ALL TESTS PASSED");
        $finish;

    end

endmodule

