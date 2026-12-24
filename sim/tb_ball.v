// Unit test for ball.v on the 720x480 screen (WALL = 0: no walls, as in top.v).
// frame_tick is pulsed every 4 clocks, so 2000 "frames" take no time.
// Checks: the ball never enters the walls or leaves the screen, and it
// bounces off the top wall, the bottom wall and both sides.
//   iverilog -o sim/tb_ball.vvp sim/tb_ball.v ball.v && vvp sim/tb_ball.vvp
`timescale 1ns/1ps
module tb_ball;
    localparam integer R = 20, WALL = 0;
    reg clk = 0; always #10 clk = ~clk;
    reg frame_tick = 0;
    wire in_circle;
    ball #(.R(R), .SPEED(2), .X_MIN(0), .X_MAX(720), .Y_MIN(WALL), .Y_MAX(480 - WALL), .X0(360), .Y0(240))
        dut (.clk(clk), .frame_tick(frame_tick), .h_cnt(10'd0), .v_cnt(10'd0), .in_circle(in_circle));

    integer i, errors = 0, top_b = 0, bot_b = 0, left_b = 0, right_b = 0;
    integer min_y = 999, max_y = 0, min_x = 999, max_x = 0;
    reg ldx = 1, ldy = 1;
    initial begin
        for (i = 0; i < 2000; i = i + 1) begin
            @(negedge clk) frame_tick = 1;
            @(negedge clk) frame_tick = 0;
            @(negedge clk);
            if (dut.cy - R < WALL || dut.cy + R > 480 - WALL || dut.cx < R || dut.cx + R > 720) begin
                errors = errors + 1;
                if (errors < 5) $display("ERROR frame %0d: ball at (%0d,%0d) touches a wall/edge", i, dut.cx, dut.cy);
            end
            if (ldy && !dut.dir_y) bot_b = bot_b + 1;
            if (!ldy && dut.dir_y) top_b = top_b + 1;
            if (ldx && !dut.dir_x) right_b = right_b + 1;
            if (!ldx && dut.dir_x) left_b = left_b + 1;
            ldx = dut.dir_x; ldy = dut.dir_y;
            if (dut.cy < min_y) min_y = dut.cy; if (dut.cy > max_y) max_y = dut.cy;
            if (dut.cx < min_x) min_x = dut.cx; if (dut.cx > max_x) max_x = dut.cx;
        end
        $display("ball centre x %0d..%0d, y %0d..%0d (edges y %0d..%0d, walls end at %0d / start at %0d)",
                 min_x, max_x, min_y, max_y, min_y - R, max_y + R, WALL, 480 - WALL);
        $display("bounces: top wall %0d, bottom wall %0d, left %0d, right %0d", top_b, bot_b, left_b, right_b);
        if (errors == 0 && top_b > 0 && bot_b > 0 && left_b > 0 && right_b > 0) $display("PASS");
        else $display("FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
