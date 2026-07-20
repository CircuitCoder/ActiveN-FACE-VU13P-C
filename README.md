# ActiveN FACE-VU13P-C integration

This repository contains the scripts and source codes required to integrate [ActiveN](https://github.com/CRAFT-THU/ActiveN) on a FACE-VU13P-C board.

## Usage

This repository targets a 2 MC configuration. Clone this repo **inside the ActiveN** repo as `<ActiveN>/fpga`, then:
1. Elaborate a 2 MC configuration with any number of PUs. You can increase / decrease the number of PU count.
2. `cd fpga/proj && vivado.bat -mode batch -source tcl/create_project.tcl`, which will generate a Vivado project at `<ActiveN>/fpga/proj/build`.
3. Open the project in Vivado, synthesize, (optionally create debug cores), implement, and write bitstream.
4. Run `tcl/make_flash_image.tcl -tclargs <bitstream> <bootrom/bootrom.bin> <output.mcs>` to create the flash image.

## Recommended configuration

We recommend using a 32 PU configuration, which should easily reaches 100MHz frequency.

VU13P can accomodate a 64 PU configuration system, but there is a high chance that routing will fail due to high congestion. Use 50MHz frequency, enable aggressive exploration during routing and placement will make it easier to produce a valid implementation.
