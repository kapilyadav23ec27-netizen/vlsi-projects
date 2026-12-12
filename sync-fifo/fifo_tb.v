`timescale 1ns/1ps
module fifo_tb;
    reg        clk = 0, rst = 1, wr_en = 0, rd_en = 0;
    reg  [7:0] wr_data = 0;
    wire [7:0] rd_data;
    wire       full, empty;
    integer i, errors = 0;

    fifo dut (.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
              .wr_data(wr_data), .rd_data(rd_data), .full(full), .empty(empty));

    always #5 clk = ~clk;

    task check(input ok, input [159:0] name);
        if (ok !== 1'b1) begin
            errors = errors + 1;
            $display("FAIL: %0s", name);
        end
    endtask

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, fifo_tb);
        repeat (2) @(negedge clk);
        rst = 0;
        check(empty && !full, "empty after reset");

        wr_en = 1;
        for (i = 0; i < 8; i = i + 1) begin
            wr_data = 8'h10 + i;
            @(negedge clk);
        end
        check(full, "full");
        wr_data = 8'hFF;          // must be ignored
        @(negedge clk);
        wr_en = 0;

        rd_en = 1;
        for (i = 0; i < 8; i = i + 1) begin
            @(negedge clk);
            check(rd_data == 8'h10 + i, "read order");
        end
        check(empty, "empty after reads");
        @(negedge clk);           // read while empty
        check(empty && rd_data == 8'h17, "underflow");

        if (errors == 0) $display("PASS");
        else             $display("%0d errors", errors);
        $finish;
    end
endmodule
