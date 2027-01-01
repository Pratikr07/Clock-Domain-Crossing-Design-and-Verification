
`timescale 1ns / 1ps

module cdc_top (
    input  logic aclk,
    input  logic bclk,
    input  logic rst_n,
    input  logic pulse_in,
    output logic pulse_out
);

    // Destination pulse synchronizer
    toggle_pulse_sync u_sync (
        .src_clk(aclk),
        .dst_clk(bclk),
        .rst_n(rst_n),
        .pulse_in(pulse_in),
        .pulse_out(pulse_out)
    );

endmodule
