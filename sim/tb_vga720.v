// Testbench for the 720x480 @ 59.94 Hz design (top.v).
// Measures the real sync timing on the output pins, counts visible pixels,
// and saves frame 2 in colour as sim/frame.ppm.
//
// Run from the project folder:
//   iverilog -o sim/tb_vga720.vvp sim/tb_vga720.v sim/pll_27_sim.v top.v vga_timing.v \
//     pong.v paddle.v ball.v score.v digit.v pattern.v auto_player.v
//   vvp sim/tb_vga720.vvp
`timescale 1ps/1ps
module tb_vga720;
    reg clk = 0; always #10000 clk = ~clk;          // 50 MHz board clock
    wire hs, vs, r, g, b;
    top dut (.clk(clk), .hsync(hs), .vsync(vs), .r(r), .g(g), .b(b));
    wire pclk = dut.pclk;

    // The pins are registered: one clock behind the counters. Delay the
    // counters the same way so they match the pins.
    reg [9:0] h = 10'h3FF, v = 10'h3FF;      // not (0,0): that starts a frame
    reg vidon = 0;
    always @(posedge pclk) begin h <= dut.h_cnt; v <= dut.v_cnt; vidon <= dut.vidon; end

    integer errors = 0;
    task check(input [255:0] what, input integer got, input integer want);
        if (got !== want) begin
            errors = errors + 1;
            $display("  FAIL %0s: got %0d, expected %0d", what, got, want);
        end else
            $display("  ok   %0s = %0d", what, got);
    endtask

    // ---- Horizontal: clocks between hsync falls, hsync low width, where it starts
    integer hcount = 0, hlow = 0, h_period = -1, h_width = -1, h_start = -1;
    reg hs_d = 1, vs_d = 1;
    // ---- Vertical: lines (hsync pulses) between vsync falls, vsync width in lines
    integer lines = 0, v_period = -1, vs_lines = 0, v_width = -1, v_start = -1, vfalls = 0;
    // ---- Picture
    integer frames = 0, visible = 0, vis_frame = -1, f, sync_while_vis = 0;
    real t_vs_prev = 0, t_vs = 0;

    initial f = $fopen("sim/frame.ppm", "w");

    always @(posedge pclk) begin
        hcount = hcount + 1;
        if (!hs) hlow = hlow + 1;
        if (hs_d && !hs) begin                       // hsync falling edge
            if (hcount > 1) h_period = hcount;
            h_start = h;
            hcount = 0;
            lines = lines + 1;
            if (!vs) vs_lines = vs_lines + 1;
        end
        if (!hs_d && hs) begin h_width = hlow; hlow = 0; end
        if (vs_d && !vs) begin                       // vsync falling edge
            vfalls = vfalls + 1;
            if (vfalls > 1) v_period = lines;
            v_start = v;
            t_vs_prev = t_vs; t_vs = $realtime;
            lines = 0;
        end
        if (!vs_d && vs) begin v_width = vs_lines; vs_lines = 0; end
        hs_d = hs; vs_d = vs;

        if (vidon && (!hs || !vs)) sync_while_vis = sync_while_vis + 1;

        // Picture: frame boundaries at pixel (0,0)
        if (h == 0 && v == 0) begin
            frames = frames + 1;
            if (frames == 2) begin $fwrite(f, "P3\n720 480\n1\n"); visible = 0; end
            if (frames == 3) begin
                vis_frame = visible;
                $fclose(f);
                $display("Timing measured on the output pins:");
                check("line length (pixel clocks)", h_period, 858);
                check("hsync width (pixels)",       h_width,  62);
                check("hsync starts at pixel",      h_start,  736);
                check("frame length (lines)",       v_period, 525);
                check("vsync width (lines)",        v_width,  6);
                check("vsync starts at line",       v_start,  489);
                check("visible pixels per frame",   vis_frame, 720 * 480);
                check("sync pulses inside picture", sync_while_vis, 0);
                $display("  pixel clock %0.3f MHz, line rate %0.3f kHz, frame rate %0.3f Hz",
                         1.0e6 / 37038.0, 1.0e9 / (37038.0 * 858), 1.0e12 / (t_vs - t_vs_prev));
                $display("Picture saved to sim/frame.ppm (720x480, colour)");
                if (errors == 0) $display("PASS"); else $display("FAIL: %0d checks failed", errors);
                $finish;
            end
        end
        if (frames == 2 && vidon) begin
            visible = visible + 1;
            $fwrite(f, "%0d %0d %0d ", r, g, b);
            if (h == 719) $fwrite(f, "\n");
        end
    end
endmodule
