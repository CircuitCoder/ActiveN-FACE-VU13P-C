# FACE-VU13P-C Board Reference

This document is the repository's first-stop summary for the FPGA board used by
ActiveN. It consolidates the board user manual, schematic, factory test manual,
and the archived Vivado reference projects under `board/`.

It is not a replacement for the schematic or constraints. For a new design:

1. Use the schematic for electrical connectivity, power rails, and component
   population.
2. Use the reference-project XDC files for known-working VU13P pin mappings and
   I/O standards.
3. Use the user manual for interface capabilities and connector descriptions.
4. Use the test manual for the intended board bring-up procedure.
5. Resolve contradictions against the physical board and ask the user before
   making assumptions.

## Source material

- User manual:
  [`board/documents/UM-FACE-VU13P-C-V1.0.pdf`](board/documents/UM-FACE-VU13P-C-V1.0.pdf),
  V1.0, dated 2022-10-09.
- Factory test manual:
  [`board/documents/FACE-VUP-13C测试手册-v1.0.pdf`](board/documents/FACE-VUP-13C测试手册-v1.0.pdf),
  V1.0, dated 2023-01-05.
- Schematic:
  [`board/schematics/xcvu13p_c_v10_1010.pdf`](board/schematics/xcvu13p_c_v10_1010.pdf),
  24 sheets, dated 2022-10-10.
- Vivado projects:
  [`board/examples/`](board/examples/).

The user manual consistently calls the board `FACE-VU13P-C`. The test manual
uses `FACE-VUP-13C`, and one paragraph in the user manual says
`FACE-VUP-13B`. Treat these as documentation naming errors unless the physical
board marking indicates otherwise.

## Board at a glance

| Item | Board implementation |
| --- | --- |
| FPGA | Xilinx Virtex UltraScale+ `XCVU13P-2FHGB2104I` |
| Documented compatible device | `XCVU9P-2FLGB2104I` |
| Vivado project part | `xcvu13p-fhgb2104-2-i` |
| Main memory | Two independent 260-pin, 64-bit DDR4 SODIMM channels |
| Default memory population | Two 16 GB DDR4-2400 SODIMMs |
| Configuration | USB-JTAG or 1 Gb QSPI Flash; Flash boot is the default |
| Debug serial | USB-UART through the same Type-A USB connector as JTAG |
| Optical/network cages | Four QSFP28 and four SFP+ |
| Cabled x4 interfaces | Seven SFF-8654 connectors: six GT and one GPIO |
| Mezzanine expansion | Two FMC+ HPC connectors |
| User controls | Eight DIP switches, eight active-low LEDs, reset button |
| Input power | External 12 V at J9, controlled by J10 |
| Operating temperature | 0 to 45 degrees C |
| Storage temperature | -25 to 60 degrees C |

The test manual specifies a 12 V, 10 A supply for board validation.

### VU13P resources stated by the board manual

| Resource | Count |
| --- | ---: |
| System logic cells | 3,780,000 |
| Flip-flops | 3,456,000 |
| Block RAM | 94.5 Mb |
| DSP slices | 12,288 |
| GTY transceivers | 128, up to 32.75 Gb/s |
| User I/O | 832 |

Use the Xilinx device data sheet, not this summary, for implementation limits
and timing closure.

## Power, configuration, and management

- Connect the external 12 V supply to J9. J10 controls main-board power, and
  D12 indicates that the 12 V input is valid.
- J2 is a USB Type-A debug connector implemented with an FT2232H-class bridge.
  It provides both JTAG and UART. The factory procedure uses a Type-A-to-Type-A
  cable.
- The FPGA can be configured directly over JTAG or boot from the onboard Micron
  `MT25QU01GBBB8ESF-0SIT` QSPI NOR device.
- The QSPI device is 1 Gb, or 128 MB, and the default boot mode is Master SPI
  x4. The factory Vivado flow selects `mt25qu01g-spi-x1_x2_x4`.
- The schematic includes three 12 V fan connections and a `FAN_PWM` control.
- A `TCA9548APWR` I2C mux fans management I2C out to the pluggable optical
  interfaces. FMC management I2C and Si5345 control also reach the FPGA.

