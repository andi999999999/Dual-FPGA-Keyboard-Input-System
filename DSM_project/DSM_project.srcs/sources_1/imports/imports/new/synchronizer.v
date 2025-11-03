`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11.04.2025 16:26:41
// Design Name: 
// Module Name: synchronizer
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


module synchronizer(
    input wire clk,
    input wire reset,
    input wire async_in,
    output wire sync_out
    );
    
reg [2:0] sync_reg;
integer i;

always @(posedge clk) begin
    if (reset) begin
        sync_reg <= 3'd0;
    end else begin
        sync_reg[0] <= async_in;
        
        for (i = 0; i < 2; i = i+1) begin
            sync_reg[i+1] <= sync_reg[i];
        end
    end
end

assign sync_out = sync_reg[2];
      
    
endmodule
