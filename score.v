// Score of both players (00..99) and the end of the game.
//
// Each score is two decimal digits: [7:4] = tens, [3:0] = ones.
// The first player with 99 points wins: game_over goes to 1 and the winner's
// score blinks. After one second, a new press of any button starts a new game.
module score (
    input  wire       clk,
    input  wire       frame_tick,
    input  wire       point_l,          // one-clock pulses from ball.v
    input  wire       point_r,
    input  wire       any_button,       // 1 while any button is pressed
    output reg  [7:0] score_l = 8'h00,
    output reg  [7:0] score_r = 8'h00,
    output wire       game_over,
    output wire       show_l,           // 0 while a score is blinked off
    output wire       show_r
);
    localparam [7:0] WIN = 8'h99;       // two decimal digits, e.g. 8'h21 = 21

    reg [5:0] frames = 6'd0;            // frames since the game ended
    reg       ready  = 1'b0;            // 1 = a button may start a new game
    reg       last_button = 1'b0;

    assign game_over = (score_l == WIN) || (score_r == WIN);
    assign show_l    = !((score_l == WIN) && frames[4]);
    assign show_r    = !((score_r == WIN) && frames[4]);

    // One more point: ones 9 -> 0 carries into the tens
    function [7:0] plus_one(input [7:0] s);
        plus_one = (s[3:0] == 4'd9) ? {s[7:4] + 4'd1, 4'd0} : {s[7:4], s[3:0] + 4'd1};
    endfunction

    always @(posedge clk) begin
        last_button <= any_button;
        if (!game_over) begin
            frames <= 6'd0;
            ready  <= 1'b0;
            if (point_l) score_l <= plus_one(score_l);
            if (point_r) score_r <= plus_one(score_r);
        end else begin
            if (frame_tick) begin
                frames <= frames + 6'd1;
                if (frames == 6'd59) ready <= 1'b1;
            end
            if (ready && any_button && !last_button) begin
                score_l <= 8'h00;
                score_r <= 8'h00;
            end
        end
    end
endmodule
