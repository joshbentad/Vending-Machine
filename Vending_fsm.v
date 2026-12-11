`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/05/2026 04:19:36 PM
// Design Name: 
// Module Name: Vending_fsm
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


module vending_fsm(
input  clk,
input  reset_n,
input  c5,
input  c10,
input  c25,
input item_taken,
output reg dispense,
output reg r5,
output reg r10,
output reg r20,
output reg [7:0] credit_val,
output reg [7:0] change_val
    );

//state encoding for amounts up to 45 cents
parameter [3:0]
s0 = 4'd0,
s5 = 4'd1,
s10 = 4'd2,
s15 = 4'd3,
s20 = 4'd4, 
s25 = 4'd5, 
s30 = 4'd6, 
s35 = 4'd7, 
s40 = 4'd8,
s45 = 4'd9;

reg [3:0] state, next_state;

always @(posedge clk or negedge reset_n) begin
    if(!reset_n)
        state <= s0;
     else 
        state <= next_state;
end

// next state logic
always @(*) begin
    next_state = state;
    case (state)
    s0: begin
        if (c5) next_state = s5;
        else if (c10) next_state = s10;
        else if (c25) next_state = s25;
    end
    s5: begin
        if(c5) next_state = s10;
        else if (c10) next_state = s15;
        else if (c25) next_state = s30;
    end
    s10: begin 
        if (c5) next_state = s15;
        else if (c10) next_state = s20;
        else if (c25) next_state = s35;
    end
    s15: begin
        if (c5) next_state = s20;
        else if(c10) next_state = s25;
        else if(c25) next_state = s40;
    end
    s20: begin
        if(c5) next_state = s25;
        else if (c10) next_state = s30;
        else if (c25) next_state = s45;
    end
    // once dispencing, wait for item_taken signal to reset
    s25, s30, s35, s40, s45: begin
        if(item_taken)
            next_state = s0;
     end
     default: next_state = s0;
  endcase
end

//output logic
always @(*) begin
dispense = 1'b0;
r5 = 1'b0;
r10 = 1'b0;
r20 = 1'b0;
credit_val = 8'd0;
change_val = 8'd0;

case(state)
    s0:  begin credit_val = 8'd0;  change_val = 8'd0; end
    s5:  begin credit_val = 8'd5;  change_val = 8'd0; end
    s10: begin credit_val = 8'd10; change_val = 8'd0; end
    s15: begin credit_val = 8'd15; change_val = 8'd0; end
    s20: begin credit_val = 8'd20; change_val = 8'd0; end
       
    s25: begin
        dispense = 1'b1;
        credit_val = 8'd25;
        change_val = 8'd0;
    end
    s30: begin
        dispense = 1'b1;
        r5 = 1'b1;
        credit_val = 8'd30;
        change_val = 8'd5;
    end
    s35: begin
        dispense = 1'b1;
        r10 = 1'b1;
        credit_val = 8'd35;
        change_val = 8'd10;
    end
    s40: begin
        dispense = 1'b1;
        r5 = 1'b1;
        r10 = 1'b1;
        credit_val = 8'd40;
        change_val = 8'd15;
    end
    s45: begin
        dispense = 1'b1;
        r20 = 1'b1;
        credit_val = 8'd45;
        change_val = 8'd20;
    end
   endcase
 end
    
endmodule
