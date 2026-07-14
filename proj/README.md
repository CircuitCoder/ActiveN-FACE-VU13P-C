# ActiveN FACE-VU13P-C project

This directory creates a Vivado 2025.2 project for the generated 64-PU,
two-memory-controller ActiveN system on the FACE-VU13P-C board. The project is
script-generated; generated Vivado state belongs under `build/`.

## Script reference

Run the user-facing scripts with Vivado 2025.2 from this directory:

| Script | Usage |
| --- | --- |
| `tcl/create_project.tcl` | Main entry point. It validates the generated ActiveN configuration, creates the Vivado project and block design under `build/`, generates the top-level wrapper, and adds the RTL, IP, and constraints. It does not launch a build. |
| `tcl/make_flash_image.tcl` | Main entry point after bitstream generation. It combines the FPGA `.bit` file and a raw ActiveN boot binary into one SPIx4 `.mcs` programming image. |
| `tcl/create_bd.tcl` | Internal helper sourced by `create_project.tcl` to construct and validate the block design. Do not normally invoke it directly. |
| `tcl/project_config.tcl` | Shared project, clock, memory, and flash constants sourced by the other scripts. It has no standalone command-line interface. |

## Create the project

The current `generated/system` must describe 64 PUs, two 4-GiB memory
controllers, and `initVec = 0x60000000`. The creation script rejects any other
configuration.

```sh
# Regenerate if the configuration check fails.
nix develop --command bash -c \
  "cd /root/workspace/ActiveN && mill ActiveN.run --system --pu=64 --mc=2"

cd fpga/proj
vivado -mode batch -source tcl/create_project.tcl
vivado build/active_n_vu13p/active_n_vu13p.xpr
```

The script creates the project and block-design wrapper but does not launch
synthesis, implementation, or bitstream generation.

`create_project.tcl` intentionally refuses to overwrite an existing project.
Delete or move `build/active_n_vu13p/` before running it again when a complete
project recreation is intended.

## Hardware integration

- ActiveN, the native-to-AXI bridges, UARTLite, QSPI, and peripheral
  SmartConnect run at 100 MHz from the board's 300-MHz system clock.
- Each 256-bit ActiveN memory AXI interface passes through a 256-to-512-bit
  data-width converter and an asynchronous AXI clock converter before its
  independent 512-bit DDR4 MIG.
- Both MIGs reproduce the reference `MTA8ATF1G64HZ-2G3`, 64-bit,
  one-rank DDR4-2400 SODIMM configuration. Confirm the installed SODIMM part
  before hardware use.
- `constraints/ddr4_c0.xdc` and `constraints/ddr4_c1.xdc` are local copies of
  the channel pin constraints from the archived `vu13p_c_ddr` reference
  project, so project creation does not depend on copying `fpga/board/`.
- UARTLite is configured for 115200 baud, eight data bits, no parity, and one
  stop bit.
- AXI Quad SPI uses Micron mode, 32-bit flash addresses, XIP, and the internal
  UltraScale+ STARTUPE3 path to the 128-MiB configuration flash.

The CPU-visible and internal AXI maps are:

| CPU address | Peripheral AXI address | Function |
| --- | --- | --- |
| `0x40000000-0x4000ffff` | `0x10000000-0x1000ffff` | AXI UARTLite |
| `0x40010000-0x4001ffff` | `0x10010000-0x1001ffff` | AXI Quad SPI control |
| `0x60000000-0x60ffffff` | `0x07000000-0x07ffffff` | QSPI software XIP window |

The architectural peripheral encoder removes `0x40000000` before the request
reaches the custom bridge. The bridge then remaps MMIO into the SmartConnect
address space and translates the boot window to the physical flash offset.

## Reset order

BTN2 drives active-low `sys_rst_n`. It resets the 100-MHz clock generator and
both MIGs. The 100-MHz reset controller remains asserted until that clock is
locked and both DDR channels complete calibration. Interconnect resets release
first, peripheral resets release next, and the active-high ActiveN reset uses
the later `mb_reset` output.

