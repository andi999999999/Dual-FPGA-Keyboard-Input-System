`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 15:42:16
// Design Name: 
// Module Name: ssd_numeral_symbol_decoder
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module ssd_numeral_symbol_decoder(
    input [2:0] number,
    output [4:0] symbol
    );

reg [4:0] symbol_reg;
assign symbol = symbol_reg;
always @(*) begin
    case (number)
        3'd0: symbol_reg = 5'b00000;
        3'd1: symbol_reg = 5'b01001;
        3'd2: symbol_reg = 5'b10010;
        3'd3: symbol_reg = 5'b10011;
        3'd4: symbol_reg = 5'b10100;
        3'd5: symbol_reg = 5'b01111;
        default: symbol_reg = 5'b00000;
    endcase
end

endmodule
