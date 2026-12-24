// Equivalence testbench: original all-in-one design (top_ref) vs the
// split design (top = vga_timing + ball + pattern).
//
// Both get the same 50 MHz clock. Every clock cycle the outputs
// hsync, vsync, r, g, b are compared, and the ball state (cx, cy and
// directions) as well. Any difference is reported and counted.
//
// Run from the project folder:
//   iverilog -o sim/tb_top.vvp sim/tb_top.v sim/top_ref.v top.v vga_timing.v ball.v pattern.v
//   vvp sim/tb_top.vvp
`timescale 1ns/1ps
module tb_top;
    // Frames to simulate. 340 frames lets the ball bounce off the right,
    // bottom and top edges (it starts in the middle, moving right/down).
    parameter integer FRAMES = 340;

    reg clk = 1'b0;
    always #10 clk = ~clk;              // 50 MHz

    wire hs_ref, vs_ref, r_ref, g_ref, b_ref;
    wire hs_dut, vs_dut, r_dut, g_dut, b_dut;

    top_ref ref_model (.clk(clk), .hsync(hs_ref), .vsync(vs_ref),
                       .r(r_ref), .g(g_ref), .b(b_ref));
    top     dut       (.clk(clk), .hsync(hs_dut), .vsync(vs_dut),
                       .r(r_dut), .g(g_dut), .b(b_dut));

    integer cycles = 0, mismatches = 0, frames = 0;
    integer x_bounces = 0, y_bounces = 0, circle_px = 0;
    integer min_cx = 1023, max_cx = 0, min_cy = 1023, max_cy = 0;
    reg     last_dx = 1'b1, last_dy = 1'b1;

    always @(negedge clk) begin         // sample between clock edges
        cycles = cycles + 1;

        if ({hs_ref, vs_ref, r_ref, g_ref, b_ref} !==
            {hs_dut, vs_dut, r_dut, g_dut, b_dut} ||
            ref_model.cx !== dut.circle.cx || ref_model.cy !== dut.circle.cy ||
            ref_model.dir_x !== dut.circle.dir_x || ref_model.dir_y !== dut.circle.dir_y) begin
            mismatches = mismatches + 1;
            if (mismatches <= 10)
                $display("MISMATCH t=%0t frame=%0d h=%0d v=%0d | ref hs=%b vs=%b rgb=%b%b%b cx=%0d cy=%0d | dut hs=%b vs=%b rgb=%b%b%b cx=%0d cy=%0d",
                         $time, frames, ref_model.h_cnt, ref_model.v_cnt,
                         hs_ref, vs_ref, r_ref, g_ref, b_ref, ref_model.cx, ref_model.cy,
                         hs_dut, vs_dut, r_dut, g_dut, b_dut, dut.circle.cx, dut.circle.cy);
        end

        if (dut.circle.in_circle && dut.vidon) circle_px = circle_px + 1;

        // Coverage: where did the ball go, how often did it turn around
        if (dut.circle.dir_x !== last_dx) x_bounces = x_bounces + 1;
        if (dut.circle.dir_y !== last_dy) y_bounces = y_bounces + 1;
        last_dx = dut.circle.dir_x;
        last_dy = dut.circle.dir_y;
        if (dut.circle.cx < min_cx) min_cx = dut.circle.cx;
        if (dut.circle.cx > max_cx) max_cx = dut.circle.cx;
        if (dut.circle.cy < min_cy) min_cy = dut.circle.cy;
        if (dut.circle.cy > max_cy) max_cy = dut.circle.cy;

        if (dut.frame_tick) begin
            frames = frames + 1;
            if (frames % 50 == 0)
                $display("frame %0d: ball at (%0d, %0d), mismatches so far %0d",
                         frames, dut.circle.cx, dut.circle.cy, mismatches);
            if (frames == FRAMES) begin
                $display("");
                $display("Frames simulated : %0d (%0d clock cycles)", frames, cycles);
                $display("Ball x range     : %0d .. %0d, %0d x-bounces", min_cx, max_cx, x_bounces);
                $display("Ball y range     : %0d .. %0d, %0d y-bounces", min_cy, max_cy, y_bounces);
                $display("Circle pixels    : %0d", circle_px);
                if (mismatches == 0)
                    $display("PASS: split design matches the original on every clock cycle");
                else
                    $display("FAIL: %0d mismatching clock cycles", mismatches);
                $finish;
            end
        end
    end
endmodule
