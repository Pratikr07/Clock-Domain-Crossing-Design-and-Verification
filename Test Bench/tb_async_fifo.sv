
`timescale 1ns / 1ps

module async_fifo_tb;

    localparam DATA_WIDTH = 8;
    localparam ADDR_WIDTH = 3;
    localparam DEPTH = 1 << ADDR_WIDTH;

    logic rst_n;

    logic wr_clk, wr_en;
    logic [DATA_WIDTH-1:0] wr_data;
    logic full;

    logic rd_clk, rd_en;
    logic [DATA_WIDTH-1:0] rd_data;
    logic empty;

    integer i;

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .rst_n(rst_n),
        .wr_clk(wr_clk),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .full(full),
        .rd_clk(rd_clk),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .empty(empty)
    );

    // ------------------------------------------------
    // CLOCK GENERATION
    // ------------------------------------------------

    initial begin
        wr_clk = 0;
        forever #5 wr_clk = ~wr_clk;
    end

    initial begin
        rd_clk = 0;
        forever #7 rd_clk = ~rd_clk;
    end

    // ------------------------------------------------
    // WRITE TASK
    // ------------------------------------------------

    task automatic write_item(
        input logic [7:0] data,
        input bit expect_accept
    );

        bit accepted;
        logic [ADDR_WIDTH:0] old_ptr;

        @(negedge wr_clk);

        wr_en = 1;
        wr_data = data;

        accepted = !full;
        old_ptr = dut.wr_bin;

        if (accepted != expect_accept)
            $fatal(1, "WRITE ACCEPTANCE ERROR: data=%h full=%b",
                   data, full);

        @(posedge wr_clk);
        #1;

        if (expect_accept) begin
            if (dut.wr_bin !== old_ptr + 1'b1)
                $fatal(1, "WRITE POINTER ERROR: data=%h", data);
        end
        else begin
            if (dut.wr_bin !== old_ptr)
                $fatal(1, "BLOCKED WRITE CHANGED POINTER");
        end

        @(negedge wr_clk);

        wr_en = 0;
        wr_data = 0;

    endtask

    // ------------------------------------------------
    // READ TASK
    // ------------------------------------------------

    task automatic read_item(
        input logic [7:0] expected_data,
        input bit expect_accept
    );

        bit accepted;
        logic [ADDR_WIDTH:0] old_ptr;
        logic [7:0] old_data;

        @(negedge rd_clk);

        rd_en = 1;

        accepted = !empty;
        old_ptr = dut.rd_bin;
        old_data = rd_data;

        if (accepted != expect_accept)
            $fatal(1, "READ ACCEPTANCE ERROR: empty=%b", empty);

        @(posedge rd_clk);
        #1;

        if (expect_accept) begin

            if (dut.rd_bin !== old_ptr + 1'b1)
                $fatal(1, "READ POINTER ERROR");

            if (rd_data !== expected_data)
                $fatal(1, "READ DATA ERROR: expected=%h got=%h",
                       expected_data, rd_data);

        end
        else begin

            $display("READ DEBUG: time=%0t expected=%h actual=%h rd_ptr=%0d empty=%b",
                     $time, expected_data, rd_data, dut.rd_bin, empty);

            if (dut.rd_bin !== old_ptr)
                $fatal(1, "BLOCKED READ CHANGED POINTER");

            if (rd_data !== old_data)
                $fatal(1, "BLOCKED READ CHANGED DATA");

        end

        @(negedge rd_clk);

        rd_en = 0;

    endtask

    // ------------------------------------------------
    // SIMULTANEOUS READ/WRITE TASK
    // ------------------------------------------------

    task automatic simultaneous_rw(
        input logic [7:0] write_data,
        input logic [7:0] expected_read_data,
        input bit expect_write,
        input bit expect_read
    );

        logic [ADDR_WIDTH:0] old_wr_ptr;
        logic [ADDR_WIDTH:0] old_rd_ptr;

        @(negedge wr_clk);

        wr_en   = 1'b1;
        wr_data = write_data;
        rd_en   = 1'b1;

        old_wr_ptr = dut.wr_bin;
        old_rd_ptr = dut.rd_bin;

        if ((!full) != expect_write)
            $fatal(1, "SIMULTANEOUS WRITE ACCEPTANCE ERROR");

        if ((!empty) != expect_read)
            $fatal(1, "SIMULTANEOUS READ ACCEPTANCE ERROR");

        fork

            begin
                @(posedge wr_clk);
                #1;

                if (expect_write) begin
                    if (dut.wr_bin !== old_wr_ptr + 1'b1)
                        $fatal(1, "SIMULTANEOUS WRITE POINTER ERROR");
                end
                else begin
                    if (dut.wr_bin !== old_wr_ptr)
                        $fatal(1, "BLOCKED WRITE POINTER ERROR");
                end

                wr_en   = 1'b0;
                wr_data = 0;
            end

            begin
                @(posedge rd_clk);
                #1;

                if (expect_read) begin
                    if (dut.rd_bin !== old_rd_ptr + 1'b1)
                        $fatal(1, "SIMULTANEOUS READ POINTER ERROR");

                    if (rd_data !== expected_read_data)
                        $fatal(1, "SIMULTANEOUS READ DATA ERROR: expected=%h got=%h",
                               expected_read_data, rd_data);
                end
                else begin
                    if (dut.rd_bin !== old_rd_ptr)
                        $fatal(1, "BLOCKED READ POINTER ERROR");
                end

                rd_en = 1'b0;
            end

        join

        $display("SIMULTANEOUS RW COMPLETE: time=%0t wr_ptr=%0d rd_ptr=%0d rd_data=%h",
                 $time, dut.wr_bin, dut.rd_bin, rd_data);

    endtask

    // ------------------------------------------------
    // MAIN TEST SEQUENCE
    // ------------------------------------------------

    initial begin

        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        wr_data = 0;

        $display("----------------------------------");
        $display("Starting Asynchronous FIFO Test");
        $display("----------------------------------");

        #25;
        rst_n = 1;

        repeat (4) @(posedge wr_clk);
        repeat (4) @(posedge rd_clk);

        if (empty !== 1'b1 || full !== 1'b0)
            $fatal(1, "FAIL: Reset flags");

        $display("TEST 1 PASSED: Reset flags");

        // --------------------------------------------
        // TEST 2: Fill FIFO
        // --------------------------------------------

        for (i = 0; i < DEPTH; i = i + 1)
            write_item(8'h11 + (i * 8'h11), 1);

        wait (full == 1'b1);

        $display("TEST 2 PASSED: FIFO full after 8 writes");

        // --------------------------------------------
        // TEST 3: Write while full
        // --------------------------------------------

        write_item(8'hFF, 0);

        $display("TEST 3 PASSED: Write blocked while full");

        // --------------------------------------------
        // TEST 4: Read all entries
        // --------------------------------------------

        for (i = 0; i < DEPTH; i = i + 1) begin

            wait (empty == 1'b0);

            read_item(8'h11 + (i * 8'h11), 1);

            $display("Read %0d PASSED", i);

        end

        wait (empty == 1'b1);

        $display("TEST 4 PASSED: FIFO empty after 8 reads");

        // --------------------------------------------
        // TEST 5: Read while empty
        // --------------------------------------------

        read_item(8'h00, 0);

        $display("TEST 5 PASSED: Read blocked while empty");

        // --------------------------------------------
        // TEST 6: Pointer wraparound
        // --------------------------------------------

        write_item(8'hA5, 1);

        wait (empty == 1'b0);

        read_item(8'hA5, 1);

        wait (empty == 1'b1);

        $display("TEST 6 PASSED: Pointer wraparound");

        // --------------------------------------------
        // TEST 7: Simultaneous read/write
        // Occupancy = 1
        // --------------------------------------------

        write_item(8'hA1, 1);

        wait (empty == 1'b0);

        simultaneous_rw(8'hB1, 8'hA1, 1, 1);

        wait (empty == 1'b0);

        read_item(8'hB1, 1);

        wait (empty == 1'b1);

        $display("TEST 7 PASSED: Simultaneous read/write at occupancy 1");

        // --------------------------------------------
        // TEST 8: Simultaneous read/write
        // Occupancy = 7
        // --------------------------------------------

        for (i = 0; i < 7; i = i + 1)
            write_item(8'h30 + i, 1);

        wait (empty == 1'b0);

        simultaneous_rw(8'hB7, 8'h30, 1, 1);

        // Drain remaining original entries

        for (i = 1; i < 7; i = i + 1) begin

            wait (empty == 1'b0);

            read_item(8'h30 + i, 1);

        end

        wait (empty == 1'b0);

        read_item(8'hB7, 1);

        wait (empty == 1'b1);

        $display("TEST 8 PASSED: Simultaneous read/write at occupancy 7");

        // --------------------------------------------
        // TEST 9: Simultaneous requests while EMPTY
        // Read blocked; write accepted
        // --------------------------------------------

        if (empty !== 1'b1)
            $fatal(1, "FIFO must be empty before TEST 9");

        simultaneous_rw(8'hC1, 8'h00, 1, 0);

        wait (empty == 1'b0);

        read_item(8'hC1, 1);

        wait (empty == 1'b1);

        $display("TEST 9 PASSED: Simultaneous requests while empty");

        // --------------------------------------------
        // TEST 9A: RAM output / read-data hold
        // Write while FIFO is empty
        // --------------------------------------------
        
        if (empty !== 1'b1)
            $fatal(1, "FIFO must be empty before TEST 9A");
        
        // Before writing, both pointers should identify
        // the same RAM location.
        if (dut.wr_bin[ADDR_WIDTH-1:0] !==
            dut.rd_bin[ADDR_WIDTH-1:0])
            $fatal(1, "EXPECTED SAME RAM ADDRESS WHILE EMPTY");
        
        begin
            logic [7:0] old_rd_data;
        
            old_rd_data = rd_data;
        
            @(negedge wr_clk);
        
            wr_en   = 1'b1;
            wr_data = 8'hE5;
        
            @(posedge wr_clk);
            #1;
        
            wr_en   = 1'b0;
            wr_data = 0;
        
            // Read-data register must hold its value.
            if (rd_data !== old_rd_data)
                $fatal(1, "RAM EMPTY-STATE ERROR: rd_data changed");
        
            $display("TEST 9A PASSED: Read-data register held while empty");
        end
        
        wait (empty == 1'b0);
        
        read_item(8'hE5, 1);
        
        wait (empty == 1'b1);
        // --------------------------------------------
        // TEST 10: Simultaneous requests while FULL
        // Write blocked; read accepted
        // --------------------------------------------

        for (i = 0; i < DEPTH; i = i + 1)
            write_item(8'hD0 + i, 1);

        wait (full == 1'b1);

        simultaneous_rw(8'hEF, 8'hD0, 0, 1);

        // Drain remaining seven original entries

        for (i = 1; i < DEPTH; i = i + 1) begin

            wait (empty == 1'b0);

            read_item(8'hD0 + i, 1);

        end

        wait (empty == 1'b1);

        $display("TEST 10 PASSED: Simultaneous requests while full");

        // --------------------------------------------
        // FINAL RESULT
        // --------------------------------------------

        $display("----------------------------------");
        $display("PASS: All asynchronous FIFO tests passed.");
        $display("----------------------------------");

        $finish;

    end

    // ------------------------------------------------
    // GLOBAL TIMEOUT
    // ------------------------------------------------

    initial begin
        #10000;
    
        if (!$time)
            $fatal(1, "TIMEOUT");
    
        $display("TIMEOUT DEBUG:");
        $display("full=%b empty=%b", full, empty);
        $display("wr_en=%b rd_en=%b", wr_en, rd_en);
        $display("wr_bin=%h rd_bin=%h", dut.wr_bin, dut.rd_bin);
        $display("wr_gray=%h rd_gray=%h", dut.wr_gray, dut.rd_gray);
    
        $fatal(1, "TIMEOUT: FIFO test did not complete");
    end
endmodule
