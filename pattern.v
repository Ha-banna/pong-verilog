// Picture: two green paddles and a white ball on black. Nothing moves yet.
// Screen is 720x480.
module pattern (
    input  wire       vidon,        // 1 inside the visible area
    input  wire [9:0] h_cnt,        // current pixel
    input  wire [9:0] v_cnt,        // current line
    output wire       r,
    output wire       g,
    output wire       b
);
    // Paddles: 10 x 72 pixels, 24 pixels from the screen edge
    wire paddle_y = (v_cnt >= 204) && (v_cnt < 276);
    wire paddle_l = paddle_y && (h_cnt >= 24)  && (h_cnt < 34);
    wire paddle_r = paddle_y && (h_cnt >= 686) && (h_cnt < 696);

    // Ball: 12 x 12 pixels in the centre
    wire ball = (h_cnt >= 354) && (h_cnt < 366) &&
                (v_cnt >= 234) && (v_cnt < 246);

    assign {r, g, b} =
        !vidon                 ? 3'b000 :      // blanking
        ball                   ? 3'b111 :      // white
        (paddle_l || paddle_r) ? 3'b010 :      // green
                                 3'b000;       // background
endmodule
