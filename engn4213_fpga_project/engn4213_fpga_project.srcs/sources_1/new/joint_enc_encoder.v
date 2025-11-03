`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 30.04.2025 09:01:00
// Design Name: 
// Module Name: joint_enc_encoder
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


module joint_enc_encoder(
    input wire mode,
    input wire [4:0] symbol_in, code,
    output reg [4:0] symbol_out
    );

reg [4:0] symbol_encoded;

reg [4:0] threshold;
reg [4:0] result_case_2;
reg [4:0] result_case_3;

always @(*) begin
    if (symbol_in == 5'd1) begin
    // Case 1: Input position is 1, output is the code symbol's index
        symbol_encoded = code;
    end else if (symbol_in == 5'd0) begin
        symbol_encoded = 5'd0;
    end else begin
        // Calculate the threshold for comparison (18 - c)
        threshold = 5'd18 - code;

        // Calculate potential results for cases 2 and 3
        result_case_2 = 5'd19 - symbol_in;
        result_case_3 = 5'd18 - symbol_in;

        // Select based on comparison: p_in <= threshold ?
        if (symbol_in <= threshold) begin
            // Case 2: p_in > 1 AND p_in <= 18 - c
            symbol_encoded = result_case_2;
        end else begin
            // Case 3: p_in > 1 AND p_in > 18 - c
            symbol_encoded = result_case_3;
        end
        // Ensure the encoded symbol is within valid range
        if (symbol_encoded > 5'b10001) symbol_encoded = 0;
    end
end
    
always @(*) begin
    case (mode)
        0: symbol_out = symbol_in;
        1: symbol_out = symbol_encoded;     
    endcase
end

endmodule