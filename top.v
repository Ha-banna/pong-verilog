// Top level: 50 MHz board clock -> 720x480 @ 59.94 Hz VGA test pattern,
// shown from a frame buffer. Only wiring; the logic lives in the submodules:
//
//   pll_27.v       PLL (Quartus ALTPLL): 50 MHz x 27 / 50 = 27 MHz pixel clock
//   vga_timing.v   counters, hsync/vsync, visible area, frame tick
//   framebuffer.v  the stored picture (144 x 96 cells of 5x5 pixels)
//   ball.v         the bouncing green circle, drawn into the frame buffer
//   pattern.v      colour bars + bands, circle on top, drawn into the frame buffer
//
// The monitor does not receive our vsync, so both sync signals are sent on the
// hsync pin (composite sync) and the vsync pin is kept low.
//
// 3-bit colour: one pin per channel (r, g, b). Each pin needs a ~270 ohm
// series resistor.
module top (
    input  wire clk,      // 50 MHz
    output reg  hsync,    // composite sync
    output wire vsync,    // not used: always 0
    output wire r,        // one pin per colour
    output wire g,
    output wire b
);
    wire       pclk;              // 27 MHz pixel clock
    wire [9:0] h_cnt, v_cnt;      // pixel on the screen
    wire       csync_c, vidon_c, frame_tick;
    wire [9:0] draw_x, draw_y;    // pixel being drawn into the frame buffer
    wire [2:0] draw_rgb, rgb;
    wire       in_circle;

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
        .hsync      (),             // csync is used instead
        .vsync      (),
        .csync      (csync_c),
        .vidon      (vidon_c),
        .frame_tick (frame_tick)
    );

    // ---- Drawing: bars and ball, into the frame buffer
    ball #(.R(20), .SPEED(2),
           .X_MIN(0), .X_MAX(720), .Y_MIN(0), .Y_MAX(480),
           .X0(360),  .Y0(240)) circle (
        .clk        (pclk),
        .frame_tick (frame_tick),
        .h_cnt      (draw_x),
        .v_cnt      (draw_y),
        .in_circle  (in_circle)
    );

    pattern picture (
        .vidon      (1'b1),         // blanking is done below
        .h_cnt      (draw_x),
        .v_cnt      (draw_y),
        .in_circle  (in_circle),
        .r          (draw_rgb[2]),
        .g          (draw_rgb[1]),
        .b          (draw_rgb[0])
    );

    framebuffer fb (
        .clk        (pclk),
        .frame_tick (frame_tick),
        .draw_x     (draw_x),
        .draw_y     (draw_y),
        .draw_rgb   (draw_rgb),
        .h_cnt      (h_cnt),
        .v_cnt      (v_cnt),
        .rgb        (rgb)
    );

    // ---- Showing: the memory answers one clock late, so delay the sync
    // and blanking signals by one clock as well
    reg vidon = 1'b0;
    always @(posedge pclk) begin
        hsync <= csync_c;
        vidon <= vidon_c;
    end
    assign vsync = 1'b0;
    assign {r, g, b} = vidon ? rgb : 3'b000;
endmodule
