// Test for score.v: counts each player from 00 to 99 and checks every step,
// the end of the game, the blinking and the new game.
//   iverilog -o sim/tb_score.vvp sim/tb_score.v score.v && vvp sim/tb_score.vvp
`timescale 1ns/1ps
module tb_score;
    reg clk = 0; always #10 clk = ~clk;
    reg tick = 0, pl = 0, pr = 0, btn = 0;
    wire [7:0] l, r;
    wire over, show_l, show_r;
    score dut (.clk(clk), .frame_tick(tick), .point_l(pl), .point_r(pr), .any_button(btn),
               .score_l(l), .score_r(r), .game_over(over), .show_l(show_l), .show_r(show_r));

    integer errors = 0, i, side, el, er, off_l, off_r;
    task check; begin
        @(negedge clk);
        if (l !== (el/10)*16 + el%10 || r !== (er/10)*16 + er%10 ||
            over !== (el == 99 || er == 99)) begin
            errors = errors + 1;
            if (errors < 6) $display("FAIL: score %h:%h over=%b, expected %0d:%0d", l, r, over, el, er);
        end
    end endtask
    task frame; begin @(negedge clk) tick = 1; @(negedge clk) tick = 0; end endtask

    initial begin
        for (side = 0; side < 2; side = side + 1) begin
            el = 0; er = 0; check;
            for (i = 0; i < 99; i = i + 1) begin
                @(negedge clk) if (side == 0) pl = 1; else pr = 1;
                @(negedge clk) begin pl = 0; pr = 0; end
                if (side == 0) el = el + 1; else er = er + 1;
                check;
            end
            // Too early, and more points: nothing changes
            @(negedge clk) begin btn = 1; pl = 1; pr = 1; end
            @(negedge clk) begin btn = 0; pl = 0; pr = 0; end
            check;
            off_l = 0; off_r = 0;
            repeat (64) begin frame; off_l = off_l + !show_l; off_r = off_r + !show_r; end
            check;
            if (off_l != (side == 0 ? 32 : 0) || off_r != (side == 1 ? 32 : 0)) begin
                errors = errors + 1; $display("FAIL: blinking %0d %0d", off_l, off_r);
            end
            @(negedge clk) btn = 1; @(negedge clk) btn = 0;
            el = 0; er = 0; check;
        end
        if (errors == 0) $display("PASS"); else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
