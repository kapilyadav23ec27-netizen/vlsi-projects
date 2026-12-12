`timescale 1ns/1ps
module spi_master_tb;
    reg        clk = 0, rst = 1, start = 0;
    reg  [7:0] tx_data = 0;
    wire       sclk, mosi, cs_n, done, miso;
    wire [7:0] rx_data;
    reg  [7:0] slave_tx, slave_rx;
    integer errors = 0;

    spi_master dut (.clk(clk), .rst(rst), .start(start), .tx_data(tx_data),
                    .miso(miso), .sclk(sclk), .mosi(mosi), .cs_n(cs_n),
                    .rx_data(rx_data), .done(done));

    always #5 clk = ~clk;

    // simple slave model
    assign miso = slave_tx[7];
    always @(posedge sclk) slave_rx <= {slave_rx[6:0], mosi};
    always @(negedge sclk) slave_tx <= {slave_tx[6:0], 1'b0};

    task transfer(input [7:0] m, input [7:0] s);
        begin
            @(negedge clk);
            tx_data  = m;
            slave_tx = s;
            start    = 1;
            @(negedge clk);
            start = 0;
            @(posedge done);
            #1;
            if (rx_data !== s || slave_rx !== m || cs_n !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL: sent %h got %h, expected %h got %h", m, slave_rx, s, rx_data);
            end
        end
    endtask

    initial begin
        $dumpfile("spi.vcd");
        $dumpvars(0, spi_master_tb);
        repeat (2) @(negedge clk);
        rst = 0;
        transfer(8'hA5, 8'h3C);
        transfer(8'h01, 8'h80);
        if (errors == 0) $display("PASS");
        else             $display("%0d errors", errors);
        $finish;
    end

    initial begin
        #10000 $display("FAIL: timeout");
        $finish;
    end
endmodule
