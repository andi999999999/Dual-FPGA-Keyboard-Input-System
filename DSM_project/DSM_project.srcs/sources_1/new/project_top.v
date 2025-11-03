`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 16.04.2025 14:18:36
// Design Name: 
// Module Name: project_top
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


module project_top(
    input wire clk, reset, 
    //buttons
    input wire button_forward, button_back, button_save, button_edit,
    //switches
    input wire display_switch, auto_update_switch, level_3_switch, level_2_switch, level_1_switch, encryption_switch,
    //keyboard
    input wire PS2Clk, PS2Data,
    
    //board communication
    input wire in_pmod_ps2_clk, in_pmod_ps2_data, in_pmod_start_pin, 
    output wire out_pmod_ps2_clk, out_pmod_ps2_data, out_pmod_start_pin,
    
    output wire [6:0] seg, // drives the single ssd
    output wire [3:0] an, // for circling through the active display
    
    output reg [15:0] led
    
    //input wire [4:0] test_pins,
    );

reg [19:0] word;

// Keyboard 
wire ps2_falling_edge;
wire [4:0] symbol;
wire ps2_data_sync, ps2_clk_sync;
reg [19:0] displayed_word;
wire [7:0] keyboard_led;

// Buttons debouncing
wire deb_out_button_back, spot_out_button_back, deb_out_button_forward, spot_out_button_forward;

// Level 1
wire [4:0] level_1_symbol_out;
reg [4:0] level_1_symbol_in;

// Level 2
reg [4:0] level_2_symbol_in;
wire [7:0] level_2_counter_led;
wire [19:0] level_2_selected_word;

// Level 3
reg [4:0] level_3_symbol_in;
wire [7:0] level_3_counter_led;
wire [19:0] level_3_selected_word;
wire save_mode;
// board syncing and edge
wire in_pmod_ps2_clk_sync, in_pmod_ps2_falling_edge;

// level 1 manager
level_1 level_1 (.clk(clk), .reset(reset), .update_switch(auto_update_switch), .symbol_in(level_1_symbol_in), .symbol_out(level_1_symbol_out));
// level 2 manager (FSM and additionals)
level_2_top level_2 (.clk(clk), .reset(reset), .auto_switch(auto_update_switch), .button_forward(spot_out_button_forward), .button_back(spot_out_button_back), 
        .symbol(level_2_symbol_in), .counter_led(level_2_counter_led), .selected_word(level_2_selected_word));
// level 3 manager
level_3_top level_3 (.clk(clk), .reset(reset), .auto_switch(auto_update_switch), .button_forward(spot_out_button_forward), .button_back(spot_out_button_back), 
        .symbol(level_3_symbol_in), .counter_led(level_3_counter_led), .selected_word(level_3_selected_word), .button_save(button_save), .button_edit(button_edit), 
        .save_mode(save_mode), .in_pmod_ps2_edge(in_pmod_ps2_falling_edge), .in_pmod_ps2_data(in_pmod_ps2_data), .in_pmod_start_pin(in_pmod_start_pin), 
        .encryption_switch(encryption_switch), .out_pmod_start_pin(out_pmod_start_pin), .out_pmod_ps2_clk(out_pmod_ps2_clk), .out_pmod_ps2_data(out_pmod_ps2_data));



// Driver for 7-Segment Display
led_driver driver (.clk(clk), .reset(reset), .symbols(displayed_word), .seg(seg), .an(an));

//Logic for Keyboard
//synchronizer data_synchronizer (.clk(clk), .reset(reset), .async_in(PS2Data), .sync_out(ps2_data_sync));
synchronizer clk_synchronizer (.clk(clk), .reset(reset), .async_in(PS2Clk), .sync_out(ps2_clk_sync));
ps2_edge_detector det (.ps2_clk(ps2_clk_sync), .fpga_clk(clk), .falling_edge(ps2_falling_edge));
ps2_keyboard_fsm fsm (.led(keyboard_led), .clk(clk), .reset(reset), .ps2_edge(ps2_falling_edge), .data(PS2Data), .symbol(symbol));

//Logic for Board syncing and edge detecting
synchronizer board_clk_synchronizer (.clk(clk), .reset(reset), .async_in(in_pmod_ps2_clk), .sync_out(in_pmod_ps2_clk_sync));
ps2_edge_detector board_det (.ps2_clk(in_pmod_ps2_clk_sync), .fpga_clk(clk), .falling_edge(in_pmod_ps2_falling_edge));

// Debouncing and Spotting of buttons
debouncer button_forward_deb (.switchIn(button_forward), .clk(clk), .debounceout(deb_out_button_forward), .reset(reset));
spot button_forward_spot (.spot_in(deb_out_button_forward), .spot_out(spot_out_button_forward), .clk(clk));
debouncer button_back_deb (.switchIn(button_back), .clk(clk), .debounceout(deb_out_button_back), .reset(reset));
spot button_back_spot (.spot_in(deb_out_button_back), .spot_out(spot_out_button_back), .clk(clk));
//debouncer button_save_deb (.switchIn(button_save), .clk(clk), .debounceout(deb_out_button_save), .reset(reset));
//spot button_save_spot (.spot_in(deb_out_button_save), .spot_out(spot_out_button_save), .clk(clk));

// Dont show sth if display_switch is off
always @(*) begin
    if (!display_switch) begin
        displayed_word = 20'd0;
    end else begin
        displayed_word = word;
    end
end

// Logic for Level switching
always @(*) begin
    word = level_2_selected_word;
    if (level_2_switch && !level_1_switch && !level_3_switch) begin
        level_2_symbol_in = symbol;
        led[7:0] = level_2_counter_led;
        //led[15:8] = keyboard_led;
        word = level_2_selected_word;
        
        level_1_symbol_in = 5'd0;
        level_3_symbol_in = 5'd0;
    end else if (level_1_switch && !level_2_switch && !level_3_switch) begin
        level_1_symbol_in = symbol;
        word = level_1_symbol_out;
        //led[10:0] = keyboard_led;
        
        level_2_symbol_in = 5'd0;
        level_3_symbol_in = 5'd0;
    end else if (level_3_switch && !level_1_switch && !level_2_switch) begin
        level_3_symbol_in = symbol;
        led[7:0] = level_3_counter_led;
        led[15] = save_mode;
        word = level_3_selected_word;
        //led[12:8] = test_pins;
        //led[13] = in_pmod_start_pin;
        //led[14] = in_pmod_ps2_data;
        //led[15] = in_pmod_ps2_clk;
        
        //led = level_3_selected_word[15:0];
        
        //led[13] = out_pmod_start_pin;
        //led[14] = out_pmod_ps2_data;
        //led[15] = out_pmod_ps2_clk;
        
        level_2_symbol_in = 5'd0;
        level_1_symbol_in = 5'd0;
    end else begin
        led[15:0] = 16'd0;
        word[19:0] = 20'd0;
        
        level_1_symbol_in = 5'd0;
        level_2_symbol_in = 5'd0;
        level_3_symbol_in = 5'd0;
    end
end

endmodule
