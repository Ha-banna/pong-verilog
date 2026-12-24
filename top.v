// Top level: 50 MHz board clock -> 720x480 @ 59.94 Hz VGA.
//
//   pll_27.v      PLL (Quartus ALTPLL): 50 MHz x 27 / 50 = 27 MHz pixel clock
//   vga_timing.v  pixel counters, hsync/vsync, visible area
//   pattern.v     the picture (now a half green test screen)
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
    wire [9:0] h_cnt, v_cnt;
    wire       vidon;

    pll_27 pll (
        .areset (1'b0),
        .inclk0 (clk),
        .c0     (pclk),
        .locked ()                  // not used
    );

    vga_timing timing (           // defaults = 720x480 @ 59.94 Hz
        .pclk  (pclk),
        .h_cnt (h_cnt),
        .v_cnt (v_cnt),
        .hsync (hsync),
        .vsync (vsync),
        .vidon (vidon)
    );

    pattern picture (
        .vidon (vidon),
        .h_cnt (h_cnt),
        .v_cnt (v_cnt),
        .r     (r),
        .g     (g),
        .b     (b)
    );
endmodule
