`timescale 1ns / 1ps

module piece_rom(
    input  wire       clk,
    input  wire [3:0] addr,   // {piece_id[0], row[2:0]}
    output reg  [7:0] data
);
    (* rom_style = "block" *)
    reg [7:0] rom [0:15];

    initial begin
        // piece I  (id 0, rows 0..7)
        rom[4'h0] = 8'b00110000;
        rom[4'h1] = 8'b00110000;
        rom[4'h2] = 8'b00110000;
        rom[4'h3] = 8'b00110000;
        rom[4'h4] = 8'b00110000;
        rom[4'h5] = 8'b00110000;
        rom[4'h6] = 8'b00110000;
        rom[4'h7] = 8'b00110000;

        // piece _  (id 1, rows 8..15)
        rom[4'h8] = 8'b00000000;
        rom[4'h9] = 8'b00000000;
        rom[4'hA] = 8'b00000000;
        rom[4'hB] = 8'b00000000;
        rom[4'hC] = 8'b11111111;
        rom[4'hD] = 8'b11111111;
        rom[4'hE] = 8'b00000000;
        rom[4'hF] = 8'b00000000;
    end

    always @(posedge clk) begin
        data <= rom[addr];
    end

endmodule