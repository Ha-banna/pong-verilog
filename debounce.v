// One push button: pin -> clean "pressed" signal.
//
// The button connects the pin to GND, and the chip's pull-up keeps the pin at
// 1 otherwise, so the pin is 0 while pressed. A button bounces (switches on
// and off quickly) for a few ms, so a change only counts after the pin has
// stayed the same for STABLE clocks.
module debounce #(
    parameter integer STABLE = 270000   // 10 ms at 27 MHz
) (
    input  wire clk,
    input  wire btn_n,                  // the pin, 0 = pressed
    output reg  pressed = 1'b0          // 1 = pressed
);
    // Two registers: bring the button safely into our clock domain
    reg [1:0] sync = 2'b11;
    always @(posedge clk) sync <= {sync[0], btn_n};
    wire now = ~sync[1];

    reg [18:0] cnt = 19'd0;
    always @(posedge clk) begin
        if (now == pressed)
            cnt <= 19'd0;               // nothing new (or it bounced back)
        else if (cnt == STABLE - 1) begin
            pressed <= now;
            cnt     <= 19'd0;
        end else
            cnt <= cnt + 19'd1;
    end
endmodule
