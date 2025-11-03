`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 20:34:39
// Design Name: 
// Module Name: led_decoder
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


module led_decoder(
    input wire [4:0] symbol,
    output reg [6:0] seg
    );
    

always @(*) begin
    case(symbol)
        5'b00000: seg = 7'b0001000; // A
        5'b00001: seg = 7'b1100000; // b
        5'b00010: seg = 7'b0110001; // C
        5'b00011: seg = 7'b1000010; // d
        5'b00100: seg = 7'b0110000; // E
        5'b00101: seg = 7'b0111000; // F
        5'b00110: seg = 7'b0100000; // G
        5'b00111: seg = 7'b1101000; // H
        5'b01000: seg = 7'b1111001; // I
        5'b01001: seg = 7'b1110001; // L
        5'b01010: seg = 7'b1101010; // n
        5'b01011: seg = 7'b0000001; // O
        5'b01100: seg = 7'b0111000; // P
        5'b01101: seg = 7'b1111010; // r
        5'b01110: seg = 7'b0100100; // S
        5'b01111: seg = 7'b1110000; // t
        5'b10000: seg = 7'b1000000; // u
        default : seg = 7'b1111111; // default case
    endcase    
end

endmodule
