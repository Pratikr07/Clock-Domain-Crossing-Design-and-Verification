`timescale 1ns / 1ps

// Company: 
// Engineer: 
// 
// Create Date: 25.12.2026 16:21:00
// Design Name: 
// Module Name: toggle_pulse_sync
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

module toggle_pulse_sync (
    input  logic src_clk,
    input  logic dst_clk,
    input  logic rst_n,
    input  logic pulse_in,
    output logic pulse_out
);

    logic toggle_src;

    (* ASYNC_REG = "TRUE" *) logic sync_ff1;
    (* ASYNC_REG = "TRUE" *) logic sync_ff2;
    logic sync_ff3;

    // Source clock domain: Toggle generation
    always_ff @(posedge src_clk or negedge rst_n) begin
        if (!rst_n)
            toggle_src <= 1'b0;
        else if (pulse_in)
            toggle_src <= ~toggle_src;
    end

    // Destination clock domain: Synchronization
    always_ff @(posedge dst_clk or negedge rst_n) begin
        if (!rst_n) begin
            sync_ff1 <= 1'b0;
            sync_ff2 <= 1'b0;
            sync_ff3 <= 1'b0;
        end
        else begin
            sync_ff1 <= toggle_src;
            sync_ff2 <= sync_ff1;
            sync_ff3 <= sync_ff2;
        end
    end

    // Edge detection
    assign pulse_out = sync_ff2 ^ sync_ff3;

endmodule
