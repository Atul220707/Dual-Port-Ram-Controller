# Industrial True Dual-Port RAM Controller

A parameterized, synthesizable **True Dual-Port RAM Controller** implemented in **Verilog HDL** with real-time collision detection, round-robin write–write arbitration, write-priority read–write handling, and a self-checking verification testbench.

Designed as part of the **Digital Design / RTL Design** course project at **IIT Guwahati** (Department of Electronics and Electrical Engineering, Group 22) and targeted at the **Avnet ZedBoard** (`xc7z020clg484-1` / Xilinx Zynq-7000 SoC) in Vivado.

---

## Architecture Overview

![RTL Architecture Block Diagram](docs/architecture_block_diagram.png)

The top-level module (`dual_port_ram_controller_top` in `rtl/industrial_ram_top.v`) integrates a modular hierarchy under a single clock domain:

| Module | File | Description |
| :--- | :--- | :--- |
| **Top-Level Wrapper** | `rtl/industrial_ram_top.v` | Instantiates and connects both port interfaces, collision detector, arbiter, memory controllers, and the RAM array (`DATA_WIDTH = 32`, `DEPTH = 16`, `ADDR_WIDTH = 4`). |
| **Port Interface (×2)** | `rtl/port_interface.v` | Latches incoming `valid`, `we`, `addr`, and `din` requests from Port A and Port B and holds them stable until `ready` is asserted. |
| **Collision Detector** | `rtl/collision_detector.v` | Combinationally compares valid Port A and Port B requests to raise `w_w_collision_flag` (write–write) or `r_w_collision_flag` (read–write / write–read) on matching addresses. |
| **Collision Arbiter** | `rtl/collision_arbiter.v` | Issues `ready_a` / `ready_b` grants: allows parallel access when non-colliding, alternates priority via a `favour` register on write–write collisions, and grants write priority on read–write collisions. |
| **Memory Controller (×2)** | `rtl/memory_controller.v` | Drives `ram_we`, `ram_addr`, and `ram_din` for granted requests, tracks `busy`/`done` status, and registers `dout` on read completion. |
| **True Dual-Port RAM** | `rtl/true_dual_port_ram.v` | Synchronous parameterized memory array (`mem[0:DEPTH-1]`) supporting independent read/write operations on Port A and Port B. |

---

## Collision Arbitration Logic

![Collision Arbitration Logic Flowchart](docs/collision_arbitration_flow.png)

1. **No Collision (`addr_a != addr_b` or Read–Read on same address):** Both Port A and Port B are granted in parallel with zero arbitration overhead.
2. **Write–Write Collision (`we_a && we_b && addr_a == addr_b`):** A 1-bit `favour` register toggles on every write–write conflict (`favour <= ~favour`), providing fair two-state **round-robin** arbitration (`A ↔ B`) to prevent starvation.
3. **Read–Write / Write–Read Collision (`we_a != we_b && addr_a == addr_b`):** Write priority is granted to maintain data consistency.

---

## Verification & Simulation Results

The self-checking testbench (`tb/industrial_ram_top_tb.v`) validates:
- Normal Port A and Port B read/write operations
- Simultaneous non-colliding accesses
- Write–write collisions with round-robin fairness toggling
- Read–write and write–read collisions with write priority
- Concurrent read–read accesses to the same address

**Result:** `26 passed, 0 failed` checks.

---

## FPGA Implementation Summary (Vivado)

Targeted Device: **Avnet ZedBoard** — Xilinx Zynq-7000 SoC (`xc7z020clg484-1`)

| Metric | Value |
| :--- | :--- |
| **Data Width** | 32 bits |
| **Memory Depth** | 16 words |
| **Address Width** | 4 bits |
| **Slice LUTs** | 844 / 53,200 (1.59%) |
| **Slice Registers** | 793 / 106,400 (0.75%) |
| **F7 Muxes** | 128 / 26,600 (0.48%) |
| **F8 Muxes** | 64 / 13,300 (0.48%) |
| **Bonded IOBs** | 145 / 200 (72.50%) |
| **BUFGCTRL** | 1 / 32 (3.13%) |
| **Total On-Chip Power** | 0.128 W (Dynamic: 0.024 W, Static: 0.105 W) |
| **WNS / WHS / WPWS** | 1.506 ns / 0.146 ns / 4.500 ns *(unconstrained analysis)* |

> **Note:** `constraints/master.xdc` is the base ZedBoard master constraints template; no explicit clock constraint (`create_clock`) or pin mapping for the 145 top-level I/O ports was applied during standalone implementation.

---

## Repository Structure

```text
Dual Port Ram Controller/
├── constraints/
│   └── master.xdc                 # ZedBoard master XDC constraints template
├── docs/                          # README diagrams
│   ├── architecture_block_diagram.png
│   └── collision_arbitration_flow.png
├── Report/
│   └── Report.pdf                 # Full project report with waveforms & Vivado results
├── rtl/
│   ├── collision_arbiter.v        # Round-robin & write-priority arbiter
│   ├── collision_detector.v       # Combinational WW/RW collision detector
│   ├── industrial_ram_top.v       # Top-level module (dual_port_ram_controller_top)
│   ├── memory_controller.v        # Per-port memory controller
│   ├── port_interface.v           # Per-port request handshake interface
│   └── true_dual_port_ram.v       # Parameterized synchronous true dual-port RAM
└── tb/
    └── industrial_ram_top_tb.v    # Self-checking behavioral testbench
