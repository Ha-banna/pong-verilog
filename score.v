// Score of both players, one digit each (0..9).
// A game goes to 9. The next point after that starts a new game at 0 : 0.
module score (
    input  wire       clk,
    input  wire       point_l,      // one-clock pulses from ball.v
    input  wire       point_r,
    output reg  [3:0] score_l = 4'd0,
    output reg  [3:0] score_r = 4'd0
);
    always @(posedge clk) begin
        if (point_l || point_r) begin
            if (score_l == 4'd9 || score_r == 4'd9) begin
                score_l <= 4'd0;
                score_r <= 4'd0;
            end else begin
                if (point_l) score_l <= score_l + 4'd1;
                if (point_r) score_r <= score_r + 4'd1;
            end
        end
    end
endmodule
