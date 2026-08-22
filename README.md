# AXI-Based MicroBlaze SoC — Custom I²C / SPI / UART Peripherals

> A MicroBlaze SoC on Basys3 built around custom AXI4-Lite peripheral IPs (I²C, SPI, UART master). The peripherals are designed in RTL, integrated over an AXI interconnect, and driven by a layered bare-metal firmware stack that runs a stopwatch application on an I²C LCD.

![Verilog](https://img.shields.io/badge/RTL-Verilog-blue)
![AXI](https://img.shields.io/badge/Bus-AXI4--Lite-purple)
![MicroBlaze](https://img.shields.io/badge/SoC-MicroBlaze-green)
![Embedded C](https://img.shields.io/badge/Firmware-Embedded%20C-orange)
![Tool](https://img.shields.io/badge/Tool-Vivado%20%2F%20Vitis-red)

---

## Overview

Rather than using vendor-provided peripheral IPs, this project implements its own I²C, SPI, and UART master controllers in RTL and exposes each through an AXI4-Lite register interface. The controllers are attached to a MicroBlaze soft processor over an AXI interconnect, and a layered bare-metal firmware stack (register HAL → device drivers → application) drives them. The end application is an interrupt-driven stopwatch that displays elapsed time on a 16×2 I²C LCD and communicates over UART and SPI. The goal was to build a full hardware/software path — from custom bus-attached RTL up to application firmware — and understand how a register map becomes a driver API.

---

## Features / Specifications

| Item | Spec |
|------|------|
| Soft processor | Xilinx MicroBlaze |
| Bus | AXI4-Lite interconnect |
| Custom peripherals | I²C master, SPI master, UART (register-mapped IP) |
| Peripheral register map | `CR`, `ADDR`, `TDR`, `RDR`, `SR` (per controller) |
| System clock | 100 MHz (10 ns) |
| Interrupts | Timer, UART, SPI, I²C via AXI INTC |
| Application | Interrupt-driven stopwatch on 16×2 I²C LCD |
| Target | Xilinx Artix-7 (Basys3) |

---

## Architecture

<!-- TODO: Export the Vivado block design (design_1) as an image to docs/soc_block_diagram.png
     and embed it here — the SoC diagram is the highest-impact figure for this project. -->

The MicroBlaze connects to the custom peripherals through an AXI4-Lite interconnect. Each peripheral is a register-mapped slave with its own address space; an AXI INTC aggregates their interrupt lines back to the processor.

| Block | Role |
|-------|------|
| MicroBlaze | Soft CPU running the bare-metal firmware |
| AXI Interconnect | Routes AXI4-Lite transactions to each peripheral |
| I²C Master IP | Custom controller driving the 16×2 LCD |
| SPI Master IP | Custom controller for SPI transfers |
| UART IP | Serial console / host communication |
| AXI INTC | Interrupt controller aggregating timer/UART/SPI/I²C IRQs |
| LMB BRAM | Instruction/data memory for MicroBlaze |

---

## Design Details

### Custom Peripheral Register Map

Each controller is exposed to software as a small, uniform register block, which keeps the driver layer consistent across peripherals:

| Register | Role |
|----------|------|
| `CR`  | Control — enable, interrupt enable, mode, start |
| `ADDR`| Target address (I²C slave address / direction bit) |
| `TDR` | Transmit data |
| `RDR` | Receive data |
| `SR`  | Status — busy, done, RX-available flags |

A transfer is issued by writing address and data, setting the transfer length, then asserting start in `CR`; completion is polled or signalled through `SR` and the interrupt line. Keeping the same register shape for I²C and SPI meant the HAL layer could follow one pattern per peripheral.

### Layered Firmware

The firmware is split into three layers so that hardware detail stays isolated from application logic:

- **HAL** (`fw/hal/`) — thin register-access wrappers over each peripheral (`I2C`, `SPI`, `UART`, `TMR`, `GPIO`). Structs mirror the register map (e.g. `I2C_TypeDef { CR, ADDR, TDR, RDR, SR }`) so accesses are direct and typed.
- **Drivers** (`fw/driver/`) — board-level devices built on the HAL: `LCD` (over I²C), `Button`, `LED`, `FND`.
- **Application** (`fw/ap/`) — the `StopWatch` state machine (STOP / RUN / CLEAR) that ties timing, display, and input together.

`main.c` wires it up: Timer0 generates a 1 ms tick via interrupt, buttons drive state transitions, and the LCD is refreshed on a 100 ms cadence.

### Interrupt-Driven Timing

The stopwatch base tick comes from a hardware timer interrupt (prescaler/auto-reload configured in `main`), not a busy-wait, so the CPU stays free for UART/SPI/I²C event handling. A shared interrupt setup routes all peripheral IRQs through the AXI INTC.

---

## Results

<!-- TODO: Fill in from the Vivado implementation and timing reports for the whole SoC.
     Omit rows that don't apply. -->

| Metric | Value |
|--------|-------|
| LUT | <!-- TODO --> |
| FF | <!-- TODO --> |
| BRAM | <!-- TODO --> |
| DSP | <!-- TODO --> |
| Fmax | <!-- TODO --> |
| WNS (setup) | <!-- TODO --> |

---

## Design Notes

**Reflection**
- Defining the register map first made the hardware/software boundary concrete: once `CR/ADDR/TDR/RDR/SR` was fixed, RTL and firmware could be developed against the same contract.
- Keeping a uniform register shape across I²C and SPI simplified the HAL, but a real design would need per-peripheral status bits (arbitration, NACK) that a shared shape doesn't capture — a trade-off worth revisiting.

**Future Improvements**
- Add FIFO buffering in the peripheral IPs to reduce per-byte CPU involvement.
- I²C multi-byte / repeated-start support and NACK handling surfaced in `SR`.
- RTL-level verification (testbench or UVM) of each peripheral against its register spec.

---

## Repository Structure

```
axi-microblaze-soc/
├── rtl/                # Custom AXI4-Lite peripheral RTL (I²C / SPI / UART master)
├── bd/                 # Vivado block design export (design_1) + wrapper
├── fw/                 # Bare-metal firmware (layered)
│   ├── hal/            #   Register-level HAL: I2C, SPI, UART, TMR, GPIO
│   ├── driver/         #   Device drivers: LCD, Button, LED, FND
│   ├── common/         #   delay, interrupt setup
│   ├── ap/StopWatch/   #   Stopwatch application (STOP/RUN/CLEAR FSM)
│   ├── main.c          #   Init + super-loop wiring peripherals together
│   └── lscript.ld      #   MicroBlaze linker script
└── docs/               # Block diagram, waveforms, result captures
```

> Note: the custom peripheral RTL lives in `rtl/`. Package each controller as an
> AXI4-Lite IP in Vivado and connect it to MicroBlaze in the block design under `bd/`.

---

## Tools

- **Language**: Verilog (RTL), Embedded C (firmware)
- **Soft CPU**: Xilinx MicroBlaze
- **Bus**: AXI4-Lite
- **Environment**: Xilinx Vivado (hardware) / Vitis (firmware)
- **Target**: Xilinx Artix-7 (Basys3)