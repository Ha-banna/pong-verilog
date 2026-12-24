// Picture: everything is white on black.
module pattern #(
    parameter integer X_MAX = 720,
    parameter integer Y_MIN = 10,       // end of the top wall
    parameter integer Y_MAX = 470       // start of the bottom wall
) (
    input  wire       vidon,            // 1 inside the visible area
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    input  wire       in_ball,
    input  wire       in_paddle,
    input  wire       in_score,
    output wire       r,
    output wire       g,
    output wire       b
);
    wire in_wall = (v_cnt < Y_MIN) || (v_cnt >= Y_MAX);
    // Dashed centre line: 4 pixels wide, 16 lines on, 16 lines off
    wire in_net  = (h_cnt >= X_MAX/2 - 2) && (h_cnt < X_MAX/2 + 2) && !v_cnt[4];

    wire on = vidon && (in_ball || in_paddle || in_score || in_wall || in_net);
    assign {r, g, b} = {3{on}};
endmodule
