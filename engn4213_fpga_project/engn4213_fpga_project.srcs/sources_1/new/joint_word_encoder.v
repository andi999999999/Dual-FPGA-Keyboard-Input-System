`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.04.2025 20:12:46
// Design Name: 
// Module Name: joint_word_encoder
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


module joint_word_encoder(
    input mode,
    input wire [4:0] code,
    input wire [19:0] symbols_in,
    output [19:0] symbols_out
    );

wire [4:0] s1, s2, s3, s4;

assign symbols_out = {s4, s3, s2, s1};

joint_enc_encoder s1_decoder (.mode(mode), .code(code), .symbol_in(symbols_in[4:0]), .symbol_out(s1));
joint_enc_encoder s2_decoder (.mode(mode), .code(code), .symbol_in(symbols_in[9:5]), .symbol_out(s2));
joint_enc_encoder s3_decoder (.mode(mode), .code(code), .symbol_in(symbols_in[14:10]), .symbol_out(s3));
joint_enc_encoder s4_decoder (.mode(mode), .code(code), .symbol_in(symbols_in[19:15]), .symbol_out(s4));
    

endmodule
