// Top level: 50 MHz clock -> 640x480 @ 60 Hz VGA, pong (work in progress).
// Only wiring; the logic lives in the submodules:
//
//   vga_timing.v  pixel enable, counters, hsync/vsync, visible area, frame tick
//   ball.v        the bouncing ball, bounces between the walls
//   pattern.v     green walls at the top and bottom + the ball
//
// 3-bit colour: one pin per channel (r, g, b). Each pin needs a ~270 ohm
// series resistor.
module top (
    input  wire clk,      // 50 MHz
    output wire hsync,
    output wire vsync,
    output wire r,        // one pin per colour
    output wire g,
    output wire b
);
    wire [9:0] h_cnt, v_cnt;
    wire       pxl_en, vidon, frame_tick, in_circle;

    localparam integer WALL = 10;   // top/bottom wall thickness in pixels

    vga_timing timing (
        .clk        (clk),
        .pxl_en     (pxl_en),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .hsync      (hsync),
        .vsync      (vsync),
        .vidon      (vidon),
        .frame_tick (frame_tick)
    );

    // The ball bounces off the walls (top/bottom) and the screen sides
    ball #(.R(20), .SPEED(2),
           .X_MIN(0),    .X_MAX(640),
           .Y_MIN(WALL), .Y_MAX(480 - WALL)) circle (
        .clk        (clk),
        .frame_tick (frame_tick),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .in_circle  (in_circle)
    );

    pattern #(.WALL(WALL)) picture (
        .vidon      (vidon),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .in_circle  (in_circle),
        .r          (r),
        .g          (g),
        .b          (b)
    );
endmodule
