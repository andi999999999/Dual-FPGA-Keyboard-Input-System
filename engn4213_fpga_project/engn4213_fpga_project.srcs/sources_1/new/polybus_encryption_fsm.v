`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 10:21:20
// Design Name: 
// Module Name: polybus_encryption_fsm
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


module polybus_encryption_fsm(
    input wire clk, reset, button_left, button_right, mode, encryption, enc_type,
    output [19:0] symbols
    );

parameter ONE   = 2'd0;
parameter TWO   = 2'd1;
parameter THREE = 2'd2;
parameter FOUR  = 2'd3;

parameter WORD   = 1'd0;
parameter LETTER = 1'd1;

reg [1:0] state, next_state;

reg [5:0] letter_one    = {3'd2, 3'd4}; //(2, 4) = F
reg [5:0] letter_two    = {3'd4, 3'd4}; //(4, 4) = P
reg [5:0] letter_three  = {3'd2, 3'd5}; //(2, 5) = G
reg [5:0] letter_four   = {3'd1, 3'd1}; //(1, 1) = A

wire [2:0] letter_one_enc_row, letter_two_enc_row, letter_three_enc_row, letter_four_enc_row;
wire [2:0] letter_one_enc_col, letter_two_enc_col, letter_three_enc_col, letter_four_enc_col;
wire [4:0] letter_one_symbol, letter_two_symbol, letter_three_symbol, letter_four_symbol;


reg [2:0] curr_letter_row, curr_letter_col;
reg [4:0] curr_letter_symbol;
wire [4:0] curr_letter_row_symbol, curr_letter_col_symbol;

reg [19:0] symbols_reg;
assign symbols = symbols_reg;

// Encrypts the letters using the Polybius square
polybus_letter_encryptor one_encryptor (
    .row_in(letter_one[5:3]),
    .col_in(letter_one[2:0]),
    .encryption(encryption),
    .enc_type(enc_type),
    .row_out(letter_one_enc_row),
    .col_out(letter_one_enc_col)
);
polybus_letter_encryptor two_encryptor (
    .row_in(letter_two[5:3]),
    .col_in(letter_two[2:0]),
    .encryption(encryption),
    .enc_type(enc_type),
    .row_out(letter_two_enc_row),
    .col_out(letter_two_enc_col)
);
polybus_letter_encryptor three_encryptor (
    .row_in(letter_three[5:3]),
    .col_in(letter_three[2:0]),
    .encryption(encryption),
    .enc_type(enc_type),
    .row_out(letter_three_enc_row),
    .col_out(letter_three_enc_col)
);
polybus_letter_encryptor four_encryptor (
    .row_in(letter_four[5:3]),
    .col_in(letter_four[2:0]),
    .encryption(encryption),
    .enc_type(enc_type),
    .row_out(letter_four_enc_row),
    .col_out(letter_four_enc_col)
);

// Decodes the encrypted letters back to their original symbols
polybus_coord_decoder one_decoder (
    .row(letter_one_enc_row),
    .col(letter_one_enc_col),
    .symbol(letter_one_symbol)
);
polybus_coord_decoder two_decoder (
    .row(letter_two_enc_row),
    .col(letter_two_enc_col),
    .symbol(letter_two_symbol)
);
polybus_coord_decoder three_decoder (
    .row(letter_three_enc_row),
    .col(letter_three_enc_col),
    .symbol(letter_three_symbol)
);
polybus_coord_decoder four_decoder (
    .row(letter_four_enc_row),
    .col(letter_four_enc_col),
    .symbol(letter_four_symbol)
);

// Converts the row/column to a symbol for the LED driver
ssd_numeral_symbol_decoder row_symbol_decoder (
    .number(curr_letter_row),
    .symbol(curr_letter_row_symbol)
);
ssd_numeral_symbol_decoder col_symbol_decoder (
    .number(curr_letter_col),
    .symbol(curr_letter_col_symbol)
);

// State register
always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= ONE;
    end else begin
        state <= next_state;
    end
end

// Next state logic
always @(*) begin
    case(state)
        ONE: begin
            if(button_left) next_state = ONE;
            else if(button_right) next_state = TWO;
            else next_state = ONE;
        end
        TWO: begin
            if(button_left) next_state = ONE;
            else if(button_right) next_state = THREE;
            else next_state = TWO;
        end
        THREE: begin
            if(button_left) next_state = TWO;
            else if(button_right) next_state = FOUR;
            else next_state = THREE;
        end
        FOUR: begin
            if(button_left) next_state = THREE;
            else if(button_right) next_state = FOUR;
            else next_state = FOUR;
        end
    endcase
end

// Output logic
always @(*) begin
    case (state)
        ONE: begin
            curr_letter_symbol = letter_one_symbol;
            curr_letter_row = letter_one_enc_row;
            curr_letter_col = letter_one_enc_col;
        end
        TWO: begin
            curr_letter_symbol = letter_two_symbol;
            curr_letter_row = letter_two_enc_row;
            curr_letter_col = letter_two_enc_col;
        end
        THREE: begin
            curr_letter_symbol = letter_three_symbol;
            curr_letter_row = letter_three_enc_row;
            curr_letter_col = letter_three_enc_col;
        end
        FOUR: begin
            curr_letter_symbol = letter_four_symbol;
            curr_letter_row = letter_four_enc_row;
            curr_letter_col = letter_four_enc_col;
        end 
    endcase
end

// Toggle between WORD and LETTER mode
always @(*) begin
    case (mode)
        WORD: begin
            symbols_reg = {letter_four_symbol, letter_three_symbol, letter_two_symbol, letter_one_symbol};
        end
        LETTER: begin
            symbols_reg = {5'd0, curr_letter_col_symbol, curr_letter_row_symbol, curr_letter_symbol};
        end
    endcase
end       


endmodule
