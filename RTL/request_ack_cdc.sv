`timescale 1ns / 1ps

module request_ack_cdc (
    input  logic src_clk,
    input  logic dst_clk,
    input  logic rst_n,
    input  logic src_pulse,
    output logic dst_pulse,
    output logic busy
);

logic src_req;
logic dst_ack;
logic dst_req;
logic dst_req_d;

logic ack_sync1;
logic ack_sync2;

(* ASYNC_REG = "TRUE" *) logic ack_ff1;
(* ASYNC_REG = "TRUE" *) logic ack_ff2;

(* ASYNC_REG = "TRUE" *) logic req_ff1;
(* ASYNC_REG = "TRUE" *) logic req_ff2;

always_ff @(posedge src_clk or negedge rst_n) begin
    if (!rst_n)
        src_req <= 1'b0;

    else if (src_pulse && !busy)
        src_req <= 1'b1;

    else if (ack_sync2)
        src_req <= 1'b0;
end

always_ff @(posedge src_clk or negedge rst_n) begin
    if (!rst_n) begin
        ack_ff1 <= 1'b0;
        ack_ff2 <= 1'b0;
    end
    else begin
        ack_ff1 <= dst_ack;
        ack_ff2 <= ack_ff1;
    end
end

assign ack_sync1 = ack_ff1;
assign ack_sync2 = ack_ff2;

assign busy = src_req;


always_ff @(posedge dst_clk or negedge rst_n) begin
    if (!rst_n) begin
        req_ff1 <= 1'b0;
        req_ff2 <= 1'b0;
    end
    else begin
        req_ff1 <= src_req;
        req_ff2 <= req_ff1;
    end
end

assign dst_req = req_ff2;

always_ff @(posedge dst_clk or negedge rst_n) begin
    if (!rst_n)
        dst_ack <= 1'b0;
    else
        dst_ack <= dst_req;
end

always_ff @(posedge dst_clk or negedge rst_n) begin
    if (!rst_n)
        dst_req_d <= 1'b0;
    else
        dst_req_d <= dst_req;
end

assign dst_pulse = dst_req & ~dst_req_d;

endmodule