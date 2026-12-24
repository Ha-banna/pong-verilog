// VGA 640x480 @ 60 Hz timing from a 50 MHz clock.
//
// Makes a 25 MHz pixel enable (high every second clk cycle), the pixel
// counters, the active-low sync pulses, the "visible area" flag and a
// one-clock pulse once per frame.
//
// H: 640 visible, 16 front porch, 96 sync, 48 back porch = 800
// V: 480 visible, 10 front porch,  2 sync, 33 back porch = 525
module vga_timing (
    input  wire       clk,          // 50 MHz
    output reg        pxl_en = 1'b0,// high every second clk -> 25 MHz pixels
    output reg  [9:0] h_cnt  = 10'd0,
    output reg  [9:0] v_cnt  = 10'd0,
    output wire       hsync,        // active low
    output wire       vsync,        // active low
    output wire       vidon,        // 1 inside the 640x480 visible area
    output wire       frame_tick    // 1 clk pulse per frame, start of blanking
);
    always @(posedge clk)
        pxl_en <= ~pxl_en;

    // Counters power up to 0, no reset
    always @(posedge clk) begin
        if (pxl_en) begin
            if (h_cnt == 10'd799) begin
                h_cnt <= 10'd0;
                if (v_cnt == 10'd524)
                    v_cnt <= 10'd0;
                else
                    v_cnt <= v_cnt + 10'd1;
            end else begin
                h_cnt <= h_cnt + 10'd1;
            end
        end
    end

    assign hsync      = ~(h_cnt >= 10'd656 && h_cnt < 10'd752);
    assign vsync      = ~(v_cnt >= 10'd490 && v_cnt < 10'd492);
    assign vidon      = (h_cnt < 10'd640) && (v_cnt < 10'd480);
    assign frame_tick = pxl_en && (h_cnt == 10'd0) && (v_cnt == 10'd480);
endmodule
