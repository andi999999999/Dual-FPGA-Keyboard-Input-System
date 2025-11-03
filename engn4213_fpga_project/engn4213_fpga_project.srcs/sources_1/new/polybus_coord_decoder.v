`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 15:29:09
// Design Name: 
// Module Name: polybus_coord_decoder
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


module polybus_coord_decoder(
    input [2:0] row, col,
    output [4:0] symbol
    );

reg [4:0] symbol_reg;
assign symbol = symbol_reg;


always @(*) begin
    case (row)
        3'd1 : begin
            case (col)
                3'd1 : symbol_reg = 5'b00001; //A
                3'd3 : symbol_reg = 5'b00010; //b
                3'd4 : symbol_reg = 5'b00011; //C
                3'd5 : symbol_reg = 5'b00100; //d
                default: symbol_reg = 5'd0;
            endcase
        end
        3'd2 : begin
            case (col)
                3'd2 : symbol_reg = 5'b00101; //E
                3'd4 : symbol_reg = 5'b00110; //F
                3'd5 : symbol_reg = 5'b00111; //G
                default: symbol_reg = 5'd0;
            endcase
        end
        3'd3 : begin
            case (col)
                3'd1 : symbol_reg = 5'b01000; //H
                3'd3 : symbol_reg = 5'b01001; //I
                3'd5 : symbol_reg = 5'b01010; //L
                default: symbol_reg = 5'd0;
            endcase
        end
        3'd4 : begin
            case (col)
                3'd1 : symbol_reg = 5'b01011; //n
                3'd2 : symbol_reg = 5'b01100; //O
                3'd4 : symbol_reg = 5'b01101; //P
                default: symbol_reg = 5'd0;
            endcase
        end
        3'd5 : begin
             case (col)
                3'd1 : symbol_reg = 5'b01110; //r
                3'd2 : symbol_reg = 5'b01111; //S
                3'd3 : symbol_reg = 5'b10000; //t
                3'd5 : symbol_reg = 5'b10001; //u
                default: symbol_reg = 5'd0;
             endcase
        end
        default: symbol_reg = 5'd0;
    endcase
end
        

endmodule
