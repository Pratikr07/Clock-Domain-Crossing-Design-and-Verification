
`timescale 1ns / 1ps

module multibit_cdc (
    input  logic        src_clk,
    input  logic        dst_clk,
    input  logic        rst_n,

    input  logic        src_valid,
    input  logic [31:0] src_data,

    output logic        src_busy,

    output logic        dst_valid,
    output logic [31:0] dst_data
);

    logic [31:0] data_hold;

    logic src_req;
    logic dst_req;
    logic dst_ack;

    logic dst_req_d;

    (* ASYNC_REG = "TRUE" *) logic req_ff1;
    (* ASYNC_REG = "TRUE" *) logic req_ff2;

    (* ASYNC_REG = "TRUE" *) logic ack_ff1;
    (* ASYNC_REG = "TRUE" *) logic ack_ff2;

    // Source-side data holding and request generation
    always_ff @(posedge src_clk or negedge rst_n) begin
        if (!rst_n) begin
            data_hold <= 32'b0;
            src_req   <= 1'b0;
        end
        else if (src_valid && !src_busy) begin
            data_hold <= src_data;
            src_req   <= 1'b1;
        end
        else if (ack_ff2) begin
            src_req <= 1'b0;
        end
    end

    assign src_busy = src_req | ack_ff2;

    // Request synchronization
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

    
    // Destination data capture and valid pulse
    always_ff @(posedge dst_clk or negedge rst_n) begin
        if (!rst_n) begin
            dst_data  <= 32'b0;
            dst_req_d <= 1'b0;
            dst_valid <= 1'b0;
        end
        else begin
            dst_req_d <= dst_req;
            dst_valid <= 1'b0;

            if (dst_req && !dst_req_d) begin
                dst_data  <= data_hold;
                dst_valid <= 1'b1;
            end
        end
    end


    // Destination acknowledgement
    always_ff @(posedge dst_clk or negedge rst_n) begin
        if (!rst_n)
            dst_ack <= 1'b0;
        else
            dst_ack <= dst_req;
    end

    // Acknowledgement synchronization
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

endmodule
