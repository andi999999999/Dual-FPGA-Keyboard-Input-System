`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 18:13:42
// Design Name: 
// Module Name: spot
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


module spot (
input wire clk,
input wire spot_in,
output wire spot_out);

reg pipe;

always @(posedge clk) begin
    pipe <= spot_in;
end

assign spot_out = spot_in & ~pipe;

endmodule