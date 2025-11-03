`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06.03.2025 15:34:15
// Design Name: 
// Module Name: clockDividerHB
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


module clockDividerHB #(parameter integer THRESHOLD = 62_500_000) (
    input wire clk, reset, enable,
    output wire beat,
    output reg dividedClk
);

reg [31:0] counter;

// resets/increases counter
always @(posedge clk) begin 
    if (reset == 1'b1 || counter >= THRESHOLD-1) begin 
        counter <= 32'd0;
    end else if (enable == 1'b1) begin
        counter <= counter + 1'b1;
    end
end

// resets divided clock and sets dividedClk to false when reaching threshold
always @(posedge clk) begin 
    if (reset == 1'b1) begin
        dividedClk <= 1'b0;
    end else if (counter >= THRESHOLD -1) begin
        dividedClk <= ~dividedClk;
    end
end

assign beat = (counter == THRESHOLD-1) & (dividedClk);


endmodule
