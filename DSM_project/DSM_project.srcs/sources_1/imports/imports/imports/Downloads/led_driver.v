`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 17:56:03
// Design Name: 
// Module Name: led_driver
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


module led_driver(
    input wire clk, reset,
    input wire [19:0] symbols, //the symbols as inputs, each letter to correspodning digit in alphabet
    output reg [6:0] seg, // drives the single ssd
    output reg [3:0] an // for circling through the active display
    );
    
reg [1:0] active_led;

wire beat;

reg [4:0] symbol_reg;

wire [4:0] symbol;

assign symbol = symbol_reg; // no use i believe


clockDividerHB #(.THRESHOLD(100_000)) heart (.clk(clk),.reset(reset),.enable(1'b1),.dividedClk(),.beat(beat));

// cycles through the displays
always @(posedge clk) begin
    if (beat) begin
        active_led <= active_led + 1;
    end
end

// cycles through displays, activating each one individually, while setting the corresponding symbol
always @(*) begin
    case (active_led)
        2'b00: begin
            an = 4'b0111;
            symbol_reg = symbols[4:0];
        end
        2'b01: begin
            an = 4'b1011;
            symbol_reg = symbols[9:5];
        end
        2'b10: begin
            an = 4'b1101;
            symbol_reg = symbols[14:10];
        end
        2'b11: begin
            an = 4'b1110;
            symbol_reg = symbols[19:15];
        end
        default: begin
            an = 4'b1111;
            symbol_reg = 5'b00000; 
        end
    endcase
end

// decodes symbol value to ssd values
always @(*) begin
    case(symbol)
        5'b00000: seg = 7'b1111111; // full array as standard (nothing displayed)
        5'b00001: seg = 7'b0001000; // A
        5'b00010: seg = 7'b0000011; // b
        5'b00011: seg = 7'b1000110; // C
        5'b00100: seg = 7'b0100001; // d
        5'b00101: seg = 7'b0000110; // E
        5'b00110: seg = 7'b0001110; // F
        5'b00111: seg = 7'b0000010; // G
        5'b01000: seg = 7'b0001001; // H
        5'b01001: seg = 7'b1111001; // I
        5'b01010: seg = 7'b1000111; // L
        5'b01011: seg = 7'b0101011; // n
        5'b01100: seg = 7'b1000000; // O
        5'b01101: seg = 7'b0001100; // P
        5'b01110: seg = 7'b0101111; // r
        5'b01111: seg = 7'b0010010; // S
        5'b10000: seg = 7'b0000111; // t
        5'b10001: seg = 7'b1100011; // u
        default : seg = 7'b1111111; // full array for error cases (nothing displayed)
    endcase    
end

endmodule
