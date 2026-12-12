`timescale 1ns/1ps
module alu_tb;
    reg  [3:0] a, b;
    reg  [2:0] op;
    wire [3:0] y;
    wire       carry, zero;
    reg  [4:0] exp;   // {carry, y}
    integer i, errors;

    alu dut (.a(a), .b(b), .op(op), .y(y), .carry(carry), .zero(zero));

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, alu_tb);
        errors = 0;
        // every combination of op, a and b
        for (i = 0; i < 2048; i = i + 1) begin
            {op, a, b} = i;
            #5;
            case (op)
                3'd0: exp = a + b;
                3'd1: exp = {(a < b), a - b};
                3'd2: exp = {1'b0, a & b};
                3'd3: exp = {1'b0, a | b};
                3'd4: exp = {1'b0, a ^ b};
                3'd5: exp = {1'b0, ~a};
                3'd6: exp = {a[3], a[2:0], 1'b0};
                3'd7: exp = {a[0], 1'b0, a[3:1]};
            endcase
            if ({carry, y} !== exp || zero !== (exp[3:0] == 0)) begin
                errors = errors + 1;
                $display("FAIL op=%0d a=%0d b=%0d got=%b exp=%b", op, a, b, {carry, y}, exp);
            end
        end
        if (errors == 0) $display("PASS: all 2048 cases");
        else             $display("%0d errors", errors);
        $finish;
    end
endmodule
