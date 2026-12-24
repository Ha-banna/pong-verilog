// Picture: picks the colour {r, g, b} of the current pixel.
// Things listed first are drawn on top. Black during blanking.
module pattern #(
    parameter integer X_MAX = 720,
    parameter integer Y_MIN = 10,   // end of the top wall
    parameter integer Y_MAX = 470   // start of the bottom wall
) (
    input  wire       vidon,        // 1 inside the visible area
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    input  wire       in_ball,
    input  wire       in_paddle_l,
    input  wire       in_paddle_r,
    input  wire       in_score,
    output wire       r,
    output wire       g,
    output wire       b
);
    wire in_wall = (v_cnt < Y_MIN) || (v_cnt >= Y_MAX);
    // Dashed centre line: 4 pixels wide, 16 lines on, 16 lines off
    wire in_net  = (h_cnt >= X_MAX/2 - 2) && (h_cnt < X_MAX/2 + 2) && !v_cnt[4];

    assign {r, g, b} =
        !vidon      ? 3'b000 :      // blanking
        in_ball     ? 3'b110 :      // yellow
        in_paddle_l ? 3'b011 :      // cyan
        in_paddle_r ? 3'b101 :      // magenta
        in_wall     ? 3'b010 :      // green
        in_score    ? 3'b111 :      // white
        in_net      ? 3'b111 :      // white
                      3'b000;       // background
endmodule
