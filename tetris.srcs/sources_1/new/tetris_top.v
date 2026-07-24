//==================== tetris_top.v ====================
`timescale 1ns / 1ps

module tetris_top(
    input  wire        clk_100MHz,
    input  wire        reset,
    input  wire        btnL,
    input  wire        btnR,
    input  wire        btnU,
    input  wire        btnD,
    output wire        hsync,
    output wire        vsync,
    output wire [11:0] rgb
);
    // VGA timing
    wire       tick_25M;
    wire       video_on;
    wire [9:0] x, y;

    vga_controller vga_inst (
        .clk_100MHz    (clk_100MHz),
        .reset         (reset),
        .video_on_tick (tick_25M),
        .video_on      (video_on),
        .hsync         (hsync),
        .vsync         (vsync),
        .x             (x),
        .y             (y)
    );

    clk_25 clock_gen (
        .clk_100MHz (clk_100MHz),
        .reset      (reset),
        .tick_25M   (tick_25M)
    );

    // Debounced controls
    wire move_left;
    wire move_right;
    wire move_down;
    wire rotate;

    debounce dbL (.clk(clk_100MHz), .btn_in(btnL), .btn_out(move_left));
    debounce dbR (.clk(clk_100MHz), .btn_in(btnR), .btn_out(move_right));
    debounce dbD (.clk(clk_100MHz), .btn_in(btnD), .btn_out(move_down));
    debounce dbU (.clk(clk_100MHz), .btn_in(btnU), .btn_out(rotate));

    // Piece / board / collision signals
    wire [4:0] piece_id;
    wire [9:0] piece_x, piece_y;
    wire [1:0] rotation;

    wire       merge_sig;
    wire [4:0] merge_id;
    wire [9:0] merge_x, merge_y;

    wire       board_ready;
    wire       collide;

    wire [9:0] test_x, test_y;
    wire [4:0] test_id;

    wire [9:0] coll_check_x, coll_check_y;
    wire       board_occupied;

    wire       pixel_is_solid;

    // BOARD (stores pile, answers collision queries for bottom row)
    board board_inst (
        .clk           (clk_100MHz),
        .reset         (reset),

        .merge         (merge_sig),
        .merge_id      (merge_id),
        .merge_x       (merge_x),
        .merge_y       (merge_y),

        .coll_piece_id (test_id),
        .coll_check_x  (coll_check_x),
        .coll_check_y  (coll_check_y),
        .board_occupied(board_occupied),
        .ready         (board_ready),

        .pixel_x       (x),
        .pixel_y       (y),
        .pixel_on      (pixel_is_solid)
    );

    // PIECE CONTROLLER
    piece_controller pc (
        .clk         (clk_100MHz),
        .reset       (reset),
        .board_ready (board_ready),

        .move_left   (move_left),
        .move_right  (move_right),
        .move_down   (move_down),
        .rotate      (rotate),

        .merge_out   (merge_sig),
        .merge_id    (merge_id),
        .merge_x     (merge_x),
        .merge_y     (merge_y),

        .piece_id    (piece_id),
        .piece_x     (piece_x),
        .piece_y     (piece_y),
        .rotation    (rotation),

        .test_x      (test_x),
        .test_y      (test_y),
        .test_id     (test_id),
        .collide     (collide)
    );

    // PIECE-BOARD COLLISION (bottom row + walls)
    piece_collide pcol (
        .piece_x        (test_x),
        .piece_y        (test_y),
        .piece_id       (test_id),
        .board_ready    (board_ready),
        .board_occupied (board_occupied),
        .check_x        (coll_check_x),
        .check_y        (coll_check_y),
        .collide        (collide)
    );

    // SCREEN
    screen sc (
        .clk         (clk_100MHz),
        .video_on    (video_on),
        .x           (x),
        .y           (y),
        .piece_id    (piece_id),
        .piece_x     (piece_x),
        .piece_y     (piece_y),
        .rotation    (rotation),
        .solid_pixel (pixel_is_solid),
        .rgb         (rgb)
    );

endmodule
