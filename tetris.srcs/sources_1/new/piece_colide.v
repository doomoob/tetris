`timescale 1ns / 1ps

module piece_collide(
    input  wire [9:0] piece_x,
    input  wire [9:0] piece_y,
    input  wire [4:0] piece_id,

    input  wire       board_ready,
    input  wire       board_occupied,

    output reg  [9:0] check_x,
    output reg  [9:0] check_y,
    output reg        collide
);
    localparam BOARD_LEFT   = 280;
    localparam BOARD_RIGHT  = 360;
    localparam BOARD_BOTTOM = 320;

    // width/height of bounding box
    reg [3:0] W, H;
    always @* begin
        case (piece_id)
            5'd0: begin W = 4'd2; H = 4'd8; end // I vertical
            5'd1: begin W = 4'd8; H = 4'd2; end // _ horizontal
            default: begin W = 4'd2; H = 4'd8; end
        endcase
    end

    // bottom-left of piece footprint for board query
    always @* begin
        check_x = piece_x;
        check_y = piece_y + H - 1;
    end

    always @* begin
        collide = 1'b0;

        if (!board_ready) begin
            collide = 1'b0;
        end else begin
            // floor
            if (piece_y + H >= BOARD_BOTTOM)
                collide = 1'b1;

            // left/right walls
            if (piece_x < BOARD_LEFT)
                collide = 1'b1;
            if (piece_x + W > BOARD_RIGHT)
                collide = 1'b1;

            // dynamic pile
            if (board_occupied)
                collide = 1'b1;
        end
    end

endmodule