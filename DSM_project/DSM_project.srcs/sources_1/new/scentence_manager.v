`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.04.2025 14:36:01
// Design Name: 
// Module Name: scentence_manager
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


module scentence_manager(
    input wire reset, clk, [2:0] word_index, button_save, button_edit,
    input wire [19:0] input_word,
    
    output reg [19:0] selected_word,
    output reg save_mode
    );
reg [19:0] word_0;
reg [19:0] word_1;
reg [19:0] word_2;
reg [19:0] word_3;
reg [19:0] word_4;
reg [19:0] word_5;
reg [19:0] word_6;
reg [19:0] word_7;

reg [2:0] previous_index;



// Save button, when clicked scentence is saved
// When edit button is clicked, edit mode is entered and also current word is reset
always @(posedge clk) begin
    if(reset) save_mode  <= 1'b0;
    if (button_save) save_mode <= 1'b1;
    if (button_edit) save_mode <= 1'b0;
end

// Manages input
always @(posedge clk) begin
    if (reset) begin
        word_0 <= 20'd0;
        word_1 <= 20'd0;
        word_2 <= 20'd0;
        word_3 <= 20'd0;
        word_4 <= 20'd0;
        word_5 <= 20'd0;
        word_6 <= 20'd0;
        word_7 <= 20'd0;
    end else if (!save_mode) begin
        case (word_index)
            3'd0: word_0 <= input_word;
            3'd1: word_1 <= input_word;
            3'd2: word_2 <= input_word;
            3'd3: word_3 <= input_word;
            3'd4: word_4 <= input_word;
            3'd5: word_5 <= input_word;
            3'd6: word_6 <= input_word;
            3'd7: word_7 <= input_word;
        endcase
    end
end

// Output correct word according to index
always @(*) begin
    if (reset) selected_word = 20'd0;
    else begin
        case (word_index)
            3'd0: selected_word = word_0;
            3'd1: selected_word = word_1;
            3'd2: selected_word = word_2;
            3'd3: selected_word = word_3;
            3'd4: selected_word = word_4;
            3'd5: selected_word = word_5;
            3'd6: selected_word = word_6;
            3'd7: selected_word = word_7;
            default: selected_word = {20'd0};
        endcase
    end
end

endmodule
