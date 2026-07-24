`timescale 1ns/1ps

module vga_controller(
    input  wire       clk_100MHz,
    input  wire       reset,
    input  wire       video_on_tick, // 25 MHz enable tick
    output wire       video_on,
    output wire       hsync,
    output wire       vsync,
    output wire [9:0] x,
    output wire [9:0] y
);
    localparam HD   = 640;
    localparam HF   = 48;
    localparam HB   = 16;
    localparam HR   = 96;
    localparam HMAX = HD + HF + HB + HR - 1; // 799

    localparam VD   = 480;
    localparam VF   = 10;
    localparam VB   = 33;
    localparam VR   = 2;
    localparam VMAX = VD + VF + VB + VR - 1; // 524

    reg [9:0] h_count_reg;
    reg [9:0] v_count_reg;

    reg v_sync_reg, h_sync_reg;
    wire v_sync_next, h_sync_next;

    always @(posedge clk_100MHz or posedge reset) begin
        if (reset) begin
            h_count_reg <= 10'd0;
            v_count_reg <= 10'd0;
        end else if (video_on_tick) begin
            if (h_count_reg == HMAX) begin
                h_count_reg <= 10'd0;
                if (v_count_reg == VMAX)
                    v_count_reg <= 10'd0;
                else
                    v_count_reg <= v_count_reg + 10'd1;
            end else begin
                h_count_reg <= h_count_reg + 10'd1;
            end
        end
    end

    assign h_sync_next = (h_count_reg >= (HD + HB)) &&
                         (h_count_reg <= (HD + HB + HR - 1));
    assign v_sync_next = (v_count_reg >= (VD + VB)) &&
                         (v_count_reg <= (VD + VB + VR - 1));

    always @(posedge clk_100MHz or posedge reset) begin
        if (reset) begin
            v_sync_reg <= 1'b0;
            h_sync_reg <= 1'b0;
        end else if (video_on_tick) begin
            v_sync_reg <= v_sync_next;
            h_sync_reg <= h_sync_next;
        end
    end

    assign video_on = (h_count_reg < HD) && (v_count_reg < VD);
    assign hsync    = h_sync_reg;
    assign vsync    = v_sync_reg;
    assign x        = h_count_reg;
    assign y        = v_count_reg;

endmodule