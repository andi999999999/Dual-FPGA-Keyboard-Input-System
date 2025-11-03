`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 17:56:03
// Design Name: 
// Module Name: polybus_input_top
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


module polybus_input_top(
    input CLK100MHZ,
    input wire btnC, btnL, btnR, btnU,
    input wire [15:0] sw,
    input wire [3:0] JC_I,
    output wire [3:0] JC,
    output wire [15:0] LED,
    output wire [6:0] seg,
    output wire [3:0] an
    );

// Registers
reg [15:0] sw_buf, sw_sync;
reg btnL_buf, btnL_sync;
reg btnR_buf, btnR_sync;
reg btnC_buf, btnC_sync;
reg btnU_buf, btnU_sync;
reg [19:0] symbols_reg;
reg [13:0] led_reg;

// Wires
wire btnC_deb, btnC_spot;
wire btnR_deb, btnR_spot;
wire btnL_deb, btnL_spot;
wire btnU_deb, btnU_spot;
wire [19:0] symbols_out_input, symbols_out_enc, receiver_out;
wire [13:0] led_out_input, led_out_enc, led_out_sender;
wire [19:0] received_word;
wire [19:0] symbols;
wire [19:0] symbols_joint;
wire [4:0] code;
wire [4:0] in_pmod_symbol;
wire in_pmod_ps2_falling_edge, in_pmod_ps2_clock_sync;
wire data_sync;

// Assignments
assign symbols = symbols_reg;
assign LED = {sw_sync[15], sw_sync[14], led_reg};

// Sync Inputs
always @(posedge CLK100MHZ) begin
    btnC_buf <= btnC;
    btnC_sync <= btnC_buf;
end
always @(posedge CLK100MHZ) begin
    btnR_buf <= btnR;
    btnR_sync <= btnR_buf;
end
always @(posedge CLK100MHZ) begin
    btnL_buf <= btnL;
    btnL_sync <= btnL_buf;
end
always @(posedge CLK100MHZ) begin
    sw_buf <= sw;
    sw_sync <= sw_buf;
end
always @(posedge CLK100MHZ) begin
    btnU_buf <= btnU;
    btnU_sync <=btnU_buf;
end


// Debounce and Spot
debouncer btnC_debouncer (.switchIn(btnC_sync),.clk(CLK100MHZ),.reset(btnU_sync),.debounceout(btnC_deb));
spot btnC_spotter (.clk(CLK100MHZ), .spot_in(btnC_deb), .spot_out(btnC_spot));

debouncer btnR_debouncer (.switchIn(btnR_sync),.clk(CLK100MHZ),.reset(btnU_sync),.debounceout(btnR_deb));
spot btnR_spotter (.clk(CLK100MHZ), .spot_in(btnR_deb), .spot_out(btnR_spot));

debouncer btnL_debouncer (.switchIn(btnL_sync),.clk(CLK100MHZ),.reset(btnU_sync),.debounceout(btnL_deb));
spot btnL_spotter (.clk(CLK100MHZ), .spot_in(btnL_deb), .spot_out(btnL_spot));

// More Complex Synchronisation for inputs from the PMOD
synchronizer board_clk_synchronizer (.clk(CLK100MHZ), .reset(btnU_sync), .async_in(JC_I[0]), .sync_out(in_pmod_ps2_clock_sync));
synchronizer board_data_synchronizer (.clk(CLK100MHZ), .reset(btnU_sync), .async_in(JC_I[1]), .sync_out(data_sync));

// LED and Segment Display
always @(*) begin
    case (sw_sync[15:14])
        0: begin
            symbols_reg = symbols_out_input;
            led_reg = led_out_input;
        end
        1: begin
            symbols_reg = symbols_out_enc;
            led_reg = 15'd0;
        end
        2: begin
            symbols_reg = symbols_joint;
            led_reg = led_out_input;
        end
        3: begin
            symbols_reg = received_word;
            led_reg = led_out_input;
        end
    endcase
end


// Instantiate modules
polybus_input_FSM input_FSM (.clk(CLK100MHZ), .reset(btnU_sync), .button(btnC_spot), .mode(sw_sync[0]), .symbols(symbols_out_input), .leds(led_out_input), .letter_symbol_out(code));
polybus_encryption_fsm enc_FSM(.clk(CLK100MHZ), .reset(btnU_sync), .button_left(btnL_spot), .button_right(btnR_spot), .mode(sw_sync[0]), .encryption(sw_sync[1]), .enc_type(sw_sync[2]), .symbols(symbols_out_enc));

ps2_edge_detector board_det (.ps2_clk(in_pmod_ps2_clock_sync), .fpga_clk(CLK100MHZ), .falling_edge(in_pmod_ps2_falling_edge));

receiver_fsm_board_communication encrypted_word_receiver (.clk(CLK100MHZ), .reset(btnU_sync), .ps2_edge(in_pmod_ps2_falling_edge), .data(data_sync), .start_pin(JC_I[2]), .symbol(in_pmod_symbol), .led());
word_input_fsm encrypted_word_input_fsm (.clk(CLK100MHZ), .reset(btnU_sync), .next_word(JC_I[2]), .symbol(in_pmod_symbol), .output_word(received_word), .button_edit(1'b0));

joint_word_encoder enc (.code(code), .symbols_in(received_word), .symbols_out(symbols_joint), .mode(sw_sync[13]));

sender_fsm_board_communication sender (.clk(CLK100MHZ), .reset(btnU_sync), .word(symbols_joint), .pmod_clk(JC[0]), .pmod_data(JC[1]), .start_pin(JC[2]), .leds(led_out_sender));

led_driver driver (.clk(CLK100MHZ), .seg(seg), .an(an), .symbols(symbols), .reset(btnU_sync));

endmodule
