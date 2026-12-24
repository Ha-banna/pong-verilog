// A circle that bounces around inside a box (by default the 640x480 screen).
//
// Moves SPEED pixels per frame in x and y (once per frame_tick) and turns
// around at the box edges X_MIN..X_MAX, Y_MIN..Y_MAX.
// in_circle is 1 when the current pixel (h_cnt, v_cnt) is inside the
// circle: dx^2 + dy^2 <= R^2.
module ball #(
    parameter integer R     = 20,   // radius in pixels
    parameter integer SPEED = 2,    // pixels per frame (60 frames/s)
    parameter integer X_MIN = 0,    // box the ball bounces in
    parameter integer X_MAX = 640,
    parameter integer Y_MIN = 0,
    parameter integer Y_MAX = 480,
    parameter integer X0    = 320,  // start position (centre of the ball)
    parameter integer Y0    = 240
) (
    input  wire       clk,          // pixel clock
    input  wire       frame_tick,   // one pulse per frame
    input  wire [9:0] h_cnt,        // current pixel
    input  wire [9:0] v_cnt,
    output wire       in_circle
);
    reg [9:0] cx = X0;               // centre, starts at (X0, Y0)
    reg [9:0] cy = Y0;
    reg       dir_x = 1'b1;          // 1 = moving right, 0 = left
    reg       dir_y = 1'b1;          // 1 = moving down,  0 = up

    always @(posedge clk) begin
        if (frame_tick) begin
            // X: bounce off the left/right edges
            if (dir_x) begin
                if (cx + R + SPEED >= X_MAX) dir_x <= 1'b0;
                else                       cx <= cx + SPEED;
            end else begin
                if (cx < X_MIN + R + SPEED) dir_x <= 1'b1;
                else                       cx <= cx - SPEED;
            end
            // Y: bounce off the top/bottom edges
            if (dir_y) begin
                if (cy + R + SPEED >= Y_MAX) dir_y <= 1'b0;
                else                       cy <= cy + SPEED;
            end else begin
                if (cy < Y_MIN + R + SPEED) dir_y <= 1'b1;
                else                       cy <= cy - SPEED;
            end
        end
    end

    wire signed [10:0] dx = $signed({1'b0, h_cnt}) - $signed({1'b0, cx});
    wire signed [10:0] dy = $signed({1'b0, v_cnt}) - $signed({1'b0, cy});
    wire        [21:0] dist2 = dx*dx + dy*dy;
    assign in_circle = (dist2 <= R*R);
endmodule
