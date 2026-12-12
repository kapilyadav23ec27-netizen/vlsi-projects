// UART transmitter, 8 data bits, no parity, 1 stop bit (8N1)
module uart_tx #(
    parameter CLKS_PER_BIT = 434   // 50 MHz clock at 115200 baud
) (
    input            clk,
    input            rst,     // synchronous, active high
    input            start,
    input      [7:0] data,
    output reg       tx,
    output           busy
);
    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

    reg [1:0]  state;
    reg [15:0] count;
    reg [2:0]  index;
    reg [7:0]  shift;

    wire tick = (count == CLKS_PER_BIT - 1);
    assign busy = (state != IDLE);

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            count <= 0;
            index <= 0;
            shift <= 0;
        end else if (state == IDLE) begin
            count <= 0;
            index <= 0;
            if (start) begin
                shift <= data;
                state <= START;
            end
        end else if (!tick) begin
            count <= count + 1'b1;
        end else begin
            count <= 0;
            case (state)
                START: state <= DATA;
                DATA: begin
                    index <= index + 1'b1;
                    if (index == 3'd7) state <= STOP;
                end
                default: state <= IDLE;
            endcase
        end
    end

    always @(*) begin
        case (state)
            START:   tx = 1'b0;
            DATA:    tx = shift[index];   // LSB first
            default: tx = 1'b1;
        endcase
    end
endmodule
