// Draws one decimal digit like a 7-segment display: 28 x 48 pixels,
// segments 6 pixels thick, top left corner at (X, Y).
module digit #(
    parameter integer X = 0,
    parameter integer Y = 0
) (
    input  wire [3:0] value,
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    output wire       in_digit
);
    localparam integer W = 28, H = 48, T = 6;

    reg [6:0] seg;                  // {a, b, c, d, e, f, g}
    always @* begin
        case (value)
            4'd0:    seg = 7'b1111110;
            4'd1:    seg = 7'b0110000;
            4'd2:    seg = 7'b1101101;
            4'd3:    seg = 7'b1111001;
            4'd4:    seg = 7'b0110011;
            4'd5:    seg = 7'b1011011;
            4'd6:    seg = 7'b1011111;
            4'd7:    seg = 7'b1110000;
            4'd8:    seg = 7'b1111111;
            4'd9:    seg = 7'b1111011;
            default: seg = 7'b0000000;
        endcase
    end

    wire box    = (h_cnt >= X) && (h_cnt < X + W) && (v_cnt >= Y) && (v_cnt < Y + H);
    wire left   = (h_cnt < X + T);
    wire right  = (h_cnt >= X + W - T);
    wire top    = (v_cnt < Y + T);
    wire bottom = (v_cnt >= Y + H - T);
    wire middle = (v_cnt >= Y + (H - T) / 2) && (v_cnt < Y + (H + T) / 2);
    wire upper  = (v_cnt < Y + (H + T) / 2);    // both halves include the middle bar
    wire lower  = (v_cnt >= Y + (H - T) / 2);

    assign in_digit = box && ((seg[6] && top)            ||     // a
                              (seg[5] && right && upper) ||     // b
                              (seg[4] && right && lower) ||     // c
                              (seg[3] && bottom)         ||     // d
                              (seg[2] && left && lower)  ||     // e
                              (seg[1] && left && upper)  ||     // f
                              (seg[0] && middle));              // g
endmodule
