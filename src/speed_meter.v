`timescale 1ns/1ps
`default_nettype none
// Unsigned count of valid X4 transitions in each window, independent of mode.
module speed_meter (
    input wire clk, rst_n, enable, valid_step,
    input wire [15:0] window_length,
    output reg [15:0] speed,
    output reg speed_valid
);
    reg [15:0] elapsed, events;
    wire [15:0] length = (window_length == 0) ? 16'd1 : window_length;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin elapsed <= 0; events <= 0; speed <= 0; speed_valid <= 0; end
        else if (!enable) begin elapsed <= 0; events <= 0; speed <= 0; speed_valid <= 0; end
        else if (elapsed == length - 16'd1) begin
            speed <= events + {15'b0, valid_step};
            speed_valid <= 1; elapsed <= 0; events <= 0;
        end else begin
            elapsed <= elapsed + 16'd1;
            if (valid_step) events <= events + 16'd1;
        end
    end
endmodule
`default_nettype wire