Do not assume that USB powers the board; J9 remains the main power input.

## Clocking

### Fixed board clocks

| Function | Frequency | Source | FPGA pins or bank |
| --- | ---: | --- | --- |
| DDR4 channel 0 reference | 300 MHz | Y8 | AV23/AW23 |
| DDR4 channel 1 reference | 300 MHz | Y9 | H19/H18 |
| General system clock | 300 MHz | Y12 | AW14/AW13, bank 67 |
| SFP+ reference | 156.25 MHz | Y2 | GT bank 233 |
| QSFP28-0 reference | 156.25 MHz | Y3 | GT bank 226 |
| QSFP28-2 reference | 156.25 MHz | Y5 | GT bank 230 |
| SFF0 reference/output | 100 MHz | U21 | GT bank 133 |
| SFF1 reference/output | 100 MHz | U23 | GT bank 232 |
| SFF2 reference/output | 100 MHz | U22 | GT bank 224 |
| SFF4 reference/output | 100 MHz | U24 | GT bank 228 |

The manual shows 156.25 MHz oscillator positions Y4 and Y6 for QSFP28 banks 227
and 231, but marks them as normally unpopulated. Those banks can instead use
programmable Si5345 outputs.

### Si5345 programmable clock

The onboard `Si5345A-D-GM` receives a 25 MHz reference and exposes ten
programmable differential outputs. The FPGA configures it over I2C.

| Si5345 outputs | Destination |
| --- | --- |
| OUT0, OUT1 | FMC0 GT banks 124 and 126 |
| OUT2, OUT3 | FMC1 GT banks 128 and 130 |
| OUT4, OUT5 | QSFP28 banks 227 and 231 |
| OUT6, OUT7 | SFF0/SFF1 banks 133 and 232 |
| OUT8, OUT9 | SFF3/SFF5 banks 225 and 229 |

The `vu13p_c_si5345` factory test programs all ten outputs to 156.25 MHz and
uses VIO/frequency-measurement logic to check them. Do not treat that frequency
as a board-wide requirement; it is the test configuration.

## DDR4 memory

The board has two independent 260-pin SODIMM sockets:

| Channel | Width | FPGA banks | Reference clock |
| --- | ---: | --- | --- |
| DDR4-0 | 64 DQ, eight DQS/DM groups | 64, 65, 66 | 300 MHz on AV23/AW23 |
| DDR4-1 | 64 DQ, eight DQS/DM groups | 72, 73, 74 | 300 MHz on H19/H18 |

Together the channels expose 128 data bits, but they are separate memory
controllers rather than one ganged 128-bit controller.

The archived `vu13p_c_ddr` design:

- Instantiates two copies of the same DDR4 MIG block design.
- Configures each MIG for a 64-bit, one-rank SODIMM with 8 Gb components.
- Selects Micron part `MTA8ATF1G64HZ-2G3`.
- Uses an 833 ps memory clock period, corresponding to DDR4-2400 operation.
- Exposes a 512-bit AXI data interface with a 33-bit address.
- Tests addresses through `0x1ffffffff`, an 8 GiB range per controller.
- Provides separate VIO controls and ILA error observation for both channels.

There is an important population mismatch: the board manual says the default
modules are two 16 GB DDR4-2400 SODIMMs, while the reference MIG and traversal
range target an 8 GB module per channel. Regenerate and revalidate the MIG for
the exact installed SODIMM rather than assuming the archived IP matches it.

The manual says the controller supports `2400MB/s`. The 833 ps MIG setting and
the stated DDR4-2400 modules indicate that this almost certainly means
2400 MT/s, not an aggregate bandwidth of 2400 MB/s.

Relevant implementation files include:

- `board/examples/vu13p_c_ddr/vu13p_c_ddr.srcs/sources_1/new/ddr_top.v`
- `board/examples/vu13p_c_ddr/vu13p_c_ddr.srcs/constrs_1/new/ddr4_c0.xdc`
- `board/examples/vu13p_c_ddr/vu13p_c_ddr.srcs/constrs_1/imports/new/ddr4_c1.xdc`
- `board/examples/vu13p_c_ddr/vu13p_c_ddr.srcs/sources_1/bd/axi_design/`

