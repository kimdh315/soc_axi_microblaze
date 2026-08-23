# AXI-Based MicroBlaze SoC — Custom I2C / SPI / UART Peripherals

> A MicroBlaze SoC on Basys3 built around custom AXI4-Lite peripheral IPs (I2C, SPI, UART master). The peripherals are designed in RTL, integrated over an AXI interconnect, and driven by a layered bare-metal firmware stack that runs a stopwatch application on an I2C LCD.

---

## Overview

This project implements its own I2C, SPI, and UART master controllers in RTL and exposes each through an AXI4-Lite register interface. The controllers are attached to a MicroBlaze soft processor over an AXI interconnect, and a layered bare-metal firmware stack (register HAL -> device drivers -> application) drives them. The end application is an interrupt-driven stopwatch that displays elapsed time on a 16×2 I2C LCD and communicates over UART and SPI. The goal was to build a full hardware/software path - from custom bus-attached RTL up to application firmware - and understand how a register map becomes a driver API.

---

## Features / Specifications

| Item | Spec |
|------|------|
| Soft processor | Xilinx MicroBlaze |
| Bus | AXI4-Lite interconnect |
| Custom peripherals | I2C master, SPI master, UART, Timer, GPIO (register-mapped IP) |
| System clock | 100 MHz (10 ns) |
| Interrupts | Timer, UART, SPI, I2C via AXI INTC |
| Application | Interrupt-driven stopwatch on 16×2 I²C LCD |
| Target | Xilinx Artix-7 (Basys3) |

---

## Architecture

<p align="center">
  <img src="docs/block_diagram.png" width="700"/>
  <br/>
  <em>Figure 1. Total Block Diagram</em>
</p>

The MicroBlaze connects to the custom peripherals through an AXI4-Lite interconnect. Each peripheral is a register-mapped slave with its own address space; an AXI INTC aggregates their interrupt lines back to the processor.

| Block | Role |
|-------|------|
| MicroBlaze | Soft CPU running the bare-metal firmware |
| AXI Interconnect | Routes AXI4-Lite transactions to each peripheral |
| Timer IP | Operate in exact timing with interrupt |
| I2C Master IP | Custom controller driving the 16×2 LCD |
| SPI Master IP | Custom controller for SPI transfers |
| UART IP | Loopback structure to check communication |
| AXI Interrupt Controller | Interrupt controller aggregating Timer/UART/SPI/I2C IRQs |
| LMB BRAM | Instruction / Data memory for MicroBlaze |

---

## Design Details

### Custom Peripheral Register Map

Each controller is exposed to software as a small, uniform register block, which keeps the driver layer consistent across peripherals.

#### 1. GPIO

| Register | Role |
|----------|------|
| `CR`  | Control - each pin's input/output direction |
| `ODR` | Each pin's output data |
| `IDR` | Each pin's input data |

#### 2. Timer

| Register | Role |
|----------|------|
| `TIM_CR`  | Control - interrupt enable, timer enable |
| `TIM_PSC` | Set PreScaler Counter value |
| `TIM_ARR` | Set Auto Reload Register value |
| `TIM_CNT` | Current timer count value |

#### 3. UART / SPI

| Register | Role |
|----------|------|
| `CR`  | Control - interrupt enable, protocol-specific initial configuration (UART, SPI) |
| `TDR` | Transmit data |
| `RDR` | Receive data |
| `SR`  | Status - busy, RX-available flag |

#### 4. I2C

| Register | Role |
|----------|------|
| `CR`  | Control — enable, interrupt enable, mode, start |
| `ADDR`| Target address (I2C slave address / direction bit) |
| `TDR` | Transmit data |
| `RDR` | Receive data |
| `SR`  | Status — busy, done, RX-available flag |

This register map controls the I2C transaction module, not the I2C master module. A direct master control would  require polling, so the transaction module was added to handle it instead.  
A transfer is issued by writing address and data, setting the transfer length, then asserting start in `CR`; completion is polled or signalled through `SR` and the interrupt line. 

### Layered Firmware

<p align="center">
     <img src="docs/firmware_layer.png" width=700/>
     <br>
     <em>Figure 2. Firmware Layer</em>
</p>

The firmware is split into three layers so that hardware detail stays isolated from application logic.

- **HAL** (`fw/hal/`) — thin register-access wrappers over each peripheral (`I2C`, `SPI`, `UART`, `TMR`, `GPIO`). Structs mirror the register map (e.g. `I2C_TypeDef { CR, ADDR, TDR, RDR, SR }`) so accesses are direct and typed.
- **Drivers** (`fw/driver/`) — board-level devices built on the HAL: `LCD` (over I²C), `Button`, `LED`, `FND`.
- **Application** (`fw/ap/`) — the `StopWatch` state machine (STOP / RUN / CLEAR) that ties timing, display, and input together.

