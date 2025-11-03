`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08.04.2025 21:51:01
// Design Name: 
// Module Name: ps2_keyboard_fsm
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

//THIS IS NOT THE ORIGINAL ONE FROM LEVEL 1 there were changes made so the output doesnt stay until the next keystroke, but resets to zero

module ps2_keyboard_fsm(
    input wire clk, reset, ps2_edge, data,
    output reg [4:0] symbol,
    
    output wire [7:0] led
    );
    
// states
parameter START=4'b0000, DATA0=4'b0001, DATA1=4'b0011, DATA2=4'b0010, DATA3=4'b0110, DATA4=4'b0111, DATA5=4'b0101;
parameter DATA6=4'b0100, DATA7=4'b1100, PARITY=4'b1101, STOP=4'b1111;

// letters
parameter EMPTY = 5'd0, A = 5'd1, B = 5'd2, C = 5'd3, D = 5'd4, E = 5'd5, F = 5'd6, G = 5'd7, H = 5'd8, I = 5'd9;
parameter L = 5'd10, N = 5'd11, O = 5'd12, P = 5'd13, R = 5'd14, S = 5'd15, T = 5'd16, U = 5'd17;
parameter LEFT = 5'd18, RIGHT = 5'd19;


reg [3:0] state, nextstate;
reg [10:0] input_letter;
reg [7:0] input_standard_order;
reg enable; // used to enable reseting clock when in START

/////////////////////////////////////////////////////////////////////////
// DEBUGGING
//
//reg [7:0] edge_counter;
//
// LEDs for checking the output
//*always @(LEFT) begin
//    if (symbol == LEFT) begin
//        led[0] = 1'b1;
//    end else begin
//        led[0] = 1'b0;
//    end
//end*/
//

//assign led = 8'b11111111;
//assign led[0] = input_letter[2];
//assign led[1] = input_letter[3];
//assign led[2] = input_letter[4];
//assign led[3] = input_letter[5];
//assign led[4] = input_letter[6];
//assign led[5] = input_letter[7];
//assign led[6] = input_letter[8];
//assign led[7] = input_letter[9];
//
//assign led = input_standard_order;
//assign led = symbol[4:0];
//
///*always @(*) begin
//    case(state)
//        START: begin
//            led[0] = 1'b1;
//        end
//        DATA0: begin
//            led[1] = 1'b1;
//        end
//        STOP: begin
//            led[2] = 1'b1;
//        end
//        STOP: begin
//            led[3] = 1'b1;
//        end
//        default: led = 11'd0;
//    endcase
//end*/
//
///*
//always @(*) begin
//    if (state == START) led[0] = 1'b1;
//    else led = 11'd0;
//end*/
//
///*always @(posedge clk) begin
//    if (reset) begin
//        edge_counter = 8'd0;
//    end else if (ps2_edge) begin
//        edge_counter = edge_counter +1;
//    end
//end
//
//always @(*) begin
//    led = edge_counter;
//end*/
//    
/////////////////////////////////////////////////////////////////////////




// NEXT STATE LOGIC - combinational
always @(*) begin
    case(state)
        START: begin
            if(ps2_edge && !data) nextstate = DATA0;
            else nextstate = START;
        end
        DATA0: begin
            if(ps2_edge) nextstate = DATA1;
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
            if(ps2_edge) nextstate = DATA5;
            else nextstate = DATA4;
        end
        DATA5: begin
            if(ps2_edge) nextstate = DATA6;
            else nextstate = DATA5;
        end
        DATA6: begin
            if(ps2_edge) nextstate = DATA7;
            else nextstate = DATA6;
        end
        DATA7: begin
            if(ps2_edge) nextstate = PARITY;
            else nextstate = DATA7;
        end
        PARITY: begin
            if(ps2_edge) nextstate = STOP;
            else nextstate = PARITY;
        end
        STOP: begin
            if(ps2_edge && data) nextstate = START;
            else nextstate = STOP;
        end
    endcase
end

// STATE MEMORY - sequential
always @(posedge clk) begin
    if(reset) begin
        state <= START;
    end else state <= nextstate;
end


// ADDITION Level 2&3: used for resetting the input_letter after a certain amount of time, !!!! this is also the time how much time is needed between presses before it is registered again!!!! Dont set too low, as input needs to stabilize first
clockDividerHB #(.THRESHOLD(15_000_000)) clockDiv (.clk(clk),.reset(reset),.enable(enable),.dividedClk(),.beat(beat));
// needed cause after saving the data to input_letter, there needs to be some way to reset it after a certain time, so it doesnt stay forever
always @(posedge clk) begin
    if (beat) begin
        enable <= 1'b0;
    end else
    if (state == STOP) begin
        enable <= 1'b1;
    end
end

// sequential logic for value saving
always @(posedge clk) begin
    if (reset || beat) begin
        input_letter <= 11'd0;
    end else if(ps2_edge) begin // in theory, if would slide update switch while not in START state, we d have issues with the input letter in the future, but this is unlikely to occur, and there is still a reset switch too
        input_letter <= {input_letter[9:0], data};
    end
end

// turning around the data inputs here, for use in the output
// ADDED only in START mode,this way theres not double inputs
always @(*) begin
    if (state == START) begin
        input_standard_order[0] = input_letter[9];
        input_standard_order[1] = input_letter[8];
        input_standard_order[2] = input_letter[7];
        input_standard_order[3] = input_letter[6];
        input_standard_order[4] = input_letter[5];
        input_standard_order[5] = input_letter[4];
        input_standard_order[6] = input_letter[3];
        input_standard_order[7] = input_letter[2];
    end else begin
        input_standard_order = 8'd0;
    end
end

// OUTPUT LOGIC - combinational
// assigns symbol only for a clock cycle
always @(*) begin
    if(reset) symbol <= 5'd0;
    
    if (beat) begin
        case(input_standard_order)
            8'h1C: symbol = A;  // A 
            8'h32: symbol = B;  // B
            8'h21: symbol = C;  // C
            8'h23: symbol = D;  // D
            8'h24: symbol = E;  // E
            8'h2B: symbol = F;  // F
            8'h34: symbol = G;  // G
            8'h33: symbol = H;  // H
            8'h43: symbol = I;  // I
            8'h4B: symbol = L;  // L
            8'h31: symbol = N;  // N
            8'h44: symbol = O;  // O
            8'h4D: symbol = P;  // P
            8'h2D: symbol = R;  // R
            8'h1B: symbol = S;  // S
            8'h2C: symbol = T;  // T
            8'h3C: symbol = U;  // U
            8'h6B: symbol = LEFT;  // LEFT
            8'h74: symbol = RIGHT;  // RIGHT
            default: symbol = 5'd0;
        endcase 
    end else symbol = 5'd0;
end

endmodule