# Motion Tracker

A configurable digital motion tracking ASIC designed for rotary encoder applications using SKY130 CMOS technology.

## Features

- 16-bit position tracking
- Forward and reverse direction detection
- Selectable X1, X2 and X4 decoding modes
- Programmable digital noise filtering
- Two-stage input synchronization
- Programmable speed measurement
- Invalid transition detection
- Register-based configuration
- Atomic snapshot readout

## Design Specifications

| Parameter | Value |
|---|---|
| HDL | Verilog |
| Clock frequency | 10 MHz |
| Technology | SKY130 |
| Target shuttle | TTSKY26e |
| Target area | 1×1 tile |
| Top module | tt_um_motion_tracker |

## Verification Results

| Parameter | Result |
|---|---|
| Behavioral simulation | 31/31 checks passed |
| FPGA LUTs | 167 |
| Flip-flops | 145 |
| Latches | 0 |
| Setup slack | +92.285 ns |
| Hold slack | +0.146 ns |

The FPGA synthesis and internal timing results were obtained using Vivado 2025.2.

## Design Tools

Vivado, Verilog, SystemVerilog, Cocotb, Yosys, LibreLane, OpenROAD and KLayout.

## Acknowledgment

Inspired by the open-source Quadrature Encoder Interface project by Jake Drew. The extended implementation was developed with AI-assisted design guidance.

## Project Status

RTL simulation and FPGA synthesis completed. ASIC physical implementation and GDSII verification pending.