## High-speed interfaces

### QSFP28 and SFP+

| Connector group | Lanes | GT banks | Clocking |
| --- | ---: | --- | --- |
| QSFP28-0 | x4 | 226 | Fixed 156.25 MHz |
| QSFP28-1 | x4 | 227 | Si5345 or optional fixed oscillator |
| QSFP28-2 | x4 | 230 | Fixed 156.25 MHz |
| QSFP28-3 | x4 | 231 | Si5345 or optional fixed oscillator |
| Four-port SFP+ cage | 4 x1 | 233 | Fixed 156.25 MHz |

Each QSFP28 and SFP+ module has low-speed management signals connected through
the board I2C infrastructure.

### SFF-8654

There are seven physical SFF-8654 x4 connectors. The first six carry GT lanes;
the seventh is general-purpose I/O.

| Connector | Function | FPGA bank | Notes |
| --- | --- | ---: | --- |
| SFF0 | x4 GT | 133 | Documented as master-capable |
| SFF1 | x4 GT | 232 | Documented as master-capable |
| SFF2 | x4 GT | 224 | Master-capable; can pair with SFF3 as x8 |
| SFF3 | x4 GT | 225 | Slave-capable; can pair with SFF2 as x8 |
| SFF4 | x4 GT | 228 | Master-capable; can pair with SFF5 as x8 |
| SFF5 | x4 GT | 229 | Slave-capable; can pair with SFF4 as x8 |
| SFF6 | General 1.8 V I/O | SelectIO | No GT lanes |

The manual's short feature list says `SFF8654 x6`, while the detailed section
says seven connectors. The consistent interpretation is six GT connectors plus
one general-purpose I/O connector.

### PCIe reference design

The manuals and schematic do not show a conventional PCIe card-edge connector.
The `vu13p_c_pcie_ep` design implements three independent XDMA endpoints over
SFF-8654 cabling:

| XDMA block | PCIe capability | GT bank | Physical connector |
| --- | --- | ---: | --- |
| X0Y1 | Gen3 x4, 8.0 GT/s | 225 | SFF3 |
| X0Y2 | Gen3 x4, 8.0 GT/s | 229 | SFF5 |
| X0Y3 | Gen3 x4, 8.0 GT/s | 232 | SFF1 |

Each endpoint uses its own 100 MHz reference and reset input. Treat this as
cabled PCIe over the SFF-8654 connectors, not as evidence of an onboard PCIe
edge connector.

## FMC+ expansion

The board has two FMC+ HPC connectors.

| Connector | SelectIO banks | GT banks |
| --- | --- | --- |
| FMC0, U9 | 61, 62, 63 | 124, 125, 126, 127 |
| FMC1, U10 | 69, 70, 71 | 128, 129, 130, 131 |

Each connector provides:

- 58 LVDS pairs.
- 16 GT lanes.
- Four GBTCLK differential inputs.
- Four module-to-carrier or bidirectional clock pairs.
- Two Si5345 differential clock outputs.
- Management I2C.
- 12 V, adjustable 1.8 V, and 3.3 V supplies. The manual rates the 1.8 V and
  3.3 V rails at 3 A each.

Check the FMC card's VADJ and bank-voltage requirements before enabling any
SelectIO design.

## User and low-speed I/O

- Eight DIP switches connect to FPGA bank 64 at 1.2 V. In the reference XDC
  they are FPGA inputs using `LVCMOS12`.
- Eight LEDs connect to bank 68 at 1.8 V. The reference design treats them as
  active-low.
- BTN2 drives active-low `SYS_RST_N` on pin BB7 in bank 68.
- The `vu13p_c_io` example implements `led = ~sw`, loops UART receive to
  transmit, and exposes SFF low-speed I/O through VIO.
- In the example XDC, FPGA input `uart_rxd` is on BF12 and FPGA output
  `uart_txd` is on BD9. The manual labels the FTDI-facing TX/RX nets from the
  opposite viewpoint, so verify direction at the top-level port rather than
  relying on the signal name alone.

