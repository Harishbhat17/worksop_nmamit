`timescale 1ns/1ps

// =====================================
// Sequential ALU (with carry and overflow)
// Asynchronous reset + preset
// =====================================
module alu_seq_with_overflow (
    input  wire        clk,
    input  wire        rst,      // asynchronous reset (active high)
    input  wire        preset,   // asynchronous preset (active high)
    input  wire [3:0]  A,
    input  wire [3:0]  B,
    input  wire [2:0]  opcode,   // 000=ADD, 001=SUB, 010=INC, 011=DEC,
                                 // 100=XOR, 101=AND, 110=OR, 111=LOADA
    output reg  [3:0]  result,
    output reg         cout,     // carry out (for SUB: ~borrow)
    output reg         ovf,      // signed overflow flag
    output wire        zero
);

    reg [4:0] tmp;

    // Sequential always block
    always @(posedge clk or posedge rst or posedge preset) begin
        if (rst) begin
            // Async Reset: clear all outputs
            result <= 4'd0;
            cout   <= 1'b0;
            ovf    <= 1'b0;
            tmp    <= 5'd0;
        end 
        else if (preset) begin
            // Async Preset: force outputs to all 1s
            result <= 4'hF;
            cout   <= 1'b1;
            ovf    <= 1'b1;
            tmp    <= 5'h1F;
        end 
        else begin
            // Normal operation
            result <= 4'd0;
            cout   <= 1'b0;
            ovf    <= 1'b0;
            tmp    <= 5'd0;

            case (opcode)
                3'b000: begin // ADD
                    tmp    <= {1'b0, A} + {1'b0, B};
                    result <= tmp[3:0];
                    cout   <= tmp[4];
                    ovf    <= (A[3] == B[3]) && (tmp[3] != A[3]);
                end
                3'b001: begin // SUB
                    tmp    <= {1'b0, A} + {1'b0, ~B} + 5'b00001;
                    result <= tmp[3:0];
                    cout   <= tmp[4]; // ~borrow
                    ovf    <= (A[3] != B[3]) && (tmp[3] != A[3]);
                end
                3'b010: begin // INC
                    tmp    <= {1'b0, A} + 5'b00001;
                    result <= tmp[3:0];
                    cout   <= tmp[4];
                    ovf    <= (~A[3]) && tmp[3];
                end
                3'b011: begin // DEC
                    tmp    <= {1'b0, A} + {1'b0, 4'b1111}; // A - 1
                    result <= tmp[3:0];
                    cout   <= tmp[4];
                    ovf    <= A[3] && ~tmp[3];
                end
                3'b100: result <= A ^ B;   // XOR
                3'b101: result <= A & B;   // AND
                3'b110: result <= A | B;   // OR
                3'b111: result <= ~(A^B);       // LOADA
            endcase
        end
    end

    assign zero = (result == 4'd0);

endmodule
