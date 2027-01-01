`timescale 1ns / 1ps

module reset_synchronizer (
    input  logic clk,
    input  logic arst_n,
    output logic srst_n
);

    (* ASYNC_REG = "TRUE" *) logic reset_ff1;
    (* ASYNC_REG = "TRUE" *) logic reset_ff2;

    always_ff @(posedge clk or negedge arst_n) begin
        if (!arst_n) begin
            reset_ff1 <= 1'b0;
            reset_ff2 <= 1'b0;
        end
        else begin
            reset_ff1 <= 1'b1;
            reset_ff2 <= reset_ff1;
        end
    end

    assign srst_n = reset_ff2;

endmodule