// Picture: picks the colour {r, g, b} of the current pixel.
// Screen is 720x480.
//
// Same 8 bars as the colour bar design (90 pixels each), but full height and
// with other colours: the first 4 are green, the last 4 white.
// The green circle is drawn on top; everything is black during blanking.
// One bit per channel, so never more than 3 pins high.
module pattern (
    input  wire       vidon,        // 1 inside the visible area
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    input  wire       in_circle,
    output wire       r,
    output wire       g,
    output wire       b
);
    assign {r, g, b} =
        !vidon             ? 3'b000 :          // blanking
        in_circle          ? 3'b010 :          // circle: green
        (h_cnt < 10'd90)   ? 3'b010 :          // left half: green
        (h_cnt < 10'd180)  ? 3'b010 :
        (h_cnt < 10'd270)  ? 3'b010 :
        (h_cnt < 10'd360)  ? 3'b010 :
        (h_cnt < 10'd450)  ? 3'b111 :          // right half: white
        (h_cnt < 10'd540)  ? 3'b111 :
        (h_cnt < 10'd630)  ? 3'b111 :
                             3'b111;
endmodule
