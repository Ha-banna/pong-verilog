// Top level: 50 MHz clock -> 640x480 @ 60 Hz VGA test pattern.
// Only wiring; the logic lives in the submodules:
//
//   vga_timing.v  pixel enable, counters, hsync/vsync, visible area, frame tick
//   ball.v        the bouncing green circle
//   pattern.v     colour bars + bands, circle on top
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

    ball #(.R(20), .SPEED(2)) circle (
        .clk        (clk),
        .frame_tick (frame_tick),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .in_circle  (in_circle)
    );

    pattern picture (
        .vidon      (vidon),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .in_circle  (in_circle),
        .r          (r),
        .g          (g),
        .b          (b)
    );
endmodule
