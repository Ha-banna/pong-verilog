// Testbench for the 720x480 @ 59.94 Hz design (top.v) with composite sync.
// Measures one whole frame on the output pins, checks the sync pulses and
// the visible area, and saves the picture as sim/frame.ppm.
//
// Run from the project folder:
//   iverilog -o sim/tb_vga720.vvp sim/tb_vga720.v sim/pll_27_sim.v top.v vga_timing.v debounce.v pong.v \
//     paddle.v ball.v score.v digit.v pattern.v
//   vvp sim/tb_vga720.vvp
`timescale 1ps/1ps
module tb_vga720;
    reg clk = 0; always #10000 clk = ~clk;          // 50 MHz board clock
    wire hs, vs, r, g, b;
    // Left "up" and right "down" are held (0 = pressed)
    top dut (.clk(clk), .btn_l_up(1'b0), .btn_l_down(1'b1), .btn_r_up(1'b1), .btn_r_down(1'b0),
             .hsync(hs), .vsync(vs), .r(r), .g(g), .b(b));
    wire pclk = dut.pclk;

    // The pins are one clock behind the counters: delay the counters too
    reg [9:0] h = 10'h3FF, v = 10'h3FF;
    reg vidon = 0;
    always @(posedge pclk) begin h <= dut.h_cnt; v <= dut.v_cnt; vidon <= dut.vidon; end

    integer errors = 0;
    task check(input [8*36:1] what, input integer got, input integer want);
        if (got !== want) begin
            errors = errors + 1;
            $display("  FAIL %0s: got %0d, expected %0d", what, got, want);
        end else
            $display("  ok   %0s = %0d", what, got);
    endtask

    integer frames = 0, f;
    integer since_fall = 0, falls = 0, bad_period = 0, bad_place = 0;
    integer low = 0, narrow = 0, wide = 0, other = 0, wide_line = -1;
    integer visible = 0, sync_vis = 0, lit_blank = 0, vs_high = 0;
    reg hs_d = 1;

    initial f = $fopen("sim/frame.ppm", "w");

    always @(posedge pclk) begin
        // Picture: frame boundaries at pixel (0,0)
        if (h == 0 && v == 0) begin
            frames = frames + 1;
            if (frames == 2) begin
                $fwrite(f, "P3\n720 480\n1\n");
                falls = 0; bad_period = 0; bad_place = 0; narrow = 0; wide = 0; other = 0;
            end
            if (frames == 3) begin
                $fclose(f);
                $display("One frame measured on the output pins:");
                check("sync pulses per frame",          falls, 525);
                check("pulses not 858 clocks apart",    bad_period, 0);
                check("pulses not starting at 736",     bad_place, 0);
                check("narrow pulses (62, hsync)",      narrow, 519);
                check("wide pulses (796, vsync)",       wide, 6);
                check("pulses of any other width",      other, 0);
                check("first wide pulse on line",       wide_line, 488);
                check("vsync pin high (clocks)",        vs_high, 0);
                check("visible pixels",                 visible, 720 * 480);
                check("sync inside the picture",        sync_vis, 0);
                check("colour during blanking",         lit_blank, 0);
                // Two frame ticks, 4 pixels each, starting at 204
                check("left paddle moved up to",         dut.game.paddle_l_y, 196);
                check("right paddle moved down to",      dut.game.paddle_r_y, 212);
                if (errors == 0) $display("PASS"); else $display("FAIL: %0d checks failed", errors);
                $finish;
            end
        end

        since_fall = since_fall + 1;
        if (hs_d && !hs) begin                      // sync falls
            falls = falls + 1;
            if (since_fall != 858) bad_period = bad_period + 1;
            if (h != 736) bad_place = bad_place + 1;
            since_fall = 0; low = 0;
        end
        if (!hs_d && hs) begin                      // sync rises
            if (low == 62) narrow = narrow + 1;
            else if (low == 796) begin
                if (wide == 0) wide_line = v - 1;   // it started on the line before
                wide = wide + 1;
            end else other = other + 1;
        end
        if (!hs) low = low + 1;
        hs_d = hs;

        if (frames == 2) begin
            if (vs) vs_high = vs_high + 1;
            if (vidon) begin
                visible = visible + 1;
                if (!hs) sync_vis = sync_vis + 1;
                $fwrite(f, "%0d %0d %0d ", r, g, b);
                if (h == 719) $fwrite(f, "\n");
            end else if (r || g || b) lit_blank = lit_blank + 1;
        end
    end
endmodule