The manual's switch pin table labels the switch direction as output. The
schematic and example RTL show that the switches are inputs to the FPGA.

## Archived Vivado projects

All nine top-level projects target `xcvu13p-fhgb2104-2-i` and were archived
from Vivado 2018.3, generally with the AR71898/AR71948 patch identifier.

| Project | Purpose |
| --- | --- |
| `vu13p_c_io` | JTAG/UART, switches, LEDs, reset, system clock, SFF low-speed I/O, and Flash bring-up |
| `vu13p_c_ddr` | Dual DDR4 MIG controllers with full-range write/read comparison |
| `vu13p_c_si5345` | Programs and measures all ten Si5345 outputs |
| `vu13p_c_pcie_ep` | Three independent Gen3 x4 XDMA endpoints over SFF1/SFF3/SFF5 |
| `vu13p_c_ibert_10g_ex` | Broad board-level GT validation at 10 Gb/s-class rates |
| `vu13p_c_ibert_25g_ex` | Broad board-level GT validation at 25 Gb/s-class rates |
| `vu13p_c_ibert_fmc_25g_ex` | FMC GT subset at 25 Gb/s-class rates |
| `vu13p_c_ibert_qsfp_25g_ex` | QSFP28 GT subset at 25 Gb/s-class rates |
| `vu13p_c_ibert_sff8654_25g_ex` | SFF-8654 GT subset at 25 Gb/s-class rates |

The archives include generated IP, implementation runs, bitstreams, and debug
probe files. The IO project also includes a prebuilt MCS image. They are useful
as pin, clock, and IP references, but they are not clean portable projects:

- Several imported source paths still point to the vendor's Windows
  workspaces.
- Opening them in a newer Vivado release may trigger broad IP and project
  upgrades.
- Generated run products should not be mistaken for source of truth.
- A new ActiveN FPGA project should reuse the relevant constraints and proven
  configuration deliberately rather than modifying every archived project.

## Factory bring-up flow

### Basic peripherals and Flash

1. Connect a 12 V, 10 A supply to J9 and the Type-A USB cable to J2, then turn
   on J10.
2. Open `vu13p_c_io` in Vivado 2018.3 and use Hardware Manager Auto Connect.
3. Test JTAG, the UART loopback, switches, and LEDs.
4. For Flash boot, add `mt25qu01g-spi-x1_x2_x4`, program the supplied MCS image,
   and power-cycle the board.
5. The factory UART procedure uses the higher-numbered of the two enumerated
   COM ports and demonstrates 115200 baud, although the RTL loopback itself is
   baud-agnostic.

### Si5345

1. Program the `vu13p_c_si5345` bitstream.
2. Assert the VIO `oper_en` control.
3. Check PLL status and the measured output frequencies in VIO.

### DDR4

1. Program the `vu13p_c_ddr` bitstream.
2. Set each channel's VIO `oper_mode` to `03`.
3. Pulse `oper_start` for each controller.
4. Confirm that the corresponding ILA `error` signal remains low.

This traversal can be long because the factory design covers the configured
memory range.

### GT/IBERT

The factory test uses external FMC loopback hardware plus SFF-8654, SFP, and
QSFP cabling. The specialized RJIBI FMC-FPC card and some cables are explicitly
described as factory equipment not supplied to customers. Load the appropriate
10G or 25G IBERT image and use Vivado Serial I/O Analyzer to inspect link and
error status.

## Integration caveats

- The board documentation contains naming, direction, connector-count, and
  signal-label errors. Prefer the schematic and a tested XDC when they disagree
  with prose.
- The examples target the VU13P package and banks. The documented VU9P
  compatibility does not make the VU13P project files drop-in compatible.
- Check the actual SODIMM part before generating MIG.
- Check every VCCO/VADJ requirement before reusing SelectIO constraints.
- Do not infer a PCIe edge connection from the XDMA example; its links are on
  SFF-8654 connectors.
- Preserve differential clock and GT reference-clock placement when extracting
  constraints.
- Avoid upgrading all archived IP merely to inspect a project. Copy only the
  necessary source and constraints into a controlled project when possible.
