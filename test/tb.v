`timescale 1ns/1ps
`default_nettype none
module tb;
    reg clk, rst_n, ena;
    reg [7:0] ui_in, uio_in;
    wire [7:0] uo_out, uio_out, uio_oe;
    initial begin $dumpfile("tb.fst"); $dumpvars(0,tb); end
    `ifdef GL_TEST
    supply1 VPWR;
    supply0 VGND;
`endif
    tt_um_motion_tracker user_project(
`ifdef GL_TEST
        .VPWR(1'b1), .VGND(1'b0),
`endif
        .clk(clk),.rst_n(rst_n),.ena(ena),.ui_in(ui_in),.uio_in(uio_in),
        .uo_out(uo_out),.uio_out(uio_out),.uio_oe(uio_oe));
endmodule
`default_nettype wire
