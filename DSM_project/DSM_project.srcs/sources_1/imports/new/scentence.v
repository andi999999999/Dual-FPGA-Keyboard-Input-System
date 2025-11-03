`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.04.2025 22:41:57
// Design Name: 
// Module Name: scentence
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


module scentence(
    input wire reset, clk, [2:0] word_index,
    output reg [19:0] selected_word
    );
    
parameter EMPTY = 5'd0, A = 5'd1, B = 5'd2, C = 5'd3, D = 5'd4, E = 5'd5, F = 5'd6, G = 5'd7, H = 5'd8, I = 5'd9;
parameter L = 5'd10, N = 5'd11, O = 5'd12, P = 5'd13, R = 5'd14, S = 5'd15, T = 5'd16, U = 5'd17;

// Words, turned around for correct representation on the display
parameter WORD_0 = {EMPTY, E,   H,   T}; // "THE "
parameter WORD_1 = {EMPTY, G,   I,   B}; // "BIG "
parameter WORD_2 = {R,     A,   E,   B}; // "BEAR"
parameter WORD_3 = {EMPTY, E,   T,   A}; // "ATE "
parameter WORD_4 = {EMPTY, E,   H,   T}; // "THE "
parameter WORD_5 = {EMPTY, T,   A,   F}; // "FAT "
parameter WORD_6 = {E,     U,   L,   B}; // "BLUE"
parameter WORD_7 = {L,     A,   E,   S}; // "SEAL"

always @(*) begin
    if (reset) selected_word = 20'd0;
    else begin
        case (word_index)
            3'd0: selected_word = WORD_0;
            3'd1: selected_word = WORD_1;
            3'd2: selected_word = WORD_2;
            3'd3: selected_word = WORD_3;
            3'd4: selected_word = WORD_4;
            3'd5: selected_word = WORD_5;
            3'd6: selected_word = WORD_6;
            3'd7: selected_word = WORD_7;
            default: selected_word = {20'd0};
        endcase
    end
end
endmodule
