// Plays 60000 frames (about 17 minutes) of pong with two simple robot players.
// frame_tick comes every 4 clocks, so this is fast. Checks on every frame that
// ball and paddles stay in the field and that the score follows the points.
// At the end of a game: nothing may change until a new button press after one
// second, and then a new game must start at 0 : 0.
// The first game starts at 95 : 95 so that its end is reached quickly.
//   iverilog -o sim/tb_pong.vvp sim/tb_pong.v pong.v paddle.v ball.v score.v digit.v pattern.v
//   vvp sim/tb_pong.vvp
`timescale 1ns/1ps
module tb_pong;
    reg clk = 0; always #10 clk = ~clk;
    reg tick = 0, extra = 0;
    reg ul = 0, dl = 0, ur = 0, dr = 0;
    wire r, g, b;
    pong dut (.clk(clk), .frame_tick(tick), .vidon(1'b1), .h_cnt(10'd0), .v_cnt(10'd0),
              .up_l(ul), .down_l(dl), .up_r(ur), .down_r(dr), .r(r), .g(g), .b(b));

    integer i, errors = 0, hits = 0, pts_l = 0, pts_r = 0, games = 0, sl = 0, sr = 0, over = 0;
    integer ball, mid_l, mid_r;
    reg last_right = 1, right, go;
    task fail(input [8*30:1] what); begin
        errors = errors + 1;
        if (errors < 6) $display("ERROR frame %0d: %0s (score %h:%h, expected %0d:%0d)", i, what, dut.score_l, dut.score_r, sl, sr);
    end endtask

    initial begin
        #1 dut.points.score_l = 8'h95; dut.points.score_r = 8'h95; sl = 95; sr = 95;
        for (i = 0; i < 60000; i = i + 1) begin
            // Robots: follow the ball in 2 of 3 frames, so they sometimes miss
            @(negedge clk);
            ball = dut.the_ball.cy; mid_l = dut.paddle_l_y + 36; mid_r = dut.paddle_r_y + 36;
            go = (i % 3 != 0) && !dut.game_over;
            ul = go && ball + 8 < mid_l;  dl = go && ball > mid_l + 8;
            ur = go && ball + 8 < mid_r;  dr = go && ball > mid_r + 8;
            // Game over: press too early (frame 30), hold from 50 to 90, press at 100
            if (dut.game_over) ul = (over == 30) || (over >= 50 && over < 90) || (over >= 100);
            tick = 1;
            @(negedge clk) tick = 0;
            if (dut.point_l || dut.point_r) begin
                pts_l = pts_l + dut.point_l; pts_r = pts_r + dut.point_r;
                sl = sl + dut.point_l; sr = sr + dut.point_r;
            end
            repeat (2) @(negedge clk);
            if (over == 100) begin
                games = games + 1; sl = 0; sr = 0; over = 0;
                if (dut.game_over) fail("new game did not start");
            end else if (sl == 99 || sr == 99) begin
                over = over + 1;
                if (!dut.game_over) fail("game over missing");
                if (dut.the_ball.cx != 360 || dut.the_ball.cy != 240) fail("ball moves after the end");
            end else if (dut.game_over) fail("game over too early");

            right = dut.the_ball.dir_x;
            if (right != last_right) hits = hits + 1;
            last_right = right;
            if (dut.score_l !== (sl/10)*16 + sl%10 || dut.score_r !== (sr/10)*16 + sr%10) fail("wrong score");
            if (dut.the_ball.cy < 17 || dut.the_ball.cy > 462 || dut.the_ball.cx < 7 || dut.the_ball.cx > 712) fail("ball outside");
            if (dut.paddle_l_y < 10 || dut.paddle_l_y > 398 || dut.paddle_r_y < 10 || dut.paddle_r_y > 398) fail("paddle outside");
        end
        $display("paddle hits %0d, points %0d : %0d, games finished %0d", hits, pts_l, pts_r, games);
        if (errors == 0 && hits > 0 && pts_l > 0 && pts_r > 0 && games > 0) $display("PASS");
        else $display("FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
