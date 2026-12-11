# Lab 9 – Vending Machine

## Introduction

The purpose of this lab is to design and implement a vending machine controller using Verilog and an FPGA board. The vending machine utilizes a finite state machine (FSM) to keep track of the amount of money inserted, dispense an item, and return the appropriate amount of change.

The vending machine dispenses a single item that costs 25 cents and accepts nickels, dimes, and quarters. Once sufficient money has been inserted, the machine dispenses the item and returns any necessary change. After the item has been taken, the machine returns to its initial state and begins accepting coins for another purchase.

## Objectives

- Design and implement a vending machine using a finite state machine.
- Keep track of the total amount of money inserted.
- Determine when enough money has been inserted to dispense an item.
- Calculate and return the appropriate amount of change.
- Utilize pushbuttons to simulate coin insertion.
- Display the total amount inserted and change due using the seven-segment display.
- Verify the functionality of the system through simulation and FPGA implementation.

---

## Vending Machine Design

### Design Specifications

The vending machine accepts three different types of coins:

| Coin | Value |
|---|---:|
| Nickel | 5 cents |
| Dime | 10 cents |
| Quarter | 25 cents |

The price of each item is 25 cents. The vending machine continues accepting coins until the total amount inserted is equal to or greater than the item price.

If the total amount exceeds 25 cents, the vending machine determines the amount of change that must be returned.

### Input Signals

| Signal | Description |
|---|---|
| `clk` | System clock |
| `reset_n` | Active-low reset |
| `c5` | Nickel inserted |
| `c10` | Dime inserted |
| `c25` | Quarter inserted |
| `item_taken` | Indicates that the dispensed item has been taken |

### Output Signals

| Signal | Description |
|---|---|
| `dispense` | Indicates that an item should be dispensed or has been dispensed |
| `r5` | Return one nickel |
| `r10` | Return one dime |
| `r20` | Return two dimes |

---

## Finite State Machine Implementation

The vending machine controller uses a finite state machine to monitor coin insertion and determine the appropriate operation based on the total amount inserted.

Initially, the vending machine begins with a balance of zero cents. Whenever a coin is inserted, the FSM updates the current balance according to the value of the coin.

When the balance reaches or exceeds 25 cents, the FSM asserts the `dispense` signal and determines whether change must be returned.

The machine waits for the `item_taken` signal before returning to its initial state and accepting coins for another purchase.


<img width="1430" height="1134" alt="image" src="https://github.com/user-attachments/assets/3d1b4edd-2ea5-44b5-a82c-2088308edc89" />


### Possible Balance States

| State | Amount Inserted |
|---|---:|
| S0 | 0 cents |
| S5 | 5 cents |
| S10 | 10 cents |
| S15 | 15 cents |
| S20 | 20 cents |
| S25 | 25 cents |
| S30 | 30 cents |
| S35 | 35 cents |
| S40 | 40 cents |
| S45 | 45 cents |

These states represent one possible implementation of the vending machine FSM. Each state represents the total amount of money inserted into the machine.

The state transitions depend on the current balance and the value of the coin inserted.

### Change Calculation

The amount of change returned is determined by subtracting the item price from the total amount inserted.

Change = Total Amount Inserted − 25 cents

The vending machine uses the `r5`, `r10`, and `r20` output signals to indicate the coins that must be returned.

| Total Inserted | Change Due | r5 | r10 | r20 |
|---|---:|---:|---:|---:|
| 25 cents | 0 cents | 0 | 0 | 0 |
| 30 cents | 5 cents | 1 | 0 | 0 |
| 35 cents | 10 cents | 0 | 1 | 0 |
| 40 cents | 15 cents | 1 | 1 | 0 |
| 45 cents | 20 cents | 0 | 0 | 1 |

When exactly 25 cents is inserted, the item is dispensed without returning any change.

When more than 25 cents is inserted, the appropriate combination of change output signals is asserted.

---

## FPGA Implementation

### Pushbutton Controls

The pushbuttons available on the FPGA board are used to simulate the insertion of coins and indicate when an item has been taken.

The `button.v` module can be used to synchronize and debounce the pushbutton inputs. This ensures that a single button press represents a single coin insertion and prevents multiple coins from being registered unintentionally.

### FPGA Connections

| FPGA Component | Function |
|---|---|
| Pushbutton 1 | Insert nickel (`c5`) |
| Pushbutton 2 | Insert dime (`c10`) |
| Pushbutton 3 | Insert quarter (`c25`) |
| Pushbutton 4 | Item taken (`item_taken`) |
| CPU reset pushbutton | Reset vending machine |
| LED 1 | Return nickel (`r5`) |
| LED 2 | Return dime (`r10`) |
| LED 3 | Return two dimes (`r20`) |
| Seven-segment display | Total amount inserted and change due |
| 100 MHz clock | System clock |

### Seven-Segment Display

The seven-segment display driver developed in Lab 5 can be reused to display the current status of the vending machine.

The display is used to show two values:

- The total amount of money inserted into the vending machine.
- The amount of change due when the total amount inserted exceeds 25 cents.

The numerical values can be converted from binary to binary-coded decimal using the `bin2bcd.v` module before being passed into the seven-segment display driver.

---

## Example Vending Machine Operations

### Example 1 – Exact Payment

| Action | Total Inserted | Change Due | Dispense |
|---|---:|---:|---:|
| Initial state | 0 | 0 | 0 |
| Insert nickel | 5 | 0 | 0 |
| Insert dime | 15 | 0 | 0 |
| Insert dime | 25 | 0 | 1 |
| Item taken | 0 | 0 | 0 |

In this example, the user inserts exactly 25 cents. The vending machine dispenses the item without returning any change.

### Example 2 – Payment with Change

| Action | Total Inserted | Change Due | Dispense |
|---|---:|---:|---:|
| Initial state | 0 | 0 | 0 |
| Insert dime | 10 | 0 | 0 |
| Insert quarter | 35 | 10 | 1 |
| Item taken | 0 | 0 | 0 |

In this example, the user inserts a total of 35 cents. The vending machine dispenses the item and asserts the `r10` output to return one dime.

### Example 3 – Maximum Change

| Action | Total Inserted | Change Due | Dispense |
|---|---:|---:|---:|
| Initial state | 0 | 0 | 0 |
| Insert dime | 10 | 0 | 0 |
| Insert dime | 20 | 0 | 0 |
| Insert quarter | 45 | 20 | 1 |
| Item taken | 0 | 0 | 0 |

In this example, the user inserts a total of 45 cents. The vending machine dispenses the item and asserts the `r20` output to return two dimes.

---

## Testbench and Simulation

### Vending Machine FSM Simulation

The testbench is used to verify the functionality of the vending machine controller before implementing the design on the FPGA board.

The expected functionality includes:

- Correct detection of nickel, dime, and quarter inputs.
- Correct accumulation of the total amount inserted.
- Correct state transitions based on coin insertion.
- No item dispensed when the total is less than 25 cents.
- Correct item dispensing when sufficient money is inserted.
- Correct calculation of change.
- Correct assertion of the `r5`, `r10`, and `r20` output signals.
- Correct handling of the `item_taken` signal.
- Returning to the initial state after a completed purchase.
- Correct reset functionality.

<img width="478" height="209" alt="image" src="https://github.com/user-attachments/assets/a9e665c8-d8b6-478a-8d8d-26b4e4ebefab" />


### Complete System Simulation

The complete system simulation verifies the interaction between the vending machine controller, pushbutton inputs, change output signals, and seven-segment display driver.

The expected functionality includes:

- Correct display of the total amount inserted.
- Correct display of the amount of change due.
- Correct activation of the change indicator LEDs.
- Correct operation of consecutive purchases.
- Correct reset of the vending machine.

*Insert complete system simulation screenshot here.*

---

## Conclusion

This lab demonstrates the design and implementation of a vending machine controller using Verilog and an FPGA board. The finite state machine is used to monitor coin insertion, determine when an item should be dispensed, and calculate the appropriate amount of change.

The system integrates finite state machines, sequential logic, pushbutton conditioning, LEDs, and seven-segment display drivers to create a practical digital control system.

Through this lab, the concepts of state transitions, input processing, output generation, and synchronous digital design are further reinforced. The vending machine demonstrates how finite state machines can be used to implement real-world automated systems.
