 # UART Design and Simulation

Glowlogics VLSI Internship — Major Project 2

## Overview
UART transmitter and receiver designed using Verilog.
The testbench connects TX to RX for serial data verification.

## Features
- 8-bit serial data
- 1 start bit and 1 stop bit
- LSB-first transmission
- Configurable clocks per bit
- Transmit busy and receive done signals

## Files
- uart_tx.v — UART transmitter
- uart_rx.v — UART receiver
- uart_tb.v — Loopback testbench

## Tools
- Icarus Verilog
- GTKWave
- Yosys

## Simulation
```bash
iverilog -o uart_sim uart_tx.v uart_rx.v uart_tb.v
vvp uart_sim
gtkwave uart.vcd
```

## Test Results
A5, 00, FF and 55 passed in loopback simulation.

## Synthesis
```bash
yosys -l synthesis.log -p "read_verilog uart_tx.v uart_rx.v; synth; stat"
```