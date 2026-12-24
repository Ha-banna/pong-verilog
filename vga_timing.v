// VGA timing generator. Runs on the pixel clock (one pixel per clock).
//
// Default: 720x480 @ 59.94 Hz ("480p"), pixel clock 27.000 MHz
//   H: 720 visible, 16 front porch, 62 sync, 60 back porch = 858
//   V: 480 visible,  9 front porch,  6 sync, 30 back porch = 525
//   Both sync pulses active low.
//
// Outputs the pixel counters, the sync pulses, the "visible area" flag
// and a one-clock pulse once per frame (at the start of vertical blanking).
module vga_timing #(
    parameter integer H_ACTIVE = 720,
    parameter integer H_FP     = 16,
    parameter integer H_SYNC   = 62,
    parameter integer H_BP     = 60,
    parameter integer V_ACTIVE = 480,
    parameter integer V_FP     = 9,
    parameter integer V_SYNC   = 6,
    parameter integer V_BP     = 30
) (
    input  wire       pclk,         // pixel clock (27 MHz)
    output reg  [9:0] h_cnt = 10'd0,
    output reg  [9:0] v_cnt = 10'd0,
    output wire       hsync,        // active low
    output wire       vsync,        // active low
    output wire       csync,        // hsync and vsync on one wire, active low
    output wire       vidon,        // 1 inside the visible area
    output wire       frame_tick    // 1 clock pulse per frame
);
    localparam integer H_TOTAL = H_ACTIVE + H_FP + H_SYNC + H_BP;   // 858
    localparam integer V_TOTAL = V_ACTIVE + V_FP + V_SYNC + V_BP;   // 525

    // Counters power up to 0, no reset
    always @(posedge pclk) begin
        if (h_cnt == H_TOTAL - 1) begin
            h_cnt <= 10'd0;
            if (v_cnt == V_TOTAL - 1)
                v_cnt <= 10'd0;
            else
                v_cnt <= v_cnt + 10'd1;
        end else begin
            h_cnt <= h_cnt + 10'd1;
        end
    end

    assign hsync      = ~(h_cnt >= H_ACTIVE + H_FP && h_cnt < H_ACTIVE + H_FP + H_SYNC);
    assign vsync      = ~(v_cnt >= V_ACTIVE + V_FP && v_cnt < V_ACTIVE + V_FP + V_SYNC);
    // Composite sync. Normal lines: the hsync pulse. For V_SYNC lines, from one
    // hsync start to another: low all the time, except for H_SYNC pixels just
    // before the next hsync start. So it falls exactly once per line, always at
    // the same place, and the monitor never loses the line rhythm.
    localparam integer HS = H_ACTIVE + H_FP;            // hsync start
    localparam integer VS = V_ACTIVE + V_FP;            // vsync start line
    wire broad = (v_cnt == VS - 1 && h_cnt >= HS) ||
                 (v_cnt >= VS && v_cnt < VS + V_SYNC - 1) ||
                 (v_cnt == VS + V_SYNC - 1 && h_cnt < HS);
    assign csync      = broad ? (h_cnt >= HS - H_SYNC && h_cnt < HS) : hsync;

    assign vidon      = (h_cnt < H_ACTIVE) && (v_cnt < V_ACTIVE);
    assign frame_tick = (h_cnt == 10'd0) && (v_cnt == V_ACTIVE);
endmodule
