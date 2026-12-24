// Plays 60000 frames (about 17 minutes) of pong with both auto-players.
// frame_tick comes every 4 clocks, so this is fast. Checks on every frame
// that ball and paddles stay in the field and that the score follows the
// points; at the end, that hits, misses and full games really happened.
//   iverilog -o sim/tb_pong.vvp sim/tb_pong.v pong.v paddle.v ball.v score.v digit.v pattern.v auto_player.v
//   vvp sim/tb_pong.vvp
`timescale 1ns/1ps
module tb_pong;
    reg clk = 0; always #10 clk = ~clk;
    reg tick = 0;
    wire [9:0] ball_y, ly, ry;
    wire ul, dl, ur, dr, r, g, b;
    auto_player pl (.clk(clk), .frame_tick(tick), .ball_y(ball_y), .paddle_y(ly), .up(ul), .down(dl));
    auto_player pr (.clk(clk), .frame_tick(tick), .ball_y(ball_y), .paddle_y(ry), .up(ur), .down(dr));
    pong dut (.clk(clk), .frame_tick(tick), .vidon(1'b1), .h_cnt(10'd0), .v_cnt(10'd0),
              .up_l(ul), .down_l(dl), .up_r(ur), .down_r(dr), .ball_y(ball_y),
              .paddle_l_y(ly), .paddle_r_y(ry), .r(r), .g(g), .b(b));

    wire right = dut.the_ball.dir_x;

    integer i, errors = 0, hits = 0, pts_l = 0, pts_r = 0, games = 0, sl = 0, sr = 0;
    reg last_right = 1;
    initial begin
        for (i = 0; i < 60000; i = i + 1) begin
            @(negedge clk) tick = 1;
            @(negedge clk) tick = 0;
            if (dut.point_l || dut.point_r) begin
                pts_l = pts_l + dut.point_l; pts_r = pts_r + dut.point_r;
                if (sl == 9 || sr == 9) begin sl = 0; sr = 0; games = games + 1; end
                else begin sl = sl + dut.point_l; sr = sr + dut.point_r; end
            end
            if (right != last_right) hits = hits + 1;
            last_right = right;
            repeat (2) @(negedge clk);
            if (dut.score_l !== sl || dut.score_r !== sr ||
                ball_y < 17 || ball_y > 462 || dut.the_ball.cx < 7 || dut.the_ball.cx > 712 ||
                ly < 10 || ly + 72 > 470 || ry < 10 || ry + 72 > 470) begin
                errors = errors + 1;
                if (errors < 5) $display("ERROR frame %0d: ball (%0d,%0d) paddles %0d %0d score %0d:%0d (expected %0d:%0d)",
                    i, dut.the_ball.cx, ball_y, ly, ry, dut.score_l, dut.score_r, sl, sr);
            end
        end
        $display("paddle hits %0d, points %0d : %0d, games finished %0d", hits, pts_l, pts_r, games);
        if (errors == 0 && hits > 0 && pts_l > 0 && pts_r > 0 && games > 0) $display("PASS");
        else $display("FAIL (%0d errors)", errors);
        $finish;
    end
endmodule
