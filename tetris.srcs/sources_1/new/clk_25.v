`timescale 1ns / 1ps

module clk_25(
    input  wire clk_100MHz,
    input  wire reset,
    output wire tick_25M
);
    reg [1:0] count;

    always @(posedge clk_100MHz or posedge reset) begin
        if (reset)
            count <= 2'b00;
        else
            count <= count + 2'b01;
    end

    assign tick_25M = (count == 2'b00);

endmodule