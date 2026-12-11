`timescale 1ns / 1ps

module top_vending_tb;

    reg clk;
    reg reset_n;

    reg btnL;
    reg btnC;
    reg btnR;
    reg btnD;

    wire [3:0] sw_leds;

    wire red_LED;
    wire green_LED;
    wire blue_LED;

    wire [7:0] anode;
    wire [7:0] cathode;

    // Instantiate vending machine
    top_vending uut (
        .clk(clk),
        .reset_n(reset_n),
        .btnL(btnL),
        .btnC(btnC),
        .btnR(btnR),
        .btnD(btnD),
        .sw_leds(sw_leds),
        .red_LED(red_LED),
        .green_LED(green_LED),
        .blue_LED(blue_LED),
        .anode(anode),
        .cathode(cathode)
    );

    // Generate 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Button debounce delay (20 ms)
    parameter DELAY = 20_000_000;

    // Insert 25 cents
    task insert_25;
        begin
            btnL = 1;
            #(DELAY);
            btnL = 0;
            #(DELAY);
        end
    endtask

    // Insert 10 cents
    task insert_10;
        begin
            btnC = 1;
            #(DELAY);
            btnC = 0;
            #(DELAY);
        end
    endtask

    // Insert 5 cents
    task insert_5;
        begin
            btnR = 1;
            #(DELAY);
            btnR = 0;
            #(DELAY);
        end
    endtask

    // Collect dispensed item
    task take_item;
        begin
            btnD = 1;
            #(DELAY);
            btnD = 0;
            #(DELAY);
        end
    endtask

    initial begin

        // Initialize inputs
        reset_n = 0;
        btnL = 0;
        btnC = 0;
        btnR = 0;
        btnD = 0;

        #100;
        reset_n = 1;
        #(DELAY);

        // Test 1: Insert different coins
        insert_5;
        insert_10;
        insert_25;

        #(DELAY);

        // Test 2: Insert additional credit
        insert_25;
        insert_25;

        #(DELAY);

        // Test 3: Collect item
        take_item;

        #(DELAY);

        // Reset vending machine
        reset_n = 0;
        #100;
        reset_n = 1;
        #(DELAY);

        // Test 4: Insert quarters
        insert_25;
        insert_25;
        insert_25;
        insert_25;

        #(DELAY);

        // Test 5: Collect item
        take_item;

        #(DELAY);

        // Test 6: Reset vending machine
        reset_n = 0;
        #100;
        reset_n = 1;

        #(DELAY);

        $finish;

    end

    // Monitor internal vending machine signals
    initial begin
        $monitor("Time=%t | Credit=%d | Change=%d | Dispense=%b | R5=%b | R10=%b | R20=%b",
                 $time,
                 uut.credit_val,
                 uut.change_val,
                 uut.dispense,
                 uut.r5,
                 uut.r10,
                 uut.r20);
    end

endmodule
