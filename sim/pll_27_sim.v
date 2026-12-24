// Simulation stand-in for pll_27 (the Quartus ALTPLL): an ideal 27 MHz clock.
// Used only by the testbenches; Quartus uses the real pll_27.v.
`timescale 1ps/1ps
module pll_27 (
    input  wire areset,
    input  wire inclk0,
    output reg  c0 = 1'b0,
    output wire locked
);
    always #18519 c0 = ~c0;     // 37.038 ns period = 27.0 MHz
    assign locked = 1'b1;
endmodule
