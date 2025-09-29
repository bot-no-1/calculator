`timescale 1ns / 1ps
module calculator_top(
    // Global Inputs from Basys 3 Board
    input clock,
    input reset,

    // User Inputs from Switches
    input [3:0] a_in,
    input [3:0] b_in,
    input [1:0] op_in,

    // Outputs to the Seven-Segment Display
    output a, b, c, d, e, f, g, dp,
    output [3:0] an,

    // Output to an LED for the negative sign
    output neg_led
);

    // --- Internal Wires to Connect Modules ---
    wire [8:0] abs_result_wire; // From calculator to bin2bcd
    wire neg_wire;              // From calculator to neg_led

    // BCD wires from bin2bcd to sevenseg driver
    wire [3:0] bcd_hundreds;
    wire [3:0] bcd_tens;
    wire [3:0] bcd_ones;

    // --- Module Instantiations ---

    // 1. Calculator Unit
    calculator calculator_unit (
        .a(a_in),
        .b(b_in),
        .op(op_in),
        .abs_result(abs_result_wire),
        .neg(neg_wire)
    );

    // 2. Binary to BCD Converter Unit
    bin2bcd b2d_converter (
        .clk(clock),
        .rst_n(~reset), // bin2bcd uses active-low reset
        .i_bin(abs_result_wire[7:0]), // Converter takes an 8-bit input
        .hundreds(bcd_hundreds),
        .tens(bcd_tens),
        .ones(bcd_ones)
    );

    // 3. Seven-Segment Display Driver Unit
    sevenseg display_driver (
        .clock(clock),
        .reset(reset),
        // Connect the BCD digits to the display inputs.
        // The left-most digit (in0) is unused, so we tie it to a value
        // that will make it blank (any value > 9 triggers the default).
        .in0(4'hF),
        .in1(bcd_hundreds),
        .in2(bcd_tens),
        .in3(bcd_ones),
        // Connect segment and anode outputs
        .a(a), .b(b), .c(c), .d(d), .e(e), .f(f), .g(g), .dp(dp),
        .an(an)
    );

    // --- Final Output Assignment ---

    // Connect the calculator's negative flag directly to the LED output
    assign neg_led = neg_wire;

endmodule
