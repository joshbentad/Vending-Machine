`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 04:58:30 PM
// Design Name: 
// Module Name: top_vending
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


module top_vending(
input clk,
input reset_n,

input btnL,
input btnC,
input btnR,
input btnD,

output [3:0] sw_leds,

output red_LED,
output green_LED,
output blue_LED,

output [7:0] anode,
output [7:0] cathode
    );
    
 wire c25_pulse, c10_pulse, c5_pulse, item_taken_pulse;
 
button btn_25_inst (
        .clk(clk), 
        .reset_n(reset_n), 
        .noisy(btnL),          
        .p_edge(c25_pulse)
    );

button btn_10_inst (
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnC),
        .p_edge(c10_pulse)
    );
    
 button btn_5_inst(
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnR),
        .p_edge(c5_pulse)
    );
    
 button btn_taken_inst(
        .clk(clk),
        .reset_n(reset_n),
        .noisy(btnD),
        .p_edge(item_taken_pulse)
    );
    
    
    //Vending FSM core Instance
wire dispense;
wire r5, r10, r20;
wire [7:0] credit_val;
wire [7:0] change_val;

vending_fsm fsm_inst(
.clk(clk),
.reset_n(reset_n),
.c5(c5_pulse),
.c10(c10_pulse),
.c25(c25_pulse),
.item_taken(item_taken_pulse),
.dispense(dispense),
.r5(r5),
.r10(r10),
.r20(r20),
.credit_val(credit_val),
.change_val(change_val)
);

//map change flags and sipsens status
assign sw_leds[0] = r5;
assign sw_leds[1] = r10;
assign sw_leds[2] = r20;
assign sw_leds[3] = dispense;

//RGB LED Driver Instance
wire [8:0] red_duty, green_duty, blue_duty;

rgb_control rgb_ctrl_map(
    .dispense(dispense),
    .red_duty(red_duty),
    .green_duty(green_duty),
    .blue_duty(blue_duty)
    );
    
 rgb_driver #(.R(8)) ld16_driver_inst(
    .clk(clk),
    .reset_n(reset_n),
    .red_duty(red_duty),
    .green_duty(green_duty),
    .blue_duty(blue_duty),
    .red_LED(red_LED),
    .green_LED(green_LED),
    .blue_LED(blue_LED)
    );
    
// -------------------------------------------------------------
    // 4. Binary to BCD Conversion & Display Setup
    // -------------------------------------------------------------
wire [3:0] credit_hundreds;
wire [3:0] credit_tens;
wire [3:0] credit_ones;

wire [3:0] change_hundreds;
wire [3:0] change_tens;
wire [3:0] change_ones;

    
bin2bcd credit_converter (
    .binary(credit_val),
    .hundreds(credit_hundreds),
    .tens(credit_tens),
    .ones(credit_ones)
);

bin2bcd change_converter (
    .binary(change_val),
    .hundreds(change_hundreds),
    .tens(change_tens),
    .ones(change_ones)
);

seg7_control display_driver (
    .clk(clk),
    .reset_n(reset_n),

    // Change display (left side)
    .digit7(4'hF),
    .digit6(change_val >= 100 ? change_hundreds : 4'hF),
    .digit5(change_val >= 10 ? change_tens : 4'hF),
    .digit4(change_ones),

    // Blank separator
    .digit3(4'hF),

    // Credit display (right side)
    .digit2(credit_val >= 100 ? credit_hundreds : 4'hF),
    .digit1(credit_val >= 10 ? credit_tens : 4'hF),
    .digit0(credit_ones),

    .anode(anode),
    .cathode(cathode)
);


endmodule
