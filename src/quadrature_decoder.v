`timescale 1ns/1ps
`default_nettype none
// Forward convention: AB = 00,01,11,10,00.
module quadrature_decoder (
    input wire clk, rst_n, enable, ready, clear_position, clear_error,
    input wire [1:0] ab, mode,
    output reg [15:0] position,
    output reg direction, error_sticky, error_pulse,
    output wire valid_step
);
    reg [1:0] previous_ab;
    reg armed;
    reg forward, reverse;
    always @* begin
        forward = 0; reverse = 0;
        case ({previous_ab, ab})
            4'b0001, 4'b0111, 4'b1110, 4'b1000: forward = 1;
            4'b0010, 4'b1011, 4'b1101, 4'b0100: reverse = 1;
            default: begin forward = 0; reverse = 0; end
        endcase
    end
    assign valid_step = enable && ready && armed && (forward || reverse);
    wire invalid_step = enable && ready && armed && (previous_ab != ab) && !(forward || reverse);
    wire count_step = (mode == 2'd2) ||
                      (mode == 2'd1 && previous_ab[1] != ab[1]) ||
                      (mode == 2'd0 && !previous_ab[1] && ab[1]);
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            previous_ab <= 0; armed <= 0; position <= 0;
            direction <= 0; error_sticky <= 0; error_pulse <= 0;
        end else begin
            error_pulse <= invalid_step;
            if (!enable || !ready) armed <= 0;
            else begin previous_ab <= ab; armed <= 1; end
            if (clear_position) position <= 0;
            else if (valid_step && count_step)
                position <= forward ? position + 16'd1 : position - 16'd1;
            if (valid_step) direction <= forward;
            if (clear_error) error_sticky <= 0;
            else if (invalid_step) error_sticky <= 1;
        end
    end
endmodule
`default_nettype wire
