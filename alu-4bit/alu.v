// 4-bit combinational ALU
module alu (
    input      [3:0] a,
    input      [3:0] b,
    input      [2:0] op,
    output reg [3:0] y,
    output reg       carry,  // carry out, borrow, or shifted-out bit
    output           zero
);
    always @(*) begin
        carry = 1'b0;
        case (op)
            3'b000: {carry, y} = {1'b0, a} + {1'b0, b};  // ADD
            3'b001: {carry, y} = {1'b0, a} - {1'b0, b};  // SUB
            3'b010: y = a & b;                           // AND
            3'b011: y = a | b;                           // OR
            3'b100: y = a ^ b;                           // XOR
            3'b101: y = ~a;                              // NOT
            3'b110: {carry, y} = {a, 1'b0};              // shift left
            3'b111: {y, carry} = {1'b0, a};              // shift right
            default: y = 4'd0;
        endcase
    end

    assign zero = (y == 4'd0);
endmodule
