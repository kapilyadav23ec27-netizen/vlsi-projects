# VLSI Projects (Verilog)

| Project | Description | Concepts |
|---|---|---|
| [4-bit ALU](alu-4bit) | 8 arithmetic and logic operations with carry and zero flags | Combinational design, exhaustive testing |
| [Synchronous FIFO](sync-fifo) | 8 x 8 buffer with full and empty flags | Sequential logic, pointers, memory |
| [UART transmitter](uart-tx) | 8N1 serial transmitter with configurable baud divider | State machines, serial protocols |
| [SPI master](spi-master) | Mode 0, 8-bit full-duplex transfer | Clock division, shift registers |

## Run a simulation (Icarus Verilog)

    cd alu-4bit  && iverilog -o sim alu.v alu_tb.v         && vvp sim
    cd sync-fifo && iverilog -o sim fifo.v fifo_tb.v       && vvp sim
    cd uart-tx   && iverilog -o sim uart_tx.v uart_tx_tb.v && vvp sim
    cd spi-master && iverilog -o sim spi_master.v spi_master_tb.v && vvp sim

Run each line from the repository root. Each testbench also writes a `.vcd` waveform file.
