`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 29.04.2025 13:32:22
// Design Name: 
// Module Name: sender_fsm_board_communication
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


module sender_fsm_board_communication(
    input wire clk,          // System clock
    input wire reset,        // Asynchronous reset
    input wire [19:0] word,  // 20-bit data word to send
    output wire pmod_data,   // Serial data output pin
    output wire pmod_clk,     // Serial clock output pin
    output wire start_pin,
    output wire [13:0] leds
    );

parameter IDLE       = 1'd0;
parameter SEND_DATA  = 1'd1;

reg [1:0] current_state, next_state;

reg start_pin_reg;

assign start_pin = start_pin_reg;

reg [19:0] buffer;
reg [4:0] bit_count; 
reg pmod_data_out;

reg dividedClk_reg;

wire dividedClk;
assign dividedClk = dividedClk_reg;

reg [63:0] cntr;

parameter THRESHOLD = 1_000;

always @(posedge clk or posedge reset) begin
    if (reset || cntr >= THRESHOLD - 1) begin
        cntr <= 0;
    end else begin
        cntr <= cntr + 1;
    end
end

always @(posedge clk or posedge reset) begin
    if (reset) begin
        dividedClk_reg <= 0;
    end else if (cntr >= THRESHOLD - 1) begin
        dividedClk_reg <= ~dividedClk_reg;
    end
end


assign pmod_clk = dividedClk; // Clock is active only during SEND_DATA state
assign pmod_data = pmod_data_out; 

always @(posedge dividedClk or posedge reset) begin
    if (reset) begin
        current_state <= IDLE;
        buffer <= 20'b0;
        bit_count <= 5'd0;
    end else begin
        current_state <= next_state;
        if (current_state == IDLE && next_state == SEND_DATA) begin
            buffer <= word;
        end
        if (current_state == SEND_DATA) begin
             if (bit_count == 5'd19) begin 
                 bit_count <= 5'd0;
             end else begin
              bit_count <= bit_count + 1;
             end
        end else begin
             bit_count <= 5'd0; 
        end
    end
end

always @(*) begin
    case (current_state)
        IDLE: begin
            pmod_data_out = 1'b0; 
            if (word != buffer) begin
                next_state = SEND_DATA; 
            end else begin
                next_state = IDLE;
            end
        end
        SEND_DATA: begin
            if(bit_count == 0) start_pin_reg = 1;
            else start_pin_reg = 0;
            pmod_data_out = buffer[bit_count]; 
            if (bit_count == 5'd19) begin
                next_state = IDLE;
            end else begin
                next_state = SEND_DATA; 
            end
        end
        default: begin 
            next_state = IDLE;
            pmod_data_out = 1'b0;
        end
    endcase
end
reg [1:0] state_led;
assign leds = {9'd0, state_led, start_pin_reg, pmod_data, dividedClk};


always @(*) begin
    case (current_state)
        IDLE: state_led = 2'b01;
        SEND_DATA: state_led = 2'b10;
        default: state_led = 2'd0;
    endcase
end

endmodule
