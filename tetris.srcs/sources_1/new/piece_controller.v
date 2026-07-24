`timescale 1ns / 1ps

module piece_controller(
    input  wire       clk,
    input  wire       reset,
    input  wire       board_ready,

    input  wire       move_left,
    input  wire       move_right,
    input  wire       move_down,
    input  wire       rotate,

    output reg        merge_out,
    output reg [4:0]  merge_id,
    output reg [9:0]  merge_x,
    output reg [9:0]  merge_y,

    output reg [4:0]  piece_id,
    output reg [9:0]  piece_x,
    output reg [9:0]  piece_y,
    output reg [1:0]  rotation,

    output reg [9:0]  test_x,
    output reg [9:0]  test_y,
    output reg [4:0]  test_id,
    input  wire       collide
);
    localparam START_X = 320;
    localparam START_Y = 160;

    reg [1:0] next_rot_val;
    reg [4:0] next_rot_id;

    // candidate next state (used by piece_collide)
    always @* begin
        test_x = piece_x;
        test_y = piece_y;
        test_id = piece_id;

        next_rot_val = rotation + 2'd1;
        next_rot_id  = (piece_id == 5'd0) ? 5'd1 : 5'd0;

        if (rotate)
            test_id = next_rot_id;
        else if (move_down)
            test_y = piece_y + 10'd2;
        else if (move_left)
            test_x = piece_x - 10'd2;
        else if (move_right)
            test_x = piece_x + 10'd2;
    end

    // state update + merge position latching
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            piece_id   <= 5'd0;
            piece_x    <= START_X;
            piece_y    <= START_Y;
            rotation   <= 2'd0;
            merge_out  <= 1'b0;
            merge_id   <= 5'd0;
            merge_x    <= 10'd0;
            merge_y    <= 10'd0;
        end else begin
            merge_out <= 1'b0; // default

            if (!board_ready) begin
                // hold while board is writing
            end else begin
                // merge when trying to move down into collision
                if (move_down && collide) begin
                    // latch current safe position for board merge
                    merge_out <= 1'b1;
                    merge_id  <= piece_id;
                    merge_x   <= piece_x;
                    merge_y   <= piece_y;

                    // spawn new piece at top
                    piece_x  <= START_X;
                    piece_y  <= START_Y;
                    piece_id <= (piece_id == 5'd0) ? 5'd1 : 5'd0;
                    rotation <= 2'd0;
                end
                // normal moves
                else if (rotate && !collide) begin
                    rotation <= next_rot_val;
                    piece_id <= next_rot_id;
                end
                else if (move_down && !collide) begin
                    piece_y <= piece_y + 10'd2;
                end
                else if (move_left && !collide) begin
                    piece_x <= piece_x - 10'd2;
                end
                else if (move_right && !collide) begin
                    piece_x <= piece_x + 10'd2;
                end
            end
        end
    end

endmodule