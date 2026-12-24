// Stand-in for a player until the buttons are connected: the paddle
// follows the ball. It only moves in 2 of every 3 frames, so it is slow
// enough to miss sometimes.
module auto_player #(
    parameter integer PADDLE_H = 72
) (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire [9:0] ball_y,       // centre of the ball
    input  wire [9:0] paddle_y,     // top edge of the paddle
    output wire       up,
    output wire       down
);
    localparam integer DEAD = 8;    // close enough: don't jitter

    reg  [1:0] cnt = 2'd0;          // 0, 1, 2, 0, 1, 2, ...
    wire       active = (cnt != 2'd0);
    always @(posedge clk)
        if (frame_tick) cnt <= (cnt == 2'd2) ? 2'd0 : cnt + 2'd1;

    assign up   = active && (ball_y + DEAD < paddle_y + PADDLE_H / 2);
    assign down = active && (ball_y > paddle_y + PADDLE_H / 2 + DEAD);
endmodule
