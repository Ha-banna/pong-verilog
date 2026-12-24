// Top level: 50 MHz clock -> 640x480 @ 60 Hz VGA test pattern.
// Self-contained (no submodules).
//
// 3-bit colour: one pin per channel (r, g, b), so at most 3 pins are
// driven high at the same time. Each pin needs a ~270 ohm series resistor.
//
// Top half (lines 0..239): 8 colour bars, 80 pixels each:
//   white, yellow, cyan, green, magenta, red, blue, black
//
// Bottom half: solid bands, lines 240..319 red, 320..399 green,
// 400..479 blue
//
// On top of that: a green circle (radius 20) that bounces around the screen.
module top_ref (
    input  wire       clk,      // 50 MHz
    output wire       hsync,
    output wire       vsync,
    output wire       r,        // one pin per colour (old LSB pins)
    output wire       g,
    output wire       b
);
    // 50 MHz -> 25 MHz pixel enable (high every second clk cycle)
    reg pxl_en = 1'b0;
    always @(posedge clk)
        pxl_en <= ~pxl_en;

    // Horizontal / vertical counters (power-up to 0, no reset)
    // H: 640 visible, 16 front porch, 96 sync, 48 back porch = 800
    // V: 480 visible, 10 front porch,  2 sync, 33 back porch = 525
    reg [9:0] h_cnt = 10'd0;
    reg [9:0] v_cnt = 10'd0;

    always @(posedge clk) begin
        if (pxl_en) begin
            if (h_cnt == 10'd799) begin
                h_cnt <= 10'd0;
                if (v_cnt == 10'd524)
                    v_cnt <= 10'd0;
                else
                    v_cnt <= v_cnt + 10'd1;
            end else begin
                h_cnt <= h_cnt + 10'd1;
            end
        end
    end

    // Active-low sync pulses, straight from the counters
    assign hsync = ~(h_cnt >= 10'd656 && h_cnt < 10'd752);
    assign vsync = ~(v_cnt >= 10'd490 && v_cnt < 10'd492);
    wire   vidon = (h_cnt < 10'd640) && (v_cnt < 10'd480);

    // ---------------- Moving circle ----------------
    localparam integer R     = 20;   // radius in pixels
    localparam integer SPEED = 2;    // pixels per frame (60 frames/s)

    reg [9:0] cx = 10'd320;          // centre, starts mid-screen
    reg [9:0] cy = 10'd240;
    reg       dir_x = 1'b1;          // 1 = moving right, 0 = left
    reg       dir_y = 1'b1;          // 1 = moving down,  0 = up

    // One pulse per frame, at the first blanking line (after the visible area)
    wire frame_tick = pxl_en && (h_cnt == 10'd0) && (v_cnt == 10'd480);

    always @(posedge clk) begin
        if (frame_tick) begin
            // X: bounce off the left/right edges
            if (dir_x) begin
                if (cx + R + SPEED >= 640) dir_x <= 1'b0;
                else                       cx <= cx + SPEED;
            end else begin
                if (cx < R + SPEED)        dir_x <= 1'b1;
                else                       cx <= cx - SPEED;
            end
            // Y: bounce off the top/bottom edges
            if (dir_y) begin
                if (cy + R + SPEED >= 480) dir_y <= 1'b0;
                else                       cy <= cy + SPEED;
            end else begin
                if (cy < R + SPEED)        dir_y <= 1'b1;
                else                       cy <= cy - SPEED;
            end
        end
    end

    // Is this pixel inside the circle?  dx^2 + dy^2 <= R^2
    wire signed [10:0] dx = $signed({1'b0, h_cnt}) - $signed({1'b0, cx});
    wire signed [10:0] dy = $signed({1'b0, v_cnt}) - $signed({1'b0, cy});
    wire        [21:0] dist2 = dx*dx + dy*dy;
    wire in_circle = (dist2 <= R*R);

    // Colour {r, g, b}: one bit per channel, so never more than 3 pins high.
    assign {r, g, b} =
        !vidon             ? 3'b000 :          // blanking
        in_circle          ? 3'b010 :          // circle: green
        (v_cnt < 10'd240)  ? (                 // top half: 8 colour bars
            (h_cnt < 10'd80)  ? 3'b111 :       // white
            (h_cnt < 10'd160) ? 3'b110 :       // yellow
            (h_cnt < 10'd240) ? 3'b011 :       // cyan
            (h_cnt < 10'd320) ? 3'b010 :       // green
            (h_cnt < 10'd400) ? 3'b101 :       // magenta
            (h_cnt < 10'd480) ? 3'b100 :       // red
            (h_cnt < 10'd560) ? 3'b001 :       // blue
                                3'b000 ) :     // black
        // bottom half: red, green and blue bands
        // (1 bit per channel = on/off only, so no brightness ramps)
        (v_cnt < 10'd320)  ? 3'b100 :          // red
        (v_cnt < 10'd400)  ? 3'b010 :          // green
                             3'b001;           // blue
endmodule
