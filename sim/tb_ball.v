// Unit test for ball.v: puts the ball at a chosen place and checks what the
// next frame does (walls, paddles, angles, points, serve).
//   iverilog -o sim/tb_ball.vvp sim/tb_ball.v ball.v && vvp sim/tb_ball.vvp
`timescale 1ns/1ps
module tb_ball;
    reg clk = 0; always #10 clk = ~clk;
    reg frame_tick = 0;
    reg [9:0] ly = 200, ry = 200;       // paddles cover lines 200..271
    wire [9:0] cx, cy;
    wire dir_x, point_l, point_r, in_ball;
    ball dut (.clk(clk), .frame_tick(frame_tick), .hold(1'b0), .paddle_l_y(ly), .paddle_r_y(ry),
              .h_cnt(10'd0), .v_cnt(10'd0), .cx(cx), .cy(cy), .dir_x(dir_x),
              .point_l(point_l), .point_r(point_r), .in_ball(in_ball));

    integer errors = 0, i, nl = 0, nr = 0;
    always @(negedge clk) begin nl = nl + point_l; nr = nr + point_r; end

    task put(input integer x, input integer y, input dx, input dy, input integer sy);
        begin
            @(negedge clk); #1;
            dut.cx = x; dut.cy = y; dut.dir_x = dx; dut.dir_y = dy;
            dut.speed_y = sy; dut.wait_cnt = 0;
            nl = 0; nr = 0;
        end
    endtask
    task frame; begin
        @(negedge clk) frame_tick = 1;
        @(negedge clk) frame_tick = 0;
        repeat (3) @(negedge clk);
    end endtask
    task expect_ball(input [8*34:1] what, input integer x, input integer y,
                     input dx, input dy, input integer sy);
        if (cx !== x || cy !== y || dir_x !== dx || dut.dir_y !== dy || dut.speed_y !== sy) begin
            errors = errors + 1;
            $display("FAIL %0s: (%0d,%0d) dx=%b dy=%b sy=%0d, expected (%0d,%0d) dx=%b dy=%b sy=%0d",
                     what, cx, cy, dir_x, dut.dir_y, dut.speed_y, x, y, dx, dy, sy);
        end else $display("ok   %0s", what);
    endtask
    task expect_points(input [8*34:1] what, input integer l, input integer r);
        if (nl !== l || nr !== r) begin
            errors = errors + 1;
            $display("FAIL %0s: points %0d/%0d, expected %0d/%0d", what, nl, nr, l, r);
        end else $display("ok   %0s", what);
    endtask

    initial begin
        // Flies straight in the open
        put(300, 200, 1, 1, 2); frame; expect_ball("free flight", 304, 202, 1, 1, 2);
        // Walls (inside is 10..469, R = 7)
        put(300,  19, 1, 0, 5); frame; expect_ball("top wall",    304,  17, 1, 1, 5);
        put(300, 460, 0, 1, 5); frame; expect_ball("bottom wall", 296, 462, 0, 0, 5);
        // Paddles: centre = line 236
        put( 43, 235, 0, 1, 1); frame; expect_ball("left paddle, centre",   41, 236, 1, 1, 1);
        put(677, 235, 1, 1, 1); frame; expect_ball("right paddle, centre", 678, 236, 0, 1, 1);
        put(677, 218, 1, 1, 1); frame; expect_ball("right paddle, upper",  678, 219, 0, 0, 3);
        put( 43, 264, 0, 1, 1); frame; expect_ball("left paddle, low end",  41, 265, 1, 1, 5);
        // Just touching the ends, and just missing them
        put( 43, 194, 0, 0, 1); frame; expect_ball("left paddle, top corner", 41, 193, 1, 0, 5);
        put( 43, 193, 0, 0, 1); frame; expect_ball("just above the paddle",   39, 192, 0, 0, 1);
        put( 43, 277, 0, 1, 1); frame; expect_ball("left paddle, low corner", 41, 278, 1, 1, 5);
        put( 43, 278, 0, 1, 1); frame; expect_ball("just below the paddle",   39, 279, 0, 1, 1);
        // Already behind the face: no late save
        put( 36, 236, 0, 1, 1); frame; expect_ball("behind the paddle", 32, 237, 0, 1, 1);
        // Paddle at the wall: ball must leave the wall
        ly = 10;
        put( 43,  18, 0, 0, 1); frame; expect_ball("paddle + top wall corner", 41, 17, 1, 1, 5);
        ly = 200;
        // Points: one pulse, back to the centre, served to the loser
        put( 10, 100, 0, 1, 3); frame; expect_ball("miss left",  360, 240, 0, 1, 2);
        expect_points("point for the right player", 0, 1);
        for (i = 0; i < 60; i = i + 1) frame;
        expect_ball("waits 60 frames", 360, 240, 0, 1, 2);
        frame; expect_ball("then serves", 356, 242, 0, 1, 2);
        expect_points("still only one point", 0, 1);
        put(710, 100, 1, 0, 3); frame; expect_ball("miss right", 360, 240, 1, 0, 2);
        expect_points("point for the left player", 1, 0);

        if (errors == 0) $display("PASS"); else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
