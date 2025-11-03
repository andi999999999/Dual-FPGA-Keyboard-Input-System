`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 22:06:48
// Design Name: 
// Module Name: ps2_edge_detector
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


// COULD JUST USE SYNCHRONIZER HERE INSTEAD OF SYNCING HERE

// Detects falling edge and keeps falling edge true for one cycle (this is when ps2 value should be read in)
module ps2_edge_detector(
    input wire fpga_clk,
    input wire ps2_clk,
    output reg falling_edge
    );
    
// Synchronization Flip Flops, to synchronize external clock and avoid metastability
reg ps2_clk_prev;
    
always @(posedge fpga_clk) begin
    ps2_clk_prev <= ps2_clk;
    
    if ((ps2_clk_prev == 1'b1) && (ps2_clk == 1'b0)) begin
        falling_edge <= 1'b1; // Puls für einen Taktzyklus ausgeben
    end else begin
        falling_edge <= 1'b0;
    end
end
    
endmodule