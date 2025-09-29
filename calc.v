`timescale 1ns / 1ps
module calculator(
    input  [3:0] a, b,
    input  [1:0] op,
    output reg [8:0] abs_result,
    output reg neg
);

    reg signed [8:0] result;

    always @(*) begin
        // Perform the selected arithmetic operation
        case(op)
            2'b00: result = a + b;
            2'b01: result = a - b;
            2'b10: result = a * b;
            default: result = 0;
        endcase

        // Determine the absolute value and set the negative flag
        if (result < 0) begin
            neg = 1;
            abs_result = -result;
        end else begin
            neg = 0;
            abs_result = result;
        end
    end

endmodule
