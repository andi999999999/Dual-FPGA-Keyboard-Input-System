`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 28.04.2025 13:07:00
// Design Name: 
// Module Name: receiver_fsm_board_communication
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


// Currently would need a input clock that only ticks when intput is actually being sent. If this is too hard to do, would need to add an additional state + additional one input (6 bit sent rather than 5) because of saving logic
// wouldnt be an issue
module receiver_fsm_board_communication(
    input wire clk, reset, ps2_edge, data, start_pin,
    output reg [4:0] symbol,
    
    output wire [7:0] led
    );
    
// states
parameter CLEAR=3'b000, DATA0=3'b001, DATA1=3'b011, DATA2=3'b010, DATA3=3'b110, DATA4=3'b111, SAVE=3'b101;

reg [2:0] state, nextstate;
reg [1:0] counter; // scentence logic
reg [4:0] input_letter;
//reg enable; // used to enable reseting clock when in IDLE
reg [4:0] input_standard_order;

// NEXT STATE LOGIC - combinational
always @(*) begin
    case(state)
        DATA0: begin
            if(ps2_edge && (start_pin || counter != 2'd0)) nextstate = DATA1;
            else nextstate = DATA0;
        end
        DATA1: begin
            if(ps2_edge) nextstate = DATA2;
            else nextstate = DATA1;
        end
        DATA2: begin
            if(ps2_edge) nextstate = DATA3;
            else nextstate = DATA2;
        end
        DATA3: begin
            if(ps2_edge) nextstate = DATA4;
            else nextstate = DATA3;
        end
        DATA4: begin
            if(ps2_edge) nextstate = SAVE;
            else nextstate = DATA4;
        end
        SAVE: begin
            nextstate = CLEAR; // only used to output the word, before deletion
        end
        CLEAR: begin 
            if(input_letter == 5'd0) nextstate = DATA0;
            else nextstate = CLEAR;
        end
    endcase
end



// counts up one time each run, this enables that a whole word/(scentence) is inputted after start bit has been sent
always @(posedge clk) begin
    if (reset || start_pin) counter = 2'd0;
    else if(state == DATA1 && ps2_edge) begin
        counter = counter + 1;
    end
end

// STATE MEMORY - sequential
always @(posedge clk) begin
    if(reset) begin
        state <= DATA0;
    end else state <= nextstate;
end

// sequential logic for value saving
always @(posedge clk) begin
    if (reset || state == CLEAR) begin
        input_letter <= 5'd0;
    end else if((state == DATA0 || state == DATA1 || state == DATA2 || state == DATA3 || state == DATA4) && ps2_edge) begin
        input_letter <= {input_letter[4:0], data};
    end
end

always @(*) begin
    input_standard_order[0] = input_letter[4];
    input_standard_order[1] = input_letter[3];
    input_standard_order[2] = input_letter[2];
    input_standard_order[3] = input_letter[1];
    input_standard_order[4] = input_letter[0];
end

// OUTPUT LOGIC - combinational
// assigns symbol only for a clock cycle
always @(*) begin
    if(reset) symbol <= 5'd0;
    
    if (state == SAVE) begin
        symbol = input_standard_order;
    end else symbol = 5'd0;
end

endmodule
