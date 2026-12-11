
`timescale 1ns / 1ps

module seg7_control (
    input clk,
    input reset_n,

    input [3:0] digit7, // Leftmost digit
    input [3:0] digit6, // Change Hundreds
    input [3:0] digit5, // Change Tens
    input [3:0] digit4, // Change Ones
    input [3:0] digit3, // Blank separator
    input [3:0] digit2, // Credit Hundreds
    input [3:0] digit1, // Credit Tens
    input [3:0] digit0, // Credit Ones

    output reg [7:0] anode,
    output reg [7:0] cathode
);

    // 100 MHz clock refresh counter
    reg [15:0] ref_counter;
    reg [2:0] current_digit;

    always @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            ref_counter <= 16'd0;
            current_digit <= 3'd0;
        end
        else begin
            if (ref_counter >= 16'd12499) begin
                ref_counter <= 16'd0;
                current_digit <= current_digit + 3'd1;
            end
            else begin
                ref_counter <= ref_counter + 16'd1;
            end
        end
    end

    reg [3:0] active_val;

    // Active-low anode selection
    always @(*) begin
        case (current_digit)

            3'd0: begin
                anode = 8'b11111110;
                active_val = digit0;
            end

            3'd1: begin
                anode = 8'b11111101;
                active_val = digit1;
            end

            3'd2: begin
                anode = 8'b11111011;
                active_val = digit2;
            end

            3'd3: begin
                anode = 8'b11110111;
                active_val = digit3;
            end

            3'd4: begin
                anode = 8'b11101111;
                active_val = digit4;
            end

            3'd5: begin
                anode = 8'b11011111;
                active_val = digit5;
            end

            3'd6: begin
                anode = 8'b10111111;
                active_val = digit6;
            end

            3'd7: begin
                anode = 8'b01111111;
                active_val = digit7;
            end

            default: begin
                anode = 8'b11111111;
                active_val = 4'hF;
            end

        endcase
    end

    // Active-low seven-segment decoder
    // cathode[7:0] = {DP, CA, CB, CC, CD, CE, CF, CG}

    always @(*) begin

        cathode[7] = 1'b1; // Decimal point OFF

        case (active_val)

            4'h0: cathode[6:0] = 7'b0000001;
            4'h1: cathode[6:0] = 7'b1001111;
            4'h2: cathode[6:0] = 7'b0010010;
            4'h3: cathode[6:0] = 7'b0000110;
            4'h4: cathode[6:0] = 7'b1001100;
            4'h5: cathode[6:0] = 7'b0100100;
            4'h6: cathode[6:0] = 7'b0100000;
            4'h7: cathode[6:0] = 7'b0001111;
            4'h8: cathode[6:0] = 7'b0000000;
            4'h9: cathode[6:0] = 7'b0000100;

            default: cathode[6:0] = 7'b1111111;

        endcase
    end

endmodule

