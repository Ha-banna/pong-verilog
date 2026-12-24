// Score of both players (0..9) and the end of the game.
//
// The first player with 9 points wins: game_over goes to 1 and the winner's
// score blinks. After one second, a new press of any button starts a new game.
module score (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire       point_l,          // one-clock pulses from ball.v
    input  wire       point_r,
    input  wire       any_button,       // 1 while any button is pressed
    output reg  [3:0] score_l = 4'd0,
    output reg  [3:0] score_r = 4'd0,
    output wire       game_over,
    output wire       show_l,           // 0 while a score is blinked off
    output wire       show_r
);
    reg [5:0] frames = 6'd0;            // frames since the game ended
    reg       ready  = 1'b0;            // 1 = a button may start a new game
    reg       last_button = 1'b0;

    assign game_over = (score_l == 4'd9) || (score_r == 4'd9);
    assign show_l    = !((score_l == 4'd9) && frames[4]);
    assign show_r    = !((score_r == 4'd9) && frames[4]);

    always @(posedge clk) begin
        last_button <= any_button;
        if (!game_over) begin
            frames <= 6'd0;
            ready  <= 1'b0;
            if (point_l) score_l <= score_l + 4'd1;
            if (point_r) score_r <= score_r + 4'd1;
        end else begin
            if (frame_tick) begin
                frames <= frames + 6'd1;
                if (frames == 6'd59) ready <= 1'b1;
            end
            if (ready && any_button && !last_button) begin
                score_l <= 4'd0;
                score_r <= 4'd0;
            end
        end
    end
endmodule
