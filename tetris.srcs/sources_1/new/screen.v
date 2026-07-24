`timescale 1ns / 1ps

module screen(
    input  wire        clk,
    input  wire        video_on,
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire [4:0]  piece_id,
    input  wire [9:0]  piece_x,
    input  wire [9:0]  piece_y,
    input  wire [1:0]  rotation,   // unused
    input  wire        solid_pixel,
    output reg  [11:0] rgb
);
    localparam BOARD_LEFT   = 280;
    localparam BOARD_RIGHT  = 360;
    localparam BOARD_TOP    = 160;
    localparam BOARD_BOTTOM = 320;

    wire [2:0] row_idx  = y[2:0] - piece_y[2:0];
    wire [3:0] rom_addr = {piece_id[0], row_idx};
    wire [7:0] rom_data;

    piece_rom rom_inst(
        .clk  (clk),
        .addr (rom_addr),
        .data (rom_data)
    );

    wire in_box = (x >= piece_x) && (x < piece_x + 8) &&
                  (y >= piece_y) && (y < piece_y + 8);

    wire piece_active = in_box && rom_data[7 - (x - piece_x)];

    wire board_border = (x == BOARD_LEFT  || x == BOARD_RIGHT ||
                         y == BOARD_TOP   || y == BOARD_BOTTOM);

    always @* begin
        if (!video_on)
            rgb = 12'h000;
        else if (piece_active)
            rgb = 12'hF00;
        else if (solid_pixel)
            rgb = 12'hAAA;
        else if (board_border)
            rgb = 12'h00F;
        else
            rgb = 12'hFFF;
    end

endmodule