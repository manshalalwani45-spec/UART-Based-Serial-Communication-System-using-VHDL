# UART Transmitter and Receiver using VHDL

## Project Overview

This project implements an integrated Universal Asynchronous Receiver Transmitter (UART) using VHDL. It consists of a transmitter and receiver designed within a single RTL module and verified through simulation using Xilinx Vivado.

The design demonstrates serial data transmission and reception, along with loopback verification to check the accuracy of the received data.

## Objectives

- Design an integrated UART transmitter and receiver using VHDL.
- Implement serial data transmission and reception.
- Understand UART frame structure and timing.
- Verify data integrity through loopback simulation.
- Analyze the design using simulation waveforms.

## Tools and Technologies

- **Hardware Description Language:** VHDL
- **Design and Simulation Tool:** Xilinx Vivado
- **Design Approach:** RTL (Register Transfer Level)

## Design Description

The project consists of two main functional sections:

### 1. UART Transmitter (TX)

The transmitter converts 8-bit parallel input data into a serial data stream.

- Accepts data through an 8-bit input.
- Initiates transmission using the `tx_start` signal.
- Generates a UART frame consisting of:
  - 1 Start bit
  - 8 Data bits
  - 1 Stop bit
- Uses `tx_busy` to indicate an ongoing transmission.

### 2. UART Receiver (RX)

The receiver captures incoming serial data and reconstructs the original 8-bit parallel data.

- Detects the incoming start bit.
- Samples the incoming data bits.
- Validates the stop bit.
- Provides received data through `rx_data`.
- Generates `rx_ready` when valid data is available.
- Uses `framing_error` to indicate an invalid stop bit.

The receiver also incorporates a two-stage synchronizer for the incoming serial signal.

## Loopback Verification

The integrated design was verified using a VHDL testbench.

In the testbench, the transmitter output (`tx`) is directly connected to the receiver input (`rx`), creating a loopback configuration.

The testbench transmits four different 8-bit data patterns and checks whether the receiver successfully reconstructs the transmitted values.

### Test Cases

| Transmitted Data | Expected Received Data |
|:---:|:---:|
| B2 | B2 |
| 55 | 55 |
| 00 | 00 |
| FF | FF |

All four test cases were successfully verified.

## Simulation Configuration

| Parameter | Value |
|---|---|
| Clock Period | 10 ns |
| Clock Frequency | 100 MHz |
| CLKS_PER_BIT (Testbench) | 10 |
| Bit Period | 100 ns |
| UART Frame | 1 Start + 8 Data + 1 Stop bit |

**Note:** The testbench uses a reduced `CLKS_PER_BIT` value of 10 to accelerate simulation. The integrated RTL module has a default value of 868, corresponding approximately to 115200 baud with a 100 MHz system clock.

## Simulation Results

The simulation verifies:

- Successful serial transmission and reception.
- Correct reconstruction of all four transmitted data patterns.
- Proper transmitter and receiver busy status.
- Generation of the `rx_ready` indication.
- No framing errors during the tested transmissions.

**Simulation Status:** PASS – All four UART loopback bytes received correctly.

### Simulation Waveform

The waveform illustrates the interaction between the transmitter and receiver, including the transmitted data, received data, busy signals and verification status.

## Project Scope

This project focuses on VHDL-based RTL design and functional simulation using Xilinx Vivado.

The design was verified through a loopback testbench. Physical FPGA implementation and hardware-level testing were not performed as part of this project.

## Repository Structure

```text
UART-Transmitter-Receiver-VHDL/
│
├── src/
│   └── UART_Integration.vhd
│
├── testbench/
│   └── tb_UART_Integration.vhd
│
├── simulation_results/
│   ├── Integration_Waveform.png
│   └── Simulation_Pass.png
│
└── README.md
```

## Learning Outcomes

- Understanding UART communication and serial data framing.
- Developing integrated transmitter and receiver logic using VHDL.
- Working with RTL design concepts and finite state machines.
- Writing testbenches for functional verification.
- Analyzing digital simulation waveforms using Vivado.

---

**Project Type:** Academic / Digital Design Project  
**Language:** VHDL  
**Verification:** Functional Simulation