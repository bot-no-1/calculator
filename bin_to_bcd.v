`timescale 1ns / 1ps

module bin2bcd(
    input clk,
    input rst_n,
    input [7:0] i_bin,      // Input: 8-bit binary [0-255]
    output reg [3:0] hundreds, // Output: BCD Hundreds Digit
    output reg [3:0] tens,     // Output: BCD Tens Digit
    output reg [3:0] ones      // Output: BCD Ones Digit
);

// Internal pipeline register for the input
reg [7:0] bin_ff;

// Internal register for the combinational result
reg [11:0] bcd_result; 
// Temporary register to hold BCD digits and binary bits for shifting
reg [19:0] temp_reg; 
// Use 'integer' for loop counters in simulation

integer i;

// --- Stage 1: Input Pipeline Register ---
always @(posedge clk) begin
    if(!rst_n) begin
        bin_ff <= 8'h00;
    end
    else begin
        bin_ff <= i_bin;
    end
end

// --- Combinational Logic: Correct Double Dabble Algorithm ---
always @(*) begin
   

    // Initialize with binary value in lower bits
    temp_reg = {12'h000, bin_ff};

    // Loop 8 times for 8 bits
    for (i = 0; i < 8; i = i + 1) begin
        
        // 1. CORRECT FIRST: If any BCD digit is > 4, add 3
        if(temp_reg[11:8] > 4) begin // Ones digit
            temp_reg[11:8] = temp_reg[11:8] + 3;
        end
        if(temp_reg[15:12] > 4) begin // Tens digit
            temp_reg[15:12] = temp_reg[15:12] + 3;
        end
        if(temp_reg[19:16] > 4) begin // Hundreds digit
            temp_reg[19:16] = temp_reg[19:16] + 3;
        end

        // 2. SHIFT SECOND: Shift the whole thing left by 1
        temp_reg = temp_reg << 1;
    end
    
    // The final BCD result is in the upper bits
    bcd_result = temp_reg[19:8];
end

// --- Stage 2: Output Pipeline Register ---
always @(posedge clk) begin
    if(!rst_n) begin
        hundreds <= 4'h0;
        tens     <= 4'h0;
        ones     <= 4'h0;
    end
    else begin
        // Latch the combinational result into the output registers
        hundreds <= bcd_result[11:8];
        tens     <= bcd_result[7:4];
        ones     <= bcd_result[3:0];
    end
end
endmodule