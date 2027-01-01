# Clock Domain Crossing (CDC) Design and Verification

## Overview

This project explores the design, simulation, synthesis, and implementation analysis of common Clock Domain Crossing (CDC) techniques using Verilog/SystemVerilog and AMD Xilinx Vivado.

It contains six practical CDC designs, progressing from basic single-bit synchronization to a dual-clock asynchronous FIFO. Each design includes RTL implementation and a dedicated testbench.

The project focuses on understanding metastability, clock-domain synchronization, safe data transfer, reset synchronization, asynchronous FIFO operation, and CDC analysis using Vivado reports.

## Tools and Technologies

- SystemVerilog
- AMD Xilinx Vivado 2025.2
- Xilinx 7-Series FPGA
- Vivado Simulator (XSim)
- Tcl and XDC Constraints
- CDC, timing, and utilization analysis

## Project Structure

```text
Clock-Domain-Crossing-Design-and-Verification/
│
├── RTL/
│   ├── two_flop_sync.sv
│   ├── toggle_pulse_sync.sv
│   ├── request_ack_cdc.sv
│   ├── multibit_cdc.sv
│   ├── reset_synchronizer.sv
│   ├── async_fifo.sv
│   └── cdc_top.sv
│
├── Test Bench/
│   ├── tb_two_flop_sync.sv
│   ├── tb_toggle_pulse_sync.sv
│   ├── tb_request_ack_cdc.sv
│   ├── tb_multibit_cdc.sv
│   ├── tb_reset_synchronizer.sv
│   └── tb_async_fifo.sv
│
├── Constraints/
│   └── cdc_constraints.xdc
│
├── Reports/
│   ├── Simulation/
│   ├── Utilization/
│   ├── CDC/
│   ├── Timing/
│   ├── Bus_Skew/
│   ├── Clock_Interaction/
│   └── Methodology/
│
├── Waveforms/
├── .gitignore
└── README.md
```

## Implemented CDC Designs

### 1. Two-Flop Synchronizer

- Implements a two-stage flip-flop synchronizer for single-bit signals.
- Uses `ASYNC_REG` attributes for synchronizer recognition.
- Demonstrates basic metastability mitigation in a destination clock domain.
- Verified through simulation and Vivado CDC analysis.

### 2. Toggle Pulse Synchronizer

- Transfers an event between unrelated clock domains using a toggle-based mechanism.
- Uses a two-stage synchronizer and XOR edge detection to reconstruct a destination-domain pulse.
- Demonstrates pulse transfer without directly sampling a narrow asynchronous pulse.
- Requires sufficient spacing between source events to avoid missed or cancelled toggles.

### 3. Request-Acknowledgement Handshake CDC

- Implements a four-phase request-acknowledgement handshake.
- Synchronizes request and acknowledgement signals across clock domains.
- Keeps the source busy until the handshake completes.
- Demonstrates controlled event transfer between unrelated clock domains.

### 4. Multi-Bit Bundled-Data CDC

- Transfers a 32-bit data word between asynchronous clock domains.
- Uses a request-acknowledgement handshake to control data capture.
- Holds the source data stable during the transfer.
- Uses synchronized control signals and a destination-side valid pulse.
- Includes a bundled-data timing constraint in the XDC file.

### 5. Reset Synchronizer

- Implements asynchronous reset assertion and synchronous reset deassertion.
- Uses a two-stage reset synchronizer.
- Demonstrates independent reset release synchronization for a clock domain.

### 6. Asynchronous FIFO

- Implements an 8-entry, 8-bit asynchronous FIFO.
- Uses independent write and read clocks.
- Uses binary pointers for memory addressing and Gray-coded pointers for clock-domain crossing.
- Includes two-stage synchronizers for Gray-coded pointer transfer.
- Implements full and empty detection.
- Uses local reset synchronizers for the write and read clock domains.
- Synthesized using distributed RAM resources on the target FPGA.

## Verification

Each practical has a dedicated SystemVerilog testbench.

The asynchronous FIFO testbench includes directed tests for:

- Reset behavior
- FIFO fill and full detection
- Write blocking while full
- Ordered readback
- Empty detection and read blocking
- Pointer wraparound
- Simultaneous read/write operations at different occupancy levels
- Simultaneous requests while empty and full
- Read-data register behavior while empty

**Asynchronous FIFO simulation:** All directed tests passed.

## Implementation and Analysis

The asynchronous FIFO was synthesized and implemented using Vivado 2025.2.

### Target Device

- FPGA: AMD Xilinx 7-Series
- Part: `xc7a12ticsg325-1L`
- Write clock period: 10 ns
- Read clock period: 14 ns

### Resource Utilization

| Resource | Utilization |
|---|---:|
| Slice LUTs | 29 |
| Slice Registers | 44 |
| BUFG | 2 |
| Bonded IOB | 23 |
| Block RAM | 0 |
| DSP | 0 |
| Latches | 0 |

The FIFO memory was inferred using distributed RAM resources.

### CDC and Timing Analysis

Vivado reports were generated to inspect:

- Clock-domain crossings
- Synchronizer recognition
- Gray-pointer crossing constraints
- Bus skew
- Timing summary
- Clock interactions
- Design methodology checks

The FIFO Gray-pointer crossings use datapath maximum-delay and bus-skew constraints. The design also includes reset-related timing exceptions.

**CDC analysis limitation:** Vivado reports CDC-15 warnings on RAM-related paths from the inferred distributed-memory implementation to the read-data registers. These warnings remain an open architectural review item. The applied timing exception does not establish CDC safety or constitute complete CDC signoff.

The project is intended as a practical learning and verification exercise, not a production-qualified CDC implementation.

## Key Learning Outcomes

- Understanding metastability and synchronizer design.
- Implementing single-bit and pulse CDC techniques.
- Designing request-acknowledgement handshakes.
- Understanding bundled-data transfer requirements.
- Implementing asynchronous assertion and synchronous reset release.
- Designing asynchronous FIFOs using binary and Gray-coded pointers.
- Applying XDC timing constraints to CDC paths.
- Analyzing Vivado CDC, timing, bus-skew, and utilization reports.

## Author

**Pratik Rathod**

B.Tech – Electronics and Communication Technology  
Indian Institute of Information Technology, Surat

GitHub: [Pratikr07](https://github.com/Pratikr07)