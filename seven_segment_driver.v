`timescale 1ns / 1ps

module sevenseg(
    // Global signals
    input clock,
    input reset,

    // 4-bit BCD input for each of the 4 digits
    input [3:0] in0,  // Digit 3 (left-most)
    input [3:0] in1,  // Digit 2
    input [3:0] in2,  // Digit 1
    input [3:0] in3,  // Digit 0 (right-most)

    // Outputs for the seven segments and decimal point (active-low)
    output a, b, c, d, e, f, g,
    output dp,

    // 4-bit anode enable signal (active-low)
    output [3:0] an);

// Parameter for counter width. N=20 is optimized for a ~100MHz clock.
localparam N = 20;

// Free-running counter to control the multiplexing
reg [N-1:0] count;

// Sequential logic for the counter
always @ (posedge clock or posedge reset)
begin
    if (reset)
        count <= 0;
    else
        count <= count + 1;
end

// Combinational logic for display driving
reg [3:0] selected_digit; // Register to hold the BCD value of the currently active digit
reg [3:0] an_temp;        // Register for the 4-bit anode enable
reg [6:0] sseg_temp;      // Register for the 7-segment pattern

always @ (*)
begin
    // Part 1: Multiplexer
    // Select which digit to display based on the counter's most significant bits.
    // This also determines which anode is enabled (active low).
    case(count[N-1:N-2])
        2'b00 : // Select digit 0 (right-most)
        begin
            selected_digit = in3;
            an_temp = 4'b1110; // an[0] is low
        end
        2'b01: // Select digit 1
        begin
            selected_digit = in2;
            an_temp = 4'b1101; // an[1] is low
        end
        2'b10: // Select digit 2
        begin
            selected_digit = in1;
            an_temp = 4'b1011; // an[2] is low
        end
        2'b11: // Select digit 3 (left-most)
        begin
            selected_digit = in0;
            an_temp = 4'b0111; // an[3] is low
        end
        default: 
        begin
            selected_digit = 4'hF; // Default to a blank
            an_temp = 4'b1111;    // All anodes off
        end
    endcase

    // Part 2: BCD to 7-Segment Decoder
    // Convert the selected 4-bit BCD number into the correct 7-segment pattern.
    // The patterns here are for a common-anode display (0 = LED on).
    case(selected_digit)
        4'd0: sseg_temp = 7'b1000000; // 0
        4'd1: sseg_temp = 7'b1111001; // 1
        4'd2: sseg_temp = 7'b0100100; // 2
        4'd3: sseg_temp = 7'b0110000; // 3
        4'd4: sseg_temp = 7'b0011001; // 4
        4'd5: sseg_temp = 7'b0010010; // 5
        4'd6: sseg_temp = 7'b0000010; // 6
        4'd7: sseg_temp = 7'b1111000; // 7
        4'd8: sseg_temp = 7'b0000000; // 8
        4'd9: sseg_temp = 7'b0010000; // 9
        default: sseg_temp = 7'b1111111; // Display is off (blank)
    endcase
end

// Assign the combinational logic outputs to the module's output ports
assign an = an_temp;
assign {g, f, e, d, c, b, a} = sseg_temp;
assign dp = 1'b1; // Decimal point is always off (high for common anode)

endmodule

