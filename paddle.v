// One paddle: a rectangle W x H pixels at a fixed x position.
//
// Moves SPEED pixels per frame while up or down is 1 and stops at the
// walls (Y_MIN..Y_MAX). up/down come from whoever plays: auto_player.v for
// now, buttons later.
module paddle #(
    parameter integer X     = 24,   // left edge
    parameter integer W     = 10,
    parameter integer H     = 72,
    parameter integer SPEED = 4,    // pixels per frame
    parameter integer Y_MIN = 10,   // first line the paddle may use
    parameter integer Y_MAX = 470   // first line below its range
) (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire       up,
    input  wire       down,
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    output reg  [9:0] y = (Y_MIN + Y_MAX - H) / 2,  // top edge
    output wire       in_paddle
);
    always @(posedge clk) begin
        if (frame_tick) begin
            if (up && !down)
                y <= (y < Y_MIN + SPEED) ? Y_MIN : y - SPEED;
            else if (down && !up)
                y <= (y + H + SPEED > Y_MAX) ? Y_MAX - H : y + SPEED;
        end
    end

    assign in_paddle = (h_cnt >= X) && (h_cnt < X + W) &&
                       (v_cnt >= y) && (v_cnt < y + H);
endmodule
