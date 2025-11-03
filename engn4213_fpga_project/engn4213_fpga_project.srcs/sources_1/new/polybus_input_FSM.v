`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 13.04.2025 16:38:01
// Design Name: 
// Module Name: polybus_input_FSM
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


module polybus_input_FSM(
    input wire clk, reset, button,
    input wire mode,
    output [19:0] symbols,
    output [13:0] leds,
    output [4:0] letter_symbol_out
    );

parameter ROW=2'd0,COL=2'd1,ERR=2'd2,DIS=2'd3;

reg [1:0] state, next_state;

wire col_beat, row_beat;

reg [2:0] row, col;

wire [4:0] letter_symbol, row_symbol, column_symbol;
reg [4:0] letter_symbol_dis, row_symbol_dis, column_symbol_dis;

assign symbols = {5'd0, column_symbol_dis, row_symbol_dis, letter_symbol_dis};
assign letter_symbol_out = letter_symbol;

reg [3:0] state_led;
reg [4:0] row_led;
reg [4:0] col_led;

assign leds = {row_led, col_led, state_led};

always @(posedge clk or posedge reset) begin
    if (reset) begin
        state <= ROW;
    end else begin
        state <= next_state;
    end
end

reg onesec_since;
reg [31:0] since_cntr;
wire transition;
reg start;

assign transition = onesec_since;

always @(posedge clk or posedge reset) begin
    if (button || reset) begin
        since_cntr <= 32'd0;
    end else if (start) begin
        since_cntr <= since_cntr + 1'b1;
    end
end

always @(posedge clk or posedge reset) begin
    if (reset) begin
        onesec_since <= 0;
        start <= 0;
    end else if (button) begin
        onesec_since <= 0;
        start <= 1;
    end else if (since_cntr == 32'd100_000_000) begin
        onesec_since <= 1;
    end
end

always @(posedge clk or posedge reset) begin
     if (reset) begin
        row <= 0;
        col <= 0;
     end else if (button) begin
        case (state)
            ROW: begin
                row <= row + 1;
            end
            COL: begin
                col <= col + 1;
            end
            default: begin
                row <= 1;
                col <= 0;
            end
        endcase
     end
end
       
//next state logic
always @(*) begin
    case(state)
        ROW: begin
            if(row > 5) begin
                next_state = ERR;
            end else if(row) begin
                if (transition) begin
                    next_state = COL;
                end else begin
                    next_state = ROW;
                end
            end else begin
                next_state = ROW;
            end
        end
        COL: begin
            if(col > 5) begin
                next_state = ERR;
            end else if(col) begin
                if (transition) begin
                    next_state = DIS;
                end else begin
                    next_state = COL;
                end
             end else begin
                next_state = COL;
             end
        end
        DIS: begin
            if(button) begin
                next_state = ROW;
            end else begin
                next_state = DIS;
            end
        end
        ERR: begin
            if(button) begin
                next_state = ROW;
             end else begin
                next_state = ERR;
             end
        end
     endcase
end



polybus_coord_decoder letter_decoder (.row(row), .col(col), .symbol(letter_symbol));
ssd_numeral_symbol_decoder row_symbol_decoder (.number(row), .symbol(row_symbol));
ssd_numeral_symbol_decoder col_symbol_decoder (.number(col), .symbol(column_symbol));


always @(*) begin
    if(state == DIS && mode) begin
        row_symbol_dis = row_symbol;
        column_symbol_dis = column_symbol;
    end else begin
        row_symbol_dis = 5'd0;
        column_symbol_dis = 5'd0;
    end
end

always @(*) begin
    if(state == DIS) letter_symbol_dis = letter_symbol;
    else letter_symbol_dis = 5'd0;
end
 
 always @(*) begin
    case (state)
        ROW: state_led = 16'b0001;
        COL: state_led = 16'b0010;
        ERR: state_led = 16'b0100;
        DIS: state_led = 16'b1000;
    endcase
end

always @(*) begin
    case (col)
        3'd1: col_led = 5'b00001;
        3'd2: col_led = 5'b00010;
        3'd3: col_led = 5'b00100;
        3'd4: col_led = 5'b01000;
        3'd5: col_led = 5'b10000;
        default: col_led = 5'b00000;
    endcase
end

always @(*) begin
    case (row)
        3'd1: row_led = 5'b00001;
        3'd2: row_led = 5'b00010;
        3'd3: row_led = 5'b00100;
        3'd4: row_led = 5'b01000;
        3'd5: row_led = 5'b10000;
        default: row_led = 5'b00000;
    endcase
end

endmodule
