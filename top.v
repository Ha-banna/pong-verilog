// Top level: 50 MHz board clock -> pong on 720x480 @ 59.94 Hz VGA.
// Only wiring and the output registers; the logic lives in the submodules:
//
//   pll_27.v       PLL (Quartus ALTPLL): 50 MHz x 27 / 50 = 27 MHz pixel clock
//   vga_timing.v   counters, hsync/vsync, visible area, frame tick
//   pong.v         the game: paddle.v, ball.v, score.v, digit.v, pattern.v
//   auto_player.v  moves the paddles until the buttons are connected
//
// 3-bit colour: one pin per channel (r, g, b). Each pin needs a ~270 ohm
// series resistor.
module top (
    input  wire clk,      // 50 MHz
    output reg  hsync = 1'b1,
    output reg  vsync = 1'b1,
    output reg  r = 1'b0, // one pin per colour
    output reg  g = 1'b0,
    output reg  b = 1'b0
);
    wire       pclk;              // 27 MHz pixel clock
    wire [9:0] h_cnt, v_cnt;
    wire       hsync_c, vsync_c, r_c, g_c, b_c;
    wire       vidon, frame_tick;
    wire       up_l, down_l, up_r, down_r;
    wire [9:0] ball_y, paddle_l_y, paddle_r_y;

    pll_27 pll (
        .areset (1'b0),
        .inclk0 (clk),
        .c0     (pclk),
        .locked ()                  // not used
    );

    vga_timing timing (           // defaults = 720x480 @ 59.94 Hz
        .pclk       (pclk),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .hsync      (hsync_c),
        .vsync      (vsync_c),
        .vidon      (vidon),
        .frame_tick (frame_tick)
    );

    // Replace these two with buttons later
    auto_player player_l (
        .clk(pclk), .frame_tick(frame_tick),
        .ball_y(ball_y), .paddle_y(paddle_l_y), .up(up_l), .down(down_l)
    );
    auto_player player_r (
        .clk(pclk), .frame_tick(frame_tick),
        .ball_y(ball_y), .paddle_y(paddle_r_y), .up(up_r), .down(down_r)
    );

    pong game (
        .clk(pclk), .frame_tick(frame_tick), .vidon(vidon),
        .h_cnt(h_cnt), .v_cnt(v_cnt),
        .up_l(up_l), .down_l(down_l), .up_r(up_r), .down_r(down_r),
        .ball_y(ball_y),
        .paddle_l_y(paddle_l_y), .paddle_r_y(paddle_r_y),
        .r(r_c), .g(g_c), .b(b_c)
    );

    // Output registers: the pins change once per pixel, without glitches.
    // All five are delayed by the same one clock, so they stay aligned.
    always @(posedge pclk)
        {hsync, vsync, r, g, b} <= {hsync_c, vsync_c, r_c, g_c, b_c};
endmodule
