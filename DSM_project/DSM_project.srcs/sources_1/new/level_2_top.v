`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 17:56:46
// Design Name: 
// Module Name: scentence_display_top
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


module level_2_top(
    input wire clk, reset, auto_switch, button_forward, button_back,
    input wire [4:0] symbol,
    
    output wire [7:0] counter_led,
    output wire [19:0] selected_word
    );

// Scentence / Scentence Controller / LED Driver communication
wire [2:0] word_index;

// Scentence Controlling and displaying
scentence_controller controller (.clk(clk), .reset(reset), .word_index(word_index), .auto_mode(auto_switch), .button_forward(button_forward), .button_back(button_back), .symbol(symbol), .counter_led(counter_led), .index_changed());
scentence scentence (.clk(clk), .reset(reset), .word_index(word_index), .selected_word(selected_word));
//back_forward_manager (.clk(clk), .reset(reset), .symbol(symbol), .button_forward(button_forward), .button_back(button_back), .forward(forward), .back(back));

endmodule
