`timescale 1ns/1ps
`default_nettype none
module tt_um_motion_tracker (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out, uio_oe,
    input wire ena, clk, rst_n
);
    // ui[0]=A, ui[1]=B; ui[5:2]=address; ui[6]=write; ui[7]=snapshot.
    motion_tracker core (.clk(clk),.rst_n(rst_n),.ena(ena),
        .enc_ab({ui_in[0],ui_in[1]}),.addr(ui_in[5:2]),
        .wr(ui_in[6]),.snapshot(ui_in[7]),.wdata(uio_in),.rdata(uo_out));
    assign uio_out = 8'b0;
    assign uio_oe = 8'b0;
endmodule
`default_nettype wire
