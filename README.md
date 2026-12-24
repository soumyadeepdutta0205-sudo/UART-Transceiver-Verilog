# Design and Verification of an 8-Bit UART Transceiver Using Verilog HDL

An FPGA-oriented implementation of a configurable 8-bit Universal Asynchronous Receiver-Transmitter (UART) using Verilog HDL. The design supports serial data transmission and reception, configurable baud rates, selectable parity modes, and parity-error detection.

## 1. Project Overview

UART is an asynchronous serial communication protocol used for data exchange between digital systems. This project implements a complete UART transceiver using a modular RTL architecture.

The system consists of four main Verilog modules: a baud-rate generator, UART transmitter, UART receiver, and top-level integration module.

The design was functionally verified through simulation and subsequently synthesized using Intel Quartus Prime for a Cyclone V FPGA device.

## 2. Key Features

- 8-bit asynchronous serial communication.
- Independent transmitter and receiver modules.
- Configurable clock frequency and baud rate.
- LSB-first data transmission.
- Support for three parity configurations:
  - No parity
  - Even parity
  - Odd parity
- Parity generation and checking.
- Parity-error detection at the receiver.
- Modular and parameterized RTL implementation.
- FPGA synthesis and static timing analysis.

## 3. UART Frame Structure

The implemented UART frame follows the standard asynchronous serial communication format.

| Field | Description |
|---|---|
| Start bit | Indicates the beginning of a frame (logic 0). |
| Data bits | 8-bit data, transmitted LSB first. |
| Parity bit | Optional bit for even or odd parity. |
| Stop bit | Indicates the end of a frame (logic 1). |

The parity configuration can be selected through the `PARITY_MODE` parameter.

## 4. RTL Architecture

The design is divided into four modules:

| Module | Function |
|---|---|
| `uart_top.v` | Top-level integration of the UART subsystem. |
| `baud_generator.v` | Generates timing pulses for transmission and reception. |
| `uart_tx.v` | Implements serial transmission, frame generation, and parity generation. |
| `uart_rx.v` | Implements serial reception, data reconstruction, and parity checking. |

### Transmitter Operation

The transmitter operates through an FSM consisting of IDLE, START, DATA, PARITY, and STOP states. It serializes the input data and transmits the frame according to the configured baud rate.

### Receiver Operation

The receiver detects the incoming start bit, samples the serial data, reconstructs the original 8-bit word, and checks the optional parity bit. A parity mismatch is indicated through the parity-error status signal.

## 5. Simulation and Verification

Functional simulation was performed at three different baud-rate configurations:

- 10 kbaud
- 5 kbaud
- 2 kbaud

Ten different data patterns were used to verify transmission and reception.

**Functional verification result:** 10/10 test cases passed.

Parity-error detection was also tested by deliberately corrupting the transmitted parity bit. The receiver successfully identified the parity mismatch.

## 6. FPGA Synthesis and Timing Analysis

The RTL design was synthesized using Intel Quartus Prime 20.1.1 targeting a Cyclone V FPGA.

### Synthesis Results

| Parameter | Result |
|---|---:|
| FPGA Family | Cyclone V |
| Device | 5CGXBC3B6F23C7 |
| Logic Utilization | 47 ALMs |
| Available ALMs | 13,460 |
| Logic Utilization | Less than 1% |
| Total Registers | 65 |
| Total Pins | 27 |

### Timing Results

| Parameter | Result |
|---|---:|
| Maximum Frequency (Fmax) | 195.24 MHz |
| Clock Slack | 94.878 ns |
| Total Negative Slack (TNS) | 0.000 ns |
| Timing Model | Slow 1100 mV, 85°C |

The synthesized design achieved a maximum reported frequency of 195.24 MHz under the selected timing model, with zero total negative slack.

## 7. Repository Structure

```text
UART-Transceiver-Verilog/
│
├── rtl/
│   ├── uart_top.v
│   ├── baud_generator.v
│   ├── uart_tx.v
│   └── uart_rx.v
│
├── tb/
│   ├── tb_uart_top.v
│   ├── tb_uart_waveform.v
│   └── tb_uart_parity_error.v
│
├── quartus/
│   ├── UART_Transceiver.qpf
│   ├── uart_top.qsf
│   └── uart_top.sdc
│
├── images/
│   ├── block_diagram
│   ├── state_machine
│   ├── uart_operation
│   ├── simulation_results
│   └── synthesis_and_timing_results
│
└── documentation/
    ├── UART_Project_Report.pdf
    └── UART_Project_Presentation.pdf
```

## 8. Tools and Technologies

- **HDL:** Verilog
- **FPGA Development:** Intel Quartus Prime 20.1.1
- **Target FPGA Family:** Cyclone V
- **Verification:** Verilog testbenches and waveform analysis
- **Timing Analysis:** Quartus Prime Timing Analyzer

## 9. Future Improvements

- Support for configurable data widths.
- Implementation of FIFO-based buffering.
- Extended error detection, including framing and overrun errors.
- Hardware validation on a physical FPGA development board.

## 10. Author

**Soumyadeep Dutta**  
Electronics Engineering – VLSI Design and Technology  
Vellore Institute of Technology, Chennai

---

*Academic project developed as part of BEVD302L – Principles of Communication System.*
