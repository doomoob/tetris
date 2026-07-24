`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Collision: boundary + board-based collision (uses candidate test_* coords)
//////////////////////////////////////////////////////////////////////////////////
module collision(
    input  wire [9:0] piece_x,
    input  wire [9:0] piece_y,
    input  wire [4:0] piece_id,

    input  wire       board_ready,

    // interface to board
    output reg  [9:0] check_x,
    output reg  [9:0] check_y,
    input  wire       board_occupied,

    output reg        collide
);
    localparam BOARD_LEFT   = 280;
    localparam BOARD_RIGHT  = 360;
    localparam BOARD_BOTTOM = 320;

    // Piece sizes (bounding box used for collision)
    wire [3:0] I_w = 4'd2, I_h = 4'd8;
    wire [3:0] U_w = 4'd8, U_h = 4'd2;

    reg [3:0] W, H;
    always @* begin
        case (piece_id)
            5'd0: begin W = I_w; H = I_h; end
            5'd1: begin W = U_w; H = U_h; end
            default: begin W = I_w; H = I_h; end
        endcase
    end

    // Single bottom-left check coordinate of bounding box
    always @* begin
        check_x = piece_x;
        check_y = piece_y + H - 1;
    end

    always @* begin
        collide = 1'b0;

        if (!board_ready) begin
            collide = 1'b0;
        end else begin
            // Static walls / floor
            if (piece_y + H >= BOARD_BOTTOM)
                collide = 1'b1;
            if (piece_x < BOARD_LEFT)
                collide = 1'b1;
            if (piece_x + W > BOARD_RIGHT)
                collide = 1'b1;

            // Dynamic pile from board
            if (board_occupied)
                collide = 1'b1;
        end
    end

endmodule