`main.c` wires it up: Timer0 generates a 1 ms tick via interrupt, buttons drive state transitions, and the LCD is refreshed on a 100 ms cadence.

### Interrupt-Driven Timing

The stopwatch base tick comes from a hardware timer interrupt (prescaler/auto-reload configured in `main`), not a busy-wait, so the CPU stays free for UART/SPI/I2C event handling. A shared interrupt setup routes all peripheral IRQs through the AXI Interrupt Controller.

---

## Results

| Metric | Value |
|--------|-------|
| LUT | 2541 |
| LUTRAM | 170 |
| FF | 2984 |
| BRAM | 32 |
| IO | 44 |
| BUFG | 4 |
| MMCM | 1 |
| Fmax | 12.19MHz |
| WNS (setup) | 1.799ns |
| WNS (hold) | 0.032ns |

---

## Design Notes

**Reflection**
- Defining the register map first made the hardware/software boundary concrete. once register map was fixed, RTL and firmware could be developed against the same contract.

**Future Improvements**
- Add FIFO buffering in the peripheral IPs to reduce per-byte CPU involvement.
- I2C NACK handling surfaced in `SR`.

---

## Repository Structure

```
soc_axi_microblaze/
├── rtl/                    # Hand-written reference RTL for each peripheral
│   ├── gpio.v
│   ├── i2c_master.v
│   ├── i2c_transaction.v
│   ├── spi_master.v
│   ├── timer.v
│   └── uart.v
├── ip_repo/                 # Pre-packaged AXI4-Lite IPs consumed by the block design
│   ├── gpio_1.0/
│   ├── i2c_master_1.0/
│   ├── spi_master_1.0/
│   ├── timer_1.0/
│   └── uart_1.0/            #   each: component.xml, hdl/, drivers/, xgui/, bd/, example_designs/
├── bd/
│   ├── design_1.tcl         # Block design exported with write_bd_tcl
│   └── design_1_wrapper.v   # HDL top-level wrapper (committed, not regenerated via make_wrapper)
├── xdc/
│   └── Basys-3-Master.xdc   # Basys3 pin / clock constraints
├── fw/                      # Bare-metal firmware (layered)
│   ├── hal/                 #   Register-level HAL: I2C, SPI, UART, TMR, GPIO
│   ├── driver/              #   Device drivers: LCD, Button, LED, FND
│   ├── common/               #   delay, interrupt setup
│   ├── ap/StopWatch/         #   Stopwatch application (STOP/RUN/CLEAR FSM)
│   ├── main.c                #   Init + super-loop wiring peripherals together
│   └── lscript.ld            #   MicroBlaze linker script
├── docs/                     # Block diagram, waveforms, result captures
└── build.tcl                 # Regenerates the Vivado project from the sources above
```

---

## Build & Usage

### 1. Hardware — regenerate the Vivado project

**Requirements:** Vivado 2020.2 (`bd/design_1.tcl` is version-pinned to the tool that exported it).

```tcl
# From the Vivado Tcl Shell (or the Tcl Console inside the Vivado GUI)
cd <repo>/soc_axi_microblaze
source build.tcl
```

`build.tcl` rebuilds everything under the git-ignored `vivado_prj/`:
1. registers `ip_repo/` so the block design can resolve the custom GPIO / I2C / SPI / Timer / UART IPs
2. adds the `xdc/` constraints
3. rebuilds the `design_1` block design from `bd/design_1.tcl`
4. adds the committed `bd/design_1_wrapper.v` and sets it as the top module

Once it finishes, open `vivado_prj/soc.xpr` and run synthesis → implementation → **Generate Bitstream** as usual.

### 2. Export the hardware platform for firmware

After a successful bitstream build, in Vivado:
`File → Export → Export Hardware` (include bitstream) to produce an `.xsa`.

### 3. Firmware — build with Vitis

1. Create a Vitis workspace, import the exported `.xsa` as a platform, then create a standalone Domain and an Application project on top of it.
2. Replace the generated `src/` with the sources under `fw/` (`hal/`, `driver/`, `common/`, `ap/`, `main.c`), and swap the auto-generated linker script for `fw/lscript.ld`.
3. Build the application, then **Program Device** and run/launch a debug session to flash it onto the Basys3.

### 4. Bring-up check

- **UART**: connect over the USB-UART bridge; `uart_0`'s loopback path can be used to sanity-check the link.
- **I2C**: a 16×2 character LCD on the `sda`/`scl` pins is required to see the stopwatch output.
- **Buttons / LEDs / FND**: wired through the four `GPIOA`–`GPIOD` ports per `xdc/Basys-3-Master.xdc`.

---

## Tools

- **Language**: Verilog (RTL), Embedded C (firmware)
- **Soft CPU**: Xilinx MicroBlaze
- **Bus**: AXI4-Lite
- **Environment**: Xilinx Vivado (hardware) / Vitis (firmware)
- **Target**: Xilinx Artix-7 (Basys3)