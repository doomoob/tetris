`timescale 1ns / 1ps

module board(
    input  wire       clk,
    input  wire       reset,

    // merge request from piece_controller (fixed coordinates at collision time)
    input  wire       merge,
    input  wire [4:0] merge_id,
    input  wire [9:0] merge_x,
    input  wire [9:0] merge_y,

    // collision query: candidate bottom row of a piece
    input  wire [4:0] coll_piece_id,
    input  wire [9:0] coll_check_x,
    input  wire [9:0] coll_check_y,
    output wire       board_occupied,   // 1 if any cell in bottom row footprint is set
    output wire       ready,            // 0 while merging to RAM

    // render interface
    input  wire [9:0] pixel_x,
    input  wire [9:0] pixel_y,
    output wire       pixel_on
);
    localparam BOARD_LEFT   = 280;
    localparam BOARD_RIGHT  = 360;
    localparam BOARD_TOP    = 160;
    localparam BOARD_BOTTOM = 320;

    // 160 rows x 80 columns, 1 bit per cell
    (* ram_style = "block" *)
    reg [79:0] grid [0:159];

    integer i;
    initial begin
        for (i = 0; i < 160; i = i + 1)
            grid[i] = 80'b0;
    end

    // Dimensions for merge (current piece being merged)
    reg [3:0] merge_W, merge_H;
    always @* begin
        case (merge_id)
            5'd0: begin merge_W = 4'd2; merge_H = 4'd8; end // I vertical
            5'd1: begin merge_W = 4'd8; merge_H = 4'd2; end // _ horizontal
            default: begin merge_W = 4'd2; merge_H = 4'd8; end
        endcase
    end

    // Dimensions for collision query (bottom row width)
    reg [3:0] coll_W;
    always @* begin
        case (coll_piece_id)
            5'd0: coll_W = 4'd2;
            5'd1: coll_W = 4'd8;
            default: coll_W = 4'd2;
        endcase
    end

    // Merge state machine
    reg [5:0] write_counter;
    reg       writing_active;

    reg [9:0] latched_x, latched_y;
    reg [3:0] latched_W, latched_H;

    wire [2:0] wr_i = write_counter[5:3];
    wire [2:0] wr_j = write_counter[2:0];

    wire [9:0] write_row = latched_y - BOARD_TOP  + wr_i;
    wire [9:0] write_col = latched_x - BOARD_LEFT + wr_j;

    assign ready = ~writing_active;

    // control FSM
    always @(posedge clk or posedge reset) begin
        if (reset) begin
            writing_active <= 1'b0;
            write_counter  <= 6'd0;
            latched_x      <= 10'd0;
            latched_y      <= 10'd0;
            latched_W      <= 4'd0;
            latched_H      <= 4'd0;
        end else begin
            if (merge && !writing_active) begin
                writing_active <= 1'b1;
                write_counter  <= 6'd0;
                latched_x      <= merge_x;
                latched_y      <= merge_y;
                latched_W      <= merge_W;
                latched_H      <= merge_H;
            end else if (writing_active) begin
                if (write_counter == 6'd63)
                    writing_active <= 1'b0;
                else
                    write_counter  <= write_counter + 6'd1;
            end
        end
    end

    // actual RAM write
    always @(posedge clk) begin
        if (writing_active) begin
            if (wr_i < latched_H && wr_j < latched_W) begin
                if (write_row < 160 && write_col < 80)
                    grid[write_row][write_col] <= 1'b1;
            end
        end
    end

    // board_occupied: check entire bottom row footprint of candidate piece
    wire inside_y = (coll_check_y >= BOARD_TOP)  &&
                    (coll_check_y <  BOARD_BOTTOM);

    wire [9:0] row_idx   = coll_check_y - BOARD_TOP;
    wire [9:0] col_start = coll_check_x - BOARD_LEFT;

    reg occ;
    integer c;

    always @* begin
        if (!ready) begin
            occ = 1'b0;
        end else if (!inside_y) begin
            occ = 1'b0;
        end else begin
            occ = 1'b0;
            // Only trust when horizontally inside board;
            // near walls, piece_collide handles bounds.
            if (coll_check_x >= BOARD_LEFT &&
                (coll_check_x + coll_W) <= BOARD_RIGHT &&
                row_idx < 160) begin
                for (c = 0; c < 8; c = c + 1) begin
                    if (c < coll_W) begin
                        if ((col_start + c) < 80) begin
                            if (grid[row_idx][col_start + c])
                                occ = 1'b1;
                        end
                    end
                end
            end
        end
    end

    assign board_occupied = occ;

    // render mapping
    wire valid_pixel = (pixel_x >= BOARD_LEFT) && (pixel_x < BOARD_RIGHT) &&
                       (pixel_y >= BOARD_TOP)  && (pixel_y < BOARD_BOTTOM);

    wire [9:0] pix_row = pixel_y - BOARD_TOP;
    wire [9:0] pix_col = pixel_x - BOARD_LEFT;

    assign pixel_on = (valid_pixel &&
                       (pix_row < 160) &&
                       (pix_col < 80)) ?
                      grid[pix_row][pix_col] : 1'b0;

endmodule