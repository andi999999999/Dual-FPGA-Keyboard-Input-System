`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 18.04.2025 14:34:02
// Design Name: 
// Module Name: word_input_fsm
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


module word_input_fsm(
    input wire clk, reset, next_word, button_edit,
    input wire [4:0] symbol,
    
    output reg [19:0] output_word
    );
    
// states
parameter IDLE=3'b000, LETTER1=3'b001, LETTER2=3'b011, LETTER3=3'b010, LETTER4=3'b110;

reg [2:0] state, nextstate;

reg [2:0] current_index;
//reg [2:0] last_index;

// NEXT STATE LOGIC - combinational
always @(*) begin    
    case(state)
        IDLE: begin
            if(output_word == 20'd0 /* not implemented: || last_index != current_index*/) nextstate = LETTER1;
            else nextstate = IDLE;
        end
        LETTER1: begin
            //checks if there is a letter saved at the corresponding place in the word
            if(output_word[4:0] != 5'd0) nextstate = LETTER2;
            else nextstate = LETTER1;
        end
        LETTER2: begin
            if(output_word[9:5] != 5'd0) nextstate = LETTER3;
            else nextstate = LETTER2;
        end
        LETTER3: begin
            if(output_word[14:10] != 5'd0) nextstate = LETTER4;
            else nextstate = LETTER3;
        end
        LETTER4: begin
            if(output_word[19:15] != 5'd0) nextstate = IDLE;
            else nextstate = LETTER4;
        end
    endcase
end

// STATE MEMORY - sequential
always @(posedge clk) begin
    if(reset || next_word || button_edit) begin
        state <= IDLE;
    end else state <= nextstate;
end

// Addition output_word update
always @(posedge clk) begin
    if(reset || next_word || button_edit) begin
        output_word <= 20'd0;
    end else if (symbol != 5'd0) begin
        case (state)
            LETTER1: output_word[4:0]   <= symbol;
            LETTER2: output_word[9:5]   <= symbol;
            LETTER3: output_word[14:10] <= symbol;
            LETTER4: output_word[19:15] <= symbol;
            default: output_word <= output_word;
        endcase
    end
end

// OUTPUT LOGIC - combinational
// none, as output_word is directly used as output

endmodule
