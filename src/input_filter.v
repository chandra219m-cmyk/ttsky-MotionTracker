`timescale 1ns/1ps
`default_nettype none
// Synchronize each asynchronous input, then qualify the AB pair.
module input_filter (
    input wire clk, rst_n, enable,
    input wire [1:0] enc_ab,
    input wire [3:0] filter_len,
    output reg [1:0] filtered_ab,
    output reg ready
);
    reg [1:0] sync1, sync2;
    reg [1:0] warmup;
    reg [1:0] candidate;
    reg [3:0] stable_count;
    wire [3:0] threshold = (filter_len == 0) ? 4'd1 : filter_len;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin sync1 <= 0; sync2 <= 0; end
        else begin sync1 <= enc_ab; sync2 <= sync1; end
    end
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            warmup <= 0; candidate <= 0; stable_count <= 0;
            filtered_ab <= 0; ready <= 0;
        end else if (!enable) begin
            warmup <= 0; candidate <= 0; stable_count <= 0;
            filtered_ab <= 0; ready <= 0;
        end else if (warmup != 2'd3) begin
            warmup <= warmup + 1'b1;
        end else if (threshold == 1) begin
            filtered_ab <= sync2; ready <= 1;
        end else if (ready && sync2 == filtered_ab) begin
            candidate <= sync2; stable_count <= 0;
        end else if (stable_count == 0 || sync2 != candidate) begin
            candidate <= sync2; stable_count <= 1;
        end else if (stable_count >= threshold - 1'b1) begin
            filtered_ab <= candidate; ready <= 1; stable_count <= 0;
        end else begin
            stable_count <= stable_count + 1'b1;
        end
    end
endmodule
`default_nettype wire
