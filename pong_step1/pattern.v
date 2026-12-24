// Picture: picks the colour {r, g, b} of the current pixel.
//
// Pong, step 1: everything green on a black background.
//   - a wall WALL pixels thick along the top and the bottom of the screen
//   - the ball (in_circle) on top
// Black during blanking.
module pattern #(
    parameter [9:0] WALL = 10'd10       // wall thickness in pixels
) (
    input  wire       vidon,            // 1 inside the visible area
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    input  wire       in_circle,
    output wire       r,
    output wire       g,
    output wire       b
);
    localparam [2:0] GREEN = 3'b010;
    localparam [2:0] BLACK = 3'b000;

    wire in_wall = (v_cnt < WALL) || (v_cnt >= 10'd480 - WALL);

    assign {r, g, b} = (vidon && (in_wall || in_circle)) ? GREEN : BLACK;
endmodule
