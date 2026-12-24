// Frame buffer: the picture is stored in block RAM and read out to the screen.
//
// 720x480 with 3 bits per pixel does not fit in the chip (1,036,800 bits,
// there are 119,808), so one stored cell covers 5x5 pixels:
// 144 x 96 cells x 3 bits = 41,472 bits.
//
// Write side: after every frame_tick (start of vertical blanking) all cells
//   are repainted, one per clock. (draw_x, draw_y) is the middle pixel of the
//   cell being painted and draw_rgb must be the colour of that pixel.
//   This takes 13,824 clocks; the blanking lasts 38,610, so the picture is
//   never changed while it is being shown.
// Read side: rgb is the colour of pixel (h_cnt, v_cnt), one clock later.
module framebuffer (
    input  wire       clk,
    input  wire       frame_tick,
    // write side
    output wire [9:0] draw_x,
    output wire [9:0] draw_y,
    input  wire [2:0] draw_rgb,
    // read side
    input  wire [9:0] h_cnt,
    input  wire [9:0] v_cnt,
    output reg  [2:0] rgb
);
    localparam integer COLS = 144, ROWS = 96, CELL = 5;

    reg [2:0] mem [0:COLS*ROWS-1];

    // ---- Write side: walk over all cells, left to right, top to bottom
    reg        painting = 1'b0;
    reg [7:0]  wcol  = 8'd0;
    reg [6:0]  wrow  = 7'd0;
    reg [13:0] waddr = 14'd0;

    assign draw_x = wcol * CELL + CELL / 2;
    assign draw_y = wrow * CELL + CELL / 2;

    always @(posedge clk) begin
        if (frame_tick) begin
            painting <= 1'b1;
            wcol     <= 8'd0;
            wrow     <= 7'd0;
            waddr    <= 14'd0;
        end else if (painting) begin
            waddr <= waddr + 14'd1;
            if (wcol == COLS - 1) begin
                wcol <= 8'd0;
                wrow <= wrow + 7'd1;
                if (wrow == ROWS - 1) painting <= 1'b0;
            end else
                wcol <= wcol + 8'd1;
        end
    end

    // ---- Read side: cell address of pixel (h_cnt, v_cnt)
    reg [2:0]  sub_x = 3'd0, sub_y = 3'd0;  // pixel inside the cell, 0..4
    reg [7:0]  rcol  = 8'd0;
    reg [13:0] rline = 14'd0;               // address of the row's first cell
    wire [13:0] raddr = rline + rcol;

    always @(posedge clk) begin
        if (h_cnt >= COLS * CELL - 1) begin         // right of the picture
            sub_x <= 3'd0;
            rcol  <= 8'd0;
        end else if (sub_x == CELL - 1) begin
            sub_x <= 3'd0;
            rcol  <= rcol + 8'd1;
        end else
            sub_x <= sub_x + 3'd1;

        if (h_cnt == COLS * CELL - 1) begin         // end of a line
            if (v_cnt >= ROWS * CELL - 1) begin     // below the picture
                sub_y <= 3'd0;
                rline <= 14'd0;
            end else if (sub_y == CELL - 1) begin
                sub_y <= 3'd0;
                rline <= rline + COLS;
            end else
                sub_y <= sub_y + 3'd1;
        end
    end

    // ---- The memory
    always @(posedge clk) begin
        if (painting) mem[waddr] <= draw_rgb;
        rgb <= mem[raddr];
    end
endmodule
