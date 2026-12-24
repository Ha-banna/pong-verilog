// Test picture: left half green, right half black.
// Screen is 720x480.
module pattern (
    input  wire       vidon,        // 1 inside the visible area
    input  wire [9:0] h_cnt,        // current pixel
    input  wire [9:0] v_cnt,        // current line (not used by this picture)
    output wire       r,
    output wire       g,
    output wire       b
);
    assign {r, g, b} = (vidon && h_cnt < 360) ? 3'b010 : 3'b000;
endmodule