Each MIG UI clock has a separate reset controller. Its AXI interconnect reset
is released after calibration, followed by the MIG AXI peripheral reset.

## Debug probes

Debug nets are marked individually (no packed bit-vectors) rather than wired
into a hand-instantiated ILA. The native request/response fields and the AXI
channel signals are tagged with `(* mark_debug = "true" *)` in
`rtl/active_n_compute.sv`; the eight reset/status nets are tagged at their
block-design sources with `HDL_ATTRIBUTE.DEBUG` in `tcl/create_bd.tcl`. The ILA
is inserted after synthesis with **Open Synthesized Design -> Tools -> Set Up
Debug**, which auto-discovers the marked nets. Recommended ILA settings: sample
depth **2048**, **Advanced trigger** enabled, and **Capture control** enabled.
The debug clock is the 100-MHz `clock`.

Marked signal groups, each net a separately named probe:

| Group | Signals |
| --- | --- |
| DDR0/DDR1/peripheral native request | `mem{0,1}/periph_req_{ready,valid,id,addr,wdata,wbe,size,write}` |
| DDR0/DDR1/peripheral native response | `mem{0,1}/periph_resp_{valid,id,rdata}` |
| Bridge error | `mem{0,1}/periph_bridge_error` |
| DDR0/DDR1 256-bit AXI4 | every `m_axi_ddr{0,1}_*` AW/W/B/AR/R channel signal |
| Peripheral 32-bit AXI4 | every `m_axi_periph_*` AW/W/B/AR/R channel signal |
| Reset/status (marked in `create_bd.tcl`) | `reset_inverter/Res`, `clk_wiz_0/locked`, `ddr4_{0,1}/c0_init_calib_complete`, `rst_system_100m/interconnect_aresetn`, `rst_system_100m/mb_reset`, `rst_ddr4_{0,1}/peripheral_aresetn` |

The eight reset/status nets, in the former `reset_debug` bit order 0..7: board
reset active-high (`reset_inverter/Res`), 100-MHz clock locked
(`clk_wiz_0/locked`), DDR0 calibrated, DDR1 calibrated
(`ddr4_{0,1}/c0_init_calib_complete`), 100-MHz interconnect reset released
(`rst_system_100m/interconnect_aresetn`), ActiveN reset
(`rst_system_100m/mb_reset`), DDR0 AXI reset released, and DDR1 AXI reset
released (`rst_ddr4_{0,1}/peripheral_aresetn`). Vivado derives each probe name
from its block-design net, so they appear under those source names in Set Up
Debug.

## Build and QSPI programming image

Bitstream compression is enabled. The first 112 MiB of the flash is reserved
for the FPGA configuration image, and the final 16 MiB is the ActiveN software
window.

Open `build/active_n_vu13p/active_n_vu13p.xpr` in Vivado and run **Generate
Bitstream**. The expected default output is:

```text
build/active_n_vu13p/active_n_vu13p.runs/impl_1/active_n_bd_wrapper.bit
```

Prepare the boot input as a raw binary, not an ELF file. Its first byte must be
the instruction linked for the ActiveN reset address `0x60000000`; the flash
bridge maps that address to physical QSPI offset `0x07000000`.

After generating the bitstream, combine it with the boot binary:

```sh
cd fpga/proj
vivado -mode batch -source tcl/make_flash_image.tcl -tclargs \
  build/active_n_vu13p/active_n_vu13p.runs/impl_1/active_n_bd_wrapper.bit \
  path/to/active_n.bin \
  active_n_flash.mcs
```

The three arguments are the input bitstream, input raw boot binary, and output
MCS file. The helper places the bitstream at flash offset zero and the boot
binary at `0x07000000`. It rejects a bitstream that reaches the software
partition, a boot binary larger than 16 MiB, or any layout exceeding the
128-MiB flash.

In Hardware Manager, select configuration-memory part
`mt25qu01g-spi-x1_x2_x4` when programming the resulting MCS file.
