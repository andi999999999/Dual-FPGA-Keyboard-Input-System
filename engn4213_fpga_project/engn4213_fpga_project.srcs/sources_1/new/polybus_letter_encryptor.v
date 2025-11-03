`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 12:42:31
// Design Name: 
// Module Name: polybus_letter_encryptor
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


module polybus_letter_encryptor(
    input [2:0] row_in, col_in,
    input wire encryption, enc_type,
    output [2:0] row_out, col_out
    );


reg [2:0] col_flip, row_flip;
reg [2:0] row_reg, col_reg;
assign row_out = row_reg;
assign col_out = col_reg;

// For reverse encryption
always @(*) begin
    case(row_in)
        3'd1 : row_flip = 3'd5;
        3'd2 : row_flip = 3'd4;
        3'd3 : row_flip = 3'd3;
        3'd4 : row_flip = 3'd2;
        3'd5 : row_flip = 3'd1;
        default: row_flip = row_in;
    endcase
end

always @(*) begin
    case(col_in)
        3'd1 : col_flip = 3'd5;
        3'd2 : col_flip = 3'd4;
        3'd3 : col_flip = 3'd3;
        3'd4 : col_flip = 3'd2;
        3'd5 : col_flip = 3'd1;
        default: col_flip = col_in;
    endcase
end


always @(*) begin
    if(!encryption) begin
        // No encryption
        row_reg = row_in;
        col_reg = col_in;
    end else if(!enc_type) begin
        // Transpose encryption
        row_reg = col_in;
        col_reg = row_in;
    end
    else begin
        // Reverse encryption
        row_reg = row_flip;
        col_reg = col_flip;
    end
end

endmodule
