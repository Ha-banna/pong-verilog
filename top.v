// Top level: 50 MHz board clock -> 720x480 @ 59.94 Hz VGA test pattern.
// Only wiring; the logic lives in the submodules:
//
//   pll_27.v      PLL (Quartus ALTPLL): 50 MHz x 27 / 50 = 27 MHz pixel clock
//   vga_timing.v  counters, hsync/vsync, visible area, frame tick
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
    wire       pclk;              // 27 MHz pixel clock
    wire       pll_locked;        // 1 once the PLL is stable (not used yet)
    wire [9:0] h_cnt, v_cnt;
    wire       vidon, frame_tick, in_circle;

    pll_27 pll (
        .areset (1'b0),
        .inclk0 (clk),
        .c0     (pclk),
        .locked (pll_locked)
    );

    vga_timing timing (           // defaults = 720x480 @ 59.94 Hz
        .pclk       (pclk),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .hsync      (hsync),
        .vsync      (vsync),
        .vidon      (vidon),
        .frame_tick (frame_tick)
    );

    ball #(.R(20), .SPEED(2),
           .X_MIN(0), .X_MAX(720), .Y_MIN(0), .Y_MAX(480),
           .X0(360),  .Y0(240)) circle (
        .clk        (pclk),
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
