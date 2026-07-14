# ActiveN FACE-VU13P-C integration

This repository contains the scripts and source codes required to integrate [ActiveN](https://github.com/CRAFT-THU/ActiveN) on a FACE-VU13P-C board.

## Usage

This repository targets a 64 PU + 2 MC configuration. Clone this repo **inside the ActiveN** repo as `<ActiveN>/fpga`, then:
1. Elaborate a 64 PU + 2 MC configuration. You can increase / decrease the number of PU count.
2. `cd fpga/proj && vivado.bat -mode batch -source tcl/create_project.tcl`, which will generate a Vivado project at `<ActiveN>/fpga/proj/build`.
3. Open the project in Vivado, synthesize, (optionally create debug cores), implement, and write bitstream.
4. Run `tcl/make_flash_image.tcl -tclargs <bitstream> <bootrom/bootrom.bin> <output.mcs>` to create the flash image.
