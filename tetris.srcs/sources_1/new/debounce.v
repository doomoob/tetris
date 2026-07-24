`timescale 1ns / 1ps

module debounce(
    input  wire clk,
    input  wire btn_in,
    output wire btn_out
);
    reg [1:0] state = 2'b00;

    always @(posedge clk) begin
        state <= {state[0], btn_in};
    end

    assign btn_out = (state == 2'b01);

endmodule