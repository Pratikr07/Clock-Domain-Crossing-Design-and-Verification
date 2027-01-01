`timescale 1ns / 1ps

module async_fifo #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_WIDTH = 3
)(
    input  logic                  rst_n,

    input  logic                  wr_clk,
    input  logic                  wr_en,
    input  logic [DATA_WIDTH-1:0] wr_data,
    output logic                  full,

    input  logic                  rd_clk,
    input  logic                  rd_en,
    output logic [DATA_WIDTH-1:0] rd_data,
    output logic                  empty
);

    localparam DEPTH     = 1 << ADDR_WIDTH;
    localparam PTR_WIDTH = ADDR_WIDTH + 1;

    logic [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    logic [PTR_WIDTH-1:0] wr_bin, rd_bin, wr_gray, rd_gray;
    logic [PTR_WIDTH-1:0] wr_bin_next, rd_bin_next, wr_gray_next, rd_gray_next;

    (* ASYNC_REG = "TRUE" *) logic [PTR_WIDTH-1:0] rd_gray_sync1, rd_gray_sync2;
    (* ASYNC_REG = "TRUE" *) logic [PTR_WIDTH-1:0] wr_gray_sync1, wr_gray_sync2;

    // Reset: asynchronous assert, synchronous release in each domain
    (* ASYNC_REG = "TRUE" *) logic [1:0] wr_rst_sync, rd_rst_sync;

    always_ff @(posedge wr_clk or negedge rst_n)
        if (!rst_n) wr_rst_sync <= '0;
        else        wr_rst_sync <= {wr_rst_sync[0], 1'b1};

    always_ff @(posedge rd_clk or negedge rst_n)
        if (!rst_n) rd_rst_sync <= '0;
        else        rd_rst_sync <= {rd_rst_sync[0], 1'b1};

    wire wr_rst_n = wr_rst_sync[1];
    wire rd_rst_n = rd_rst_sync[1];

    // Next pointers
    assign wr_bin_next  = wr_bin + PTR_WIDTH'(wr_en && !full);
    assign rd_bin_next  = rd_bin + PTR_WIDTH'(rd_en && !empty);
    assign wr_gray_next = (wr_bin_next >> 1) ^ wr_bin_next;
    assign rd_gray_next = (rd_bin_next >> 1) ^ rd_bin_next;

    // Write domain
    always_ff @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin        <= '0;
            wr_gray       <= '0;
            rd_gray_sync1 <= '0;
            rd_gray_sync2 <= '0;
            full          <= 1'b0;
        end
        else begin
            wr_bin        <= wr_bin_next;
            wr_gray       <= wr_gray_next;
            rd_gray_sync1 <= rd_gray;
            rd_gray_sync2 <= rd_gray_sync1;
            full          <= (wr_gray_next ==
                              {~rd_gray_sync2[PTR_WIDTH-1:PTR_WIDTH-2],
                                rd_gray_sync2[PTR_WIDTH-3:0]});
        end
    end

    // Read domain
    always_ff @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin        <= '0;
            rd_gray       <= '0;
            wr_gray_sync1 <= '0;
            wr_gray_sync2 <= '0;
            empty         <= 1'b1;
            rd_data       <= '0;
        end
        else begin
            rd_bin        <= rd_bin_next;
            rd_gray       <= rd_gray_next;
            wr_gray_sync1 <= wr_gray;
            wr_gray_sync2 <= wr_gray_sync1;
            empty         <= (rd_gray_next == wr_gray_sync2);
            if (rd_en && !empty)
                rd_data <= mem[rd_bin[ADDR_WIDTH-1:0]];
        end
    end

    // Memory write
    always_ff @(posedge wr_clk)
    if (wr_rst_n && wr_en && !full)
        mem[wr_bin[ADDR_WIDTH-1:0]] <= wr_data;

endmodule