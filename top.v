// Top level: 50 MHz board clock -> 720x480 @ 59.94 Hz VGA.
//
//   pll_27.v      PLL (Quartus ALTPLL): 50 MHz x 27 / 50 = 27 MHz pixel clock
//   vga_timing.v  pixel counters, hsync/vsync, visible area
//   pattern.v     the picture: two paddles and a ball
//
// 3-bit colour: one pin per channel (r, g, b). Each pin needs a ~270 ohm
// series resistor.
module top (
    input  wire clk,      // 50 MHz
    output reg  hsync,
    output reg  vsync,
    output reg  r,        // one pin per colour
    output reg  g,
    output reg  b
);
    wire       pclk;              // 27 MHz pixel clock
    wire [9:0] h_cnt, v_cnt;
    wire       vidon;
    wire       hsync_c, vsync_c, r_c, g_c, b_c;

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
        .hsync (hsync_c),
        .vsync (vsync_c),
        .vidon (vidon)
    );

    pattern picture (
        .vidon (vidon),
        .h_cnt (h_cnt),
        .v_cnt (v_cnt),
        .r     (r_c),
        .g     (g_c),
        .b     (b_c)
    );

    // Output registers: keep glitches off the VGA pins
    always @(posedge pclk)
        {hsync, vsync, r, g, b} <= {hsync_c, vsync_c, r_c, g_c, b_c};
endmodule
