`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.04.2025 12:13:00
// Design Name: 
// Module Name: level_3_top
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


module level_3_top(
    input wire clk, reset, button_forward, button_back, button_save, button_edit, auto_switch, encryption_switch,
    input wire [4:0] symbol,
    //pmod communication
    input wire in_pmod_ps2_edge, in_pmod_ps2_data, in_pmod_start_pin, 
    output wire out_pmod_start_pin, out_pmod_ps2_clk, out_pmod_ps2_data,
    
    output wire [7:0] counter_led,
    output reg [19:0] selected_word,
    output wire save_mode
    );
// Scentence / Scentence Controller / LED Driver communication
wire [2:0] word_index;
wire [19:0] fsm_word;
wire index_changed;
wire auto_mode;
wire [19:0] unencrypted_word;

// So auto-read only works when save_mode is active, not when edit_mode is active.
assign auto_mode = save_mode & auto_switch;

// Scentence Controlling and displaying
scentence_controller controller (.clk(clk), .reset(reset), .word_index(word_index), .auto_mode(auto_mode), .button_forward(button_forward), 
        .button_back(button_back), .symbol(symbol), .counter_led(counter_led), .index_changed(index_changed));
word_input_fsm keyboard_word_input_fsm (.clk(clk), .reset(reset), .next_word(index_changed), .symbol(symbol), .output_word(fsm_word), .button_edit(button_edit));
sentence_manager manager (.clk(clk), .reset(reset), .word_index(word_index), .input_word(fsm_word), .selected_word(unencrypted_word), .button_save(button_save), .button_edit(button_edit), .save_mode(save_mode));
//back_forward_manager (.clk(clk), .reset(reset), .symbol(symbol), .button_forward(button_forward), .button_back(button_back), .forward(forward), .back(back));

// for wire Encrypted word comunication and receiving logic
wire [19:0] encrypted_word;
wire [4:0] in_pmod_symbol;

// Encrypted word sending, receiving and saving
// word_input_fsm is here also used to save the encrypted word
// next_word in word_input_fsm is here used to reset the word, acts as a "new_word" wire
sender_fsm_board_communication word_sender (.clk(clk), .reset(reset), .word(unencrypted_word), .pmod_data(out_pmod_ps2_data), .pmod_clk(out_pmod_ps2_clk), .start_pin(out_pmod_start_pin), .leds());
receiver_fsm_board_communication encrypted_word_receiver (.clk(clk), .reset(reset), .ps2_edge(in_pmod_ps2_edge), .data(in_pmod_ps2_data), .start_pin(in_pmod_start_pin), .symbol(in_pmod_symbol), .led());
word_input_fsm encrypted_word_input_fsm (.clk(clk), .reset(reset), .next_word(in_pmod_start_pin), .symbol(in_pmod_symbol), .output_word(encrypted_word), .button_edit(1'b0));


// logic for what word is being outputted
always @(*) begin
    if (encryption_switch) selected_word = encrypted_word;
    else selected_word = unencrypted_word;
end

endmodule





