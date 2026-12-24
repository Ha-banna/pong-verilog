// Test for debounce.v: short pulses are ignored, a bouncing press and a
// bouncing release each give exactly one clean change.
//   iverilog -o sim/tb_debounce.vvp sim/tb_debounce.v debounce.v && vvp sim/tb_debounce.vvp
`timescale 1ns/1ps
module tb_debounce;
    reg clk = 0; always #10 clk = ~clk;
    reg btn_n = 1;
    wire pressed;
    debounce #(.STABLE(100)) dut (.clk(clk), .btn_n(btn_n), .pressed(pressed));

    integer changes = 0, errors = 0, i;
    always @(pressed) if ($time > 0) changes = changes + 1;
    task expect_state(input p, input integer c, input [8*30:1] what);
        if (pressed !== p || changes !== c) begin
            errors = errors + 1;
            $display("FAIL %0s: pressed=%b changes=%0d, expected %b %0d", what, pressed, changes, p, c);
        end else $display("ok   %0s", what);
    endtask
    task bounce(input last); begin
        for (i = 0; i < 8; i = i + 1) begin btn_n = ~btn_n; repeat (7 + 9*i) @(negedge clk); end
        btn_n = last;
    end endtask

    initial begin
        repeat (300) @(negedge clk);     expect_state(0, 0, "released");
        btn_n = 0; repeat (95) @(negedge clk);
        btn_n = 1; repeat (300) @(negedge clk); expect_state(0, 0, "short pulse ignored");
        bounce(0); repeat (90) @(negedge clk);  expect_state(0, 0, "not yet stable");
        repeat (30) @(negedge clk);      expect_state(1, 1, "bouncing press");
        repeat (1000) @(negedge clk);    expect_state(1, 1, "held");
        bounce(1); repeat (120) @(negedge clk); expect_state(0, 2, "bouncing release");
        if (errors == 0) $display("PASS"); else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
