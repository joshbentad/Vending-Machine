`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 04:52:44 PM
// Design Name: 
// Module Name: rgb_control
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


module rgb_control (
    input dispense,
    output reg [8:0] red_duty,
    output reg [8:0] green_duty,
    output reg [8:0] blue_duty
);
    always @(*) begin
    blue_duty = 9'd0;
    if(dispense) begin
        red_duty = 9'd0;
        green_duty = 9'd255;
     end else begin
        red_duty = 9'd255;
        green_duty = 9'd0;
     end
  end
endmodule
  
