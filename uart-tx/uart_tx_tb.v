`timescale 1ns/1ps
module uart_tx_tb;
    reg        clk = 0, rst = 1, start = 0;
    reg  [7:0] data = 8'hA5;
    wire       tx, busy;
    integer i, errors = 0;

    uart_tx #(.CLKS_PER_BIT(4)) dut (.clk(clk), .rst(rst), .start(start),
                                     .data(data), .tx(tx), .busy(busy));

    always #5 clk = ~clk;

    task expect_bit(input value);
        if (tx !== value) begin
            errors = errors + 1;
            $display("FAIL at %0t: tx=%b expected %b", $time, tx, value);
        end
    endtask

    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);
        repeat (2) @(negedge clk);
        rst = 0;
        expect_bit(1'b1);                 // idle line
        start = 1;
        @(negedge clk);
        start = 0;
        @(negedge clk);
        expect_bit(1'b0);                 // start bit
        for (i = 0; i < 8; i = i + 1) begin
            repeat (4) @(negedge clk);
            expect_bit(data[i]);
        end
        repeat (4) @(negedge clk);
        expect_bit(1'b1);                 // stop bit
        repeat (4) @(negedge clk);
        if (busy !== 1'b0) begin
            errors = errors + 1;
            $display("FAIL: still busy");
        end
        if (errors == 0) $display("PASS");
        else             $display("%0d errors", errors);
        $finish;
    end
endmodule
