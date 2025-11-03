`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12.04.2025 17:11:45
// Design Name: 
// Module Name: scentence_controller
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


module scentence_controller(
    input wire clk, reset, auto_mode, button_forward, button_back, 
    input wire [4:0] symbol,
    
    output reg [2:0] word_index,
    output reg [7:0] counter_led,
    output wire index_changed
    );

parameter LEFT = 5'd18, RIGHT = 5'd19;
    
// controlling of forward and back (keyboard or buttons)
reg keyboard_back, keyboard_forward;
wire back, forward;
    
clockDividerHB #(.THRESHOLD(50_000_000)) clockDiv1Hz (.clk(clk),.reset(reset),.enable(1'b1),.dividedClk(),.beat(beat));

always @(posedge clk) begin
    if (reset) word_index = 3'd0;
    // auto logic
    else if (beat && auto_mode) begin
        word_index <= word_index + 1;
    end else 
    // manual logic
    if (!auto_mode) begin
        if (forward && back) begin
            word_index <= word_index;
        end else if (forward) begin
            word_index <= word_index + 1;
        end else if (back) begin
            word_index <= word_index - 1;
        end 
    end
end

// Used to represent the counter through the LEDs
always @(*) begin
    if (reset) counter_led = 8'b00000000;
    else begin 
        case (word_index)
            3'd0: counter_led = 8'b00000001;
            3'd1: counter_led = 8'b00000011;
            3'd2: counter_led = 8'b00000111;
            3'd3: counter_led = 8'b00001111;
            3'd4: counter_led = 8'b00011111;
            3'd5: counter_led = 8'b00111111;
            3'd6: counter_led = 8'b01111111;
            3'd7: counter_led = 8'b11111111;
            default: counter_led = 8'b00000000;
        endcase
    end
end


// Keyboard back and forth / Button back and forth
assign back = button_back | keyboard_back;
assign forward = button_forward | keyboard_forward;

//index changed, changes each time when either forward or backwards
assign index_changed = back | forward; 



// Logic that recognizes keyboard input of left and right keys
always @(*) begin    
    if (symbol == LEFT) begin 
        keyboard_back <= 1'b1;
    end else keyboard_back <= 1'b0;
    if (symbol == RIGHT) begin
        keyboard_forward <= 1'b1;
    end else keyboard_forward <= 1'b0;
end
                
endmodule
