// The ball: movement, collisions and missed balls.
//
// Once per frame_tick the ball moves SPEED_X pixels sideways and speed_y
// pixels up or down, then:
//   - top/bottom wall : bounces
//   - paddle          : bounces; where it hits sets the new angle. Near the
//                       paddle's centre is flat, near its ends is steep.
//   - left/right edge : point_r / point_l pulses for one clock, the ball
//                       goes back to the centre, waits SERVE_WAIT frames and
//                       is served towards the player who missed.
// The ball covers pixels cx-R..cx+R, cy-R..cy+R (round).
module ball #(
    parameter integer R          = 7,
    parameter integer SPEED_X    = 4,    // pixels per frame
    parameter integer X_MAX      = 720,  // screen width
    parameter integer Y_MIN      = 10,   // end of the top wall
    parameter integer Y_MAX      = 470,  // start of the bottom wall
    parameter integer FACE_L     = 34,   // first pixel right of the left paddle
    parameter integer FACE_R     = 686,  // first pixel of the right paddle
    parameter integer PADDLE_H   = 72,
    parameter integer SERVE_WAIT = 60    // frames
) (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire       hold,              // 1 = stay in the centre (game over)
    input  wire [9:0] paddle_l_y,        // top edges of the paddles
    input  wire [9:0] paddle_r_y,
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    output reg  [9:0] cx = X_MAX / 2,    // centre of the ball
    output reg  [9:0] cy = (Y_MIN + Y_MAX) / 2,
    output reg        dir_x = 1'b1,      // 1 = moving right
    output reg        point_l = 1'b0,    // left player scores
    output reg        point_r = 1'b0,    // right player scores
    output wire       in_ball
);
    reg       dir_y   = 1'b1;            // 1 = moving down
    reg [2:0] speed_y = 3'd2;
    reg [7:0] wait_cnt = SERVE_WAIT;

    // Where the ball would be after this frame (signed: may pass an edge)
    wire signed [11:0] x  = {2'b00, cx};
    wire signed [11:0] y  = {2'b00, cy};
    wire signed [11:0] sy = {9'd0, speed_y};
    wire signed [11:0] nx = dir_x ? x + SPEED_X : x - SPEED_X;
    wire signed [11:0] ny = dir_y ? y + sy : y - sy;

    // Paddle the ball is flying towards
    wire signed [11:0] pad_y = dir_x ? {2'b00, paddle_r_y} : {2'b00, paddle_l_y};

    // The ball hits a paddle only when it crosses the paddle's face in this
    // frame, so a ball that is already past the face can't be saved.
    wire cross_l = !dir_x && (x - R >= FACE_L) && (nx - R <= FACE_L);
    wire cross_r =  dir_x && (x + R <  FACE_R) && (nx + R >= FACE_R - 1);
    wire level   = (ny + R >= pad_y) && (ny - R < pad_y + PADDLE_H);
    wire hit     = (cross_l || cross_r) && level;

    // Distance from the paddle's centre
    wire signed [11:0] off     = ny - (pad_y + PADDLE_H / 2);
    wire signed [11:0] off_abs = (off < 0) ? -off : off;

    wire miss_l = (nx - R <= 0);
    wire miss_r = (nx + R >= X_MAX - 1);

    always @(posedge clk) begin
        point_l <= 1'b0;
        point_r <= 1'b0;
        if (frame_tick) begin
            if (hold) begin
                wait_cnt <= SERVE_WAIT;
            end else if (wait_cnt != 0) begin
                wait_cnt <= wait_cnt - 8'd1;
            end else if (miss_l || miss_r) begin
                point_l  <= miss_r;
                point_r  <= miss_l;
                cx       <= X_MAX / 2;
                cy       <= (Y_MIN + Y_MAX) / 2;
                speed_y  <= 3'd2;
                wait_cnt <= SERVE_WAIT;
            end else begin
                cx <= nx[9:0];
                cy <= ny[9:0];
                if (hit) begin
                    cx      <= dir_x ? FACE_R - 1 - R : FACE_L + R;
                    dir_x   <= ~dir_x;
                    dir_y   <= (off >= 0);
                    speed_y <= (off_abs < PADDLE_H / 6) ? 3'd1 :
                               (off_abs < PADDLE_H / 3) ? 3'd3 : 3'd5;
                end
                // Walls last: they win over the paddle's choice of direction
                if (ny - R <= Y_MIN) begin
                    cy    <= Y_MIN + R;
                    dir_y <= 1'b1;
                end else if (ny + R >= Y_MAX - 1) begin
                    cy    <= Y_MAX - 1 - R;
                    dir_y <= 1'b0;
                end
            end
        end
    end

    // Drawing: dx^2 + dy^2 <= R^2
    wire signed [10:0] dx = $signed({1'b0, h_cnt}) - $signed({1'b0, cx});
    wire signed [10:0] dy = $signed({1'b0, v_cnt}) - $signed({1'b0, cy});
    wire        [21:0] dist2 = dx*dx + dy*dy;
    assign in_ball = (dist2 <= R*R);
endmodule
