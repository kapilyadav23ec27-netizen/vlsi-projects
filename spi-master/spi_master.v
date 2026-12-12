// SPI master, mode 0 (CPOL=0, CPHA=0), 8 bits, MSB first
module spi_master #(
    parameter CLK_DIV = 4     // system clocks per half SCLK period (1 to 255)
) (
    input            clk,
    input            rst,     // synchronous, active high
    input            start,
    input      [7:0] tx_data,
    input            miso,
    output reg       sclk,
    output           mosi,
    output reg       cs_n,
    output reg [7:0] rx_data,
    output reg       done     // high for one clock when a byte completes
);
    reg [7:0] tx_shift, rx_shift;
    reg [7:0] count;
    reg [2:0] index;

    assign mosi = tx_shift[7];

    always @(posedge clk) begin
        done <= 1'b0;
        if (rst) begin
            sclk     <= 1'b0;
            cs_n     <= 1'b1;
            rx_data  <= 0;
            tx_shift <= 0;
            rx_shift <= 0;
            count    <= 0;
            index    <= 0;
        end else if (cs_n) begin                 // idle
            if (start) begin
                cs_n     <= 1'b0;
                tx_shift <= tx_data;
                count    <= 0;
                index    <= 0;
            end
        end else if (count != CLK_DIV - 1) begin
            count <= count + 1'b1;
        end else begin
            count <= 0;
            sclk  <= ~sclk;
            if (!sclk) begin                     // rising edge: sample
                rx_shift <= {rx_shift[6:0], miso};
            end else if (index == 3'd7) begin    // last falling edge
                cs_n    <= 1'b1;
                rx_data <= rx_shift;
                done    <= 1'b1;
            end else begin                       // falling edge: shift
                tx_shift <= {tx_shift[6:0], 1'b0};
                index    <= index + 1'b1;
            end
        end
    end
endmodule
