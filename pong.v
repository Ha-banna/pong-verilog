// The game: two paddles, ball, score and picture. Only wiring and layout.
// Everything moves on frame_tick; the colour is for pixel (h_cnt, v_cnt).
module pong (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire       vidon,
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    input  wire       up_l, down_l,     // left player, 1 = pressed
    input  wire       up_r, down_r,     // right player
    output wire       r,
    output wire       g,
    output wire       b
);
    localparam integer X_MAX = 720, Y_MAX = 480;
    localparam integer WALL  = 10;                      // wall thickness
    localparam integer PAD_W = 10, PAD_H = 72;
    localparam integer PAD_L_X = 24;                    // paddle to screen edge
    localparam integer PAD_R_X = X_MAX - PAD_L_X - PAD_W;

    wire [9:0] paddle_l_y, paddle_r_y;
    wire [7:0] score_l, score_r;                        // two digits each
    wire       point_l, point_r, game_over, show_l, show_r;
    wire       in_ball, in_paddle_l, in_paddle_r;
    wire       in_l10, in_l1, in_r10, in_r1;            // digits: tens, ones

    paddle #(.X(PAD_L_X), .W(PAD_W), .H(PAD_H), .Y_MIN(WALL), .Y_MAX(Y_MAX - WALL)) left (
        .clk(clk), .frame_tick(frame_tick), .up(up_l), .down(down_l),
        .h_cnt(h_cnt), .v_cnt(v_cnt), .y(paddle_l_y), .in_paddle(in_paddle_l)
    );

    paddle #(.X(PAD_R_X), .W(PAD_W), .H(PAD_H), .Y_MIN(WALL), .Y_MAX(Y_MAX - WALL)) right (
        .clk(clk), .frame_tick(frame_tick), .up(up_r), .down(down_r),
        .h_cnt(h_cnt), .v_cnt(v_cnt), .y(paddle_r_y), .in_paddle(in_paddle_r)
    );

    ball #(.X_MAX(X_MAX), .Y_MIN(WALL), .Y_MAX(Y_MAX - WALL),
           .FACE_L(PAD_L_X + PAD_W), .FACE_R(PAD_R_X), .PADDLE_H(PAD_H)) the_ball (
        .clk(clk), .frame_tick(frame_tick), .hold(game_over),
        .paddle_l_y(paddle_l_y), .paddle_r_y(paddle_r_y),
        .h_cnt(h_cnt), .v_cnt(v_cnt),
        .cx(), .cy(), .dir_x(),
        .point_l(point_l), .point_r(point_r), .in_ball(in_ball)
    );

    score points (
        .clk(clk), .frame_tick(frame_tick), .point_l(point_l), .point_r(point_r),
        .any_button(up_l || down_l || up_r || down_r),
        .score_l(score_l), .score_r(score_r),
        .game_over(game_over), .show_l(show_l), .show_r(show_r)
    );

    // Digits are 28 pixels wide, 8 pixels apart, 60 pixels from the centre
    digit #(.X(X_MAX/2 - 124), .Y(32)) digit_l10 (
        .value(score_l[7:4]), .h_cnt(h_cnt), .v_cnt(v_cnt), .in_digit(in_l10)
    );
    digit #(.X(X_MAX/2 - 88), .Y(32)) digit_l1 (
        .value(score_l[3:0]), .h_cnt(h_cnt), .v_cnt(v_cnt), .in_digit(in_l1)
    );
    digit #(.X(X_MAX/2 + 60), .Y(32)) digit_r10 (
        .value(score_r[7:4]), .h_cnt(h_cnt), .v_cnt(v_cnt), .in_digit(in_r10)
    );
    digit #(.X(X_MAX/2 + 96), .Y(32)) digit_r1 (
        .value(score_r[3:0]), .h_cnt(h_cnt), .v_cnt(v_cnt), .in_digit(in_r1)
    );

    pattern #(.X_MAX(X_MAX), .Y_MIN(WALL), .Y_MAX(Y_MAX - WALL)) picture (
        .vidon(vidon), .h_cnt(h_cnt), .v_cnt(v_cnt),
        .in_ball(in_ball), .in_paddle(in_paddle_l || in_paddle_r),
        .in_score(((in_l10 || in_l1) && show_l) || ((in_r10 || in_r1) && show_r)),
        .r(r), .g(g), .b(b)
    );
endmodule
