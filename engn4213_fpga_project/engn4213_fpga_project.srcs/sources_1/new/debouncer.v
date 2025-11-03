`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 18:09:19
// Design Name: 
// Module Name: debouncer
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


module debouncer (
input wire switchIn,
input wire clk,
input wire reset,
output wire debounceout);


wire beat;

clockDividerHB #(.THRESHOLD(1_000_000)) heart (.clk(clk),.reset(reset),.enable(1'b1),.dividedClk(),.beat(beat));

reg[2:0] pipeline;
always @(posedge clk) begin
    if (beat) begin
        pipeline[0] <= switchIn;
        pipeline[1] <= pipeline[0];
        pipeline[2] <= pipeline[1];
    end
end

assign debounceout = &pipeline;

endmodule
