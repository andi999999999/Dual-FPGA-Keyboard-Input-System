`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.04.2025 22:06:06
// Design Name: 
// Module Name: level_1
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


module level_1(
    input wire clk, reset, update_switch, 
    input wire [4:0] symbol_in,
    
    output reg [4:0] symbol_out
    );
    
always @(posedge clk) begin
    if (reset) begin
        symbol_out <= 5'd0;
    end else if (symbol_in != 5'd0 && update_switch) begin
        symbol_out <= symbol_in;
    end
end
    
endmodule
