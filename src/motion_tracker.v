`timescale 1ns/1ps
`default_nettype none
module motion_tracker (
    input wire clk, rst_n, ena,
    input wire [1:0] enc_ab,
    input wire [3:0] addr,
    input wire wr, snapshot,
    input wire [7:0] wdata,
    output reg [7:0] rdata
);
    reg enabled;
    reg [1:0] mode;
    reg [3:0] filter_len;
    reg [15:0] window_length;
    wire active = ena && enabled;
    wire write = ena && wr;
    wire clear_position = write && !enabled && addr == 4'd4 && wdata[0];
    wire clear_error = write && !enabled && addr == 4'd4 && wdata[1];
    wire [1:0] ab;
    wire ready, valid_step, direction, error_sticky, error_pulse, speed_valid;
    wire [15:0] position, speed;
    reg [15:0] position_snap, speed_snap;
    reg [7:0] status_snap;
    input_filter u_filter(clk,rst_n,active,enc_ab,filter_len,ab,ready);
    quadrature_decoder u_decoder(clk,rst_n,active,ready,clear_position,clear_error,
                                ab,mode,position,direction,error_sticky,error_pulse,valid_step);
    speed_meter u_speed(clk,rst_n,active && ready,valid_step,window_length,speed,speed_valid);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            enabled <= 0; mode <= 2; filter_len <= 1; window_length <= 16'd1000;
            position_snap <= 0; speed_snap <= 0; status_snap <= 0;
        end else begin
            if (!ena) enabled <= 0;
            else if (write) begin
                if (addr == 0) begin
                    enabled <= wdata[0];
                    if (!enabled && wdata[2:1] != 2'd3) mode <= wdata[2:1];
                end else if (!enabled) begin
                    case (addr)
                        1: filter_len <= wdata[3:0];
                        2: window_length[7:0] <= wdata;
                        3: window_length[15:8] <= wdata;
                        default: ;
                    endcase
                end
            end
            if (ena && snapshot) begin
                position_snap <= position; speed_snap <= speed;
                status_snap <= {3'b000,ready,speed_valid,error_sticky,direction,active};
            end
        end
    end
    always @* begin
        rdata = 0;
        if (ena && rst_n) begin
            case (addr)
                0: rdata = {5'b0,mode,enabled};
                1: rdata = {4'b0,filter_len};
                2: rdata = window_length[7:0];
                3: rdata = window_length[15:8];
                5: rdata = position_snap[7:0];
                6: rdata = position_snap[15:8];
                7: rdata = speed_snap[7:0];
                8: rdata = speed_snap[15:8];
                9: rdata = status_snap;
                default: rdata = 0;
            endcase
        end
    end
endmodule
`default_nettype wire
