// Picture: picks the colour {r, g, b} of the current pixel.
// Screen is 720x480.
//
// Top half (lines 0..239): 8 colour bars, 90 pixels each:
//   white, yellow, cyan, green, magenta, red, blue, black
// Bottom half: solid bands, lines 240..319 red, 320..399 green,
// 400..479 blue.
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
        (v_cnt < 10'd240)  ? (                 // top half: 8 colour bars
            (h_cnt < 10'd90)  ? 3'b111 :       // white
            (h_cnt < 10'd180) ? 3'b110 :       // yellow
            (h_cnt < 10'd270) ? 3'b011 :       // cyan
            (h_cnt < 10'd360) ? 3'b010 :       // green
            (h_cnt < 10'd450) ? 3'b101 :       // magenta
            (h_cnt < 10'd540) ? 3'b100 :       // red
            (h_cnt < 10'd630) ? 3'b001 :       // blue
                                3'b000 ) :     // black
        (v_cnt < 10'd320)  ? 3'b100 :          // red
        (v_cnt < 10'd400)  ? 3'b010 :          // green
                             3'b001;           // blue
endmodule
