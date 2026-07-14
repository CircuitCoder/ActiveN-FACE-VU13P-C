`timescale 1ns / 1ps
`default_nettype none

module active_n_compute #(
    parameter [31:0] FLASH_PHYS_OFFSET = 32'h0700_0000,
    parameter [31:0] FLASH_WINDOW_SIZE = 32'h0100_0000
) (
    (* X_INTERFACE_INFO = "xilinx.com:signal:clock:1.0 clock CLK" *)
    (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME clock, ASSOCIATED_BUSIF M_AXI_DDR0:M_AXI_DDR1:M_AXI_PERIPH, ASSOCIATED_RESET reset, FREQ_HZ 100000000" *)
    input  wire         clock,
    (* X_INTERFACE_INFO = "xilinx.com:signal:reset:1.0 reset RST" *)
    (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME reset, POLARITY ACTIVE_HIGH" *)
    input  wire         reset,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWID" *)
    (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME M_AXI_DDR0, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, DATA_WIDTH 256, ADDR_WIDTH 33, ID_WIDTH 8, HAS_BURST 1, MAX_BURST_LENGTH 1, NUM_READ_OUTSTANDING 64, NUM_WRITE_OUTSTANDING 64, SUPPORTS_NARROW_BURST 0" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr0_awid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWADDR" *)
    (* mark_debug = "true" *)
    output wire [32:0]  m_axi_ddr0_awaddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr0_awlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr0_awsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_ddr0_awburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_awlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr0_awcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr0_awprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr0_awqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_awvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 AWREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_awready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 WDATA" *)
    (* mark_debug = "true" *)
    output wire [255:0] m_axi_ddr0_wdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 WSTRB" *)
    (* mark_debug = "true" *)
    output wire [31:0]  m_axi_ddr0_wstrb,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 WLAST" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_wlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 WVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_wvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 WREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_wready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 BID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_ddr0_bid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 BRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_ddr0_bresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 BVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_bvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 BREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_bready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARID" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr0_arid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARADDR" *)
    (* mark_debug = "true" *)
    output wire [32:0]  m_axi_ddr0_araddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr0_arlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr0_arsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_ddr0_arburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_arlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr0_arcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr0_arprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr0_arqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_arvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 ARREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_arready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_ddr0_rid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RDATA" *)
    (* mark_debug = "true" *)
    input  wire [255:0] m_axi_ddr0_rdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_ddr0_rresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RLAST" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_rlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr0_rvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR0 RREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr0_rready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWID" *)
    (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME M_AXI_DDR1, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, DATA_WIDTH 256, ADDR_WIDTH 33, ID_WIDTH 8, HAS_BURST 1, MAX_BURST_LENGTH 1, NUM_READ_OUTSTANDING 64, NUM_WRITE_OUTSTANDING 64, SUPPORTS_NARROW_BURST 0" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr1_awid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWADDR" *)
    (* mark_debug = "true" *)
    output wire [32:0]  m_axi_ddr1_awaddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr1_awlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr1_awsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_ddr1_awburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_awlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr1_awcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr1_awprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr1_awqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_awvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 AWREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_awready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 WDATA" *)
    (* mark_debug = "true" *)
    output wire [255:0] m_axi_ddr1_wdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 WSTRB" *)
    (* mark_debug = "true" *)
    output wire [31:0]  m_axi_ddr1_wstrb,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 WLAST" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_wlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 WVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_wvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 WREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_wready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 BID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_ddr1_bid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 BRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_ddr1_bresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 BVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_bvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 BREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_bready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARID" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr1_arid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARADDR" *)
    (* mark_debug = "true" *)
    output wire [32:0]  m_axi_ddr1_araddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_ddr1_arlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr1_arsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_ddr1_arburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_arlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr1_arcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_ddr1_arprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_ddr1_arqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_arvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 ARREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_arready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_ddr1_rid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RDATA" *)
    (* mark_debug = "true" *)
    input  wire [255:0] m_axi_ddr1_rdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_ddr1_rresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RLAST" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_rlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_ddr1_rvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_DDR1 RREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_ddr1_rready,

    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWID" *)
    (* X_INTERFACE_PARAMETER = "XIL_INTERFACENAME M_AXI_PERIPH, PROTOCOL AXI4, READ_WRITE_MODE READ_WRITE, DATA_WIDTH 32, ADDR_WIDTH 32, ID_WIDTH 8, HAS_BURST 1, MAX_BURST_LENGTH 1, NUM_READ_OUTSTANDING 1, NUM_WRITE_OUTSTANDING 1, SUPPORTS_NARROW_BURST 0" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_periph_awid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWADDR" *)
    (* mark_debug = "true" *)
    output wire [31:0]  m_axi_periph_awaddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_periph_awlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_periph_awsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_periph_awburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_awlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_periph_awcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_periph_awprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_periph_awqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_awvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH AWREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_awready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH WDATA" *)
    (* mark_debug = "true" *)
    output wire [31:0]  m_axi_periph_wdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH WSTRB" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_periph_wstrb,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH WLAST" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_wlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH WVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_wvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH WREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_wready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH BID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_periph_bid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH BRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_periph_bresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH BVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_bvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH BREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_bready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARID" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_periph_arid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARADDR" *)
    (* mark_debug = "true" *)
    output wire [31:0]  m_axi_periph_araddr,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARLEN" *)
    (* mark_debug = "true" *)
    output wire [7:0]   m_axi_periph_arlen,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARSIZE" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_periph_arsize,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARBURST" *)
    (* mark_debug = "true" *)
    output wire [1:0]   m_axi_periph_arburst,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARLOCK" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_arlock,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARCACHE" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_periph_arcache,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARPROT" *)
    (* mark_debug = "true" *)
    output wire [2:0]   m_axi_periph_arprot,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARQOS" *)
    (* mark_debug = "true" *)
    output wire [3:0]   m_axi_periph_arqos,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARVALID" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_arvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH ARREADY" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_arready,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RID" *)
    (* mark_debug = "true" *)
    input  wire [7:0]   m_axi_periph_rid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RDATA" *)
    (* mark_debug = "true" *)
    input  wire [31:0]  m_axi_periph_rdata,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RRESP" *)
    (* mark_debug = "true" *)
    input  wire [1:0]   m_axi_periph_rresp,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RLAST" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_rlast,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RVALID" *)
    (* mark_debug = "true" *)
    input  wire         m_axi_periph_rvalid,
    (* X_INTERFACE_INFO = "xilinx.com:interface:aximm:1.0 M_AXI_PERIPH RREADY" *)
    (* mark_debug = "true" *)
    output wire         m_axi_periph_rready
);

    (* mark_debug = "true", keep = "true" *) wire         mem0_req_ready;
    (* mark_debug = "true", keep = "true" *) wire         mem0_req_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   mem0_req_id;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  mem0_req_addr;
    (* mark_debug = "true", keep = "true" *) wire [255:0] mem0_req_wdata;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  mem0_req_wbe;
    (* mark_debug = "true", keep = "true" *) wire [2:0]   mem0_req_size;
    (* mark_debug = "true", keep = "true" *) wire         mem0_req_write;
    (* mark_debug = "true", keep = "true" *) wire         mem0_resp_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   mem0_resp_id;
    (* mark_debug = "true", keep = "true" *) wire [255:0] mem0_resp_rdata;

    (* mark_debug = "true", keep = "true" *) wire         mem1_req_ready;
    (* mark_debug = "true", keep = "true" *) wire         mem1_req_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   mem1_req_id;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  mem1_req_addr;
    (* mark_debug = "true", keep = "true" *) wire [255:0] mem1_req_wdata;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  mem1_req_wbe;
    (* mark_debug = "true", keep = "true" *) wire [2:0]   mem1_req_size;
    (* mark_debug = "true", keep = "true" *) wire         mem1_req_write;
    (* mark_debug = "true", keep = "true" *) wire         mem1_resp_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   mem1_resp_id;
    (* mark_debug = "true", keep = "true" *) wire [255:0] mem1_resp_rdata;

    (* mark_debug = "true", keep = "true" *) wire         periph_req_ready;
    (* mark_debug = "true", keep = "true" *) wire         periph_req_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   periph_req_id;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  periph_req_addr;
    (* mark_debug = "true", keep = "true" *) wire [255:0] periph_req_wdata;
    (* mark_debug = "true", keep = "true" *) wire [31:0]  periph_req_wbe;
    (* mark_debug = "true", keep = "true" *) wire [2:0]   periph_req_size;
    (* mark_debug = "true", keep = "true" *) wire         periph_req_write;
    (* mark_debug = "true", keep = "true" *) wire         periph_resp_valid;
    (* mark_debug = "true", keep = "true" *) wire [7:0]   periph_resp_id;
    (* mark_debug = "true", keep = "true" *) wire [255:0] periph_resp_rdata;

    (* mark_debug = "true", keep = "true" *) wire         mem0_bridge_error;
    (* mark_debug = "true", keep = "true" *) wire         mem1_bridge_error;
    (* mark_debug = "true", keep = "true" *) wire         periph_bridge_error;

    System active_n_system (
        .clock(clock),
        .reset(reset),
        .io_mem_0_req_ready(mem0_req_ready),
        .io_mem_0_req_valid(mem0_req_valid),
        .io_mem_0_req_bits_id(mem0_req_id),
        .io_mem_0_req_bits_addr(mem0_req_addr),
        .io_mem_0_req_bits_wdata(mem0_req_wdata),
        .io_mem_0_req_bits_wbe(mem0_req_wbe),
        .io_mem_0_req_bits_size(mem0_req_size),
        .io_mem_0_req_bits_write(mem0_req_write),
        .io_mem_0_resp_valid(mem0_resp_valid),
        .io_mem_0_resp_bits_id(mem0_resp_id),
        .io_mem_0_resp_bits_rdata(mem0_resp_rdata),
        .io_mem_1_req_ready(mem1_req_ready),
        .io_mem_1_req_valid(mem1_req_valid),
        .io_mem_1_req_bits_id(mem1_req_id),
        .io_mem_1_req_bits_addr(mem1_req_addr),
        .io_mem_1_req_bits_wdata(mem1_req_wdata),
        .io_mem_1_req_bits_wbe(mem1_req_wbe),
        .io_mem_1_req_bits_size(mem1_req_size),
        .io_mem_1_req_bits_write(mem1_req_write),
        .io_mem_1_resp_valid(mem1_resp_valid),
        .io_mem_1_resp_bits_id(mem1_resp_id),
        .io_mem_1_resp_bits_rdata(mem1_resp_rdata),
        .io_periph_req_ready(periph_req_ready),
        .io_periph_req_valid(periph_req_valid),
        .io_periph_req_bits_id(periph_req_id),
        .io_periph_req_bits_addr(periph_req_addr),
        .io_periph_req_bits_wdata(periph_req_wdata),
        .io_periph_req_bits_wbe(periph_req_wbe),
        .io_periph_req_bits_size(periph_req_size),
        .io_periph_req_bits_write(periph_req_write),
        .io_periph_resp_valid(periph_resp_valid),
        .io_periph_resp_bits_id(periph_resp_id),
        .io_periph_resp_bits_rdata(periph_resp_rdata)
    );

    global_mem_axi_bridge #(
        .AXI_ADDR_WIDTH(33),
        .AXI_DATA_WIDTH(256),
        .AXI_ID_WIDTH(8)
    ) ddr0_bridge (
        .clock(clock),
        .reset(reset),
        .req_valid(mem0_req_valid),
        .req_ready(mem0_req_ready),
        .req_id(mem0_req_id),
        .req_addr(mem0_req_addr),
        .req_wdata(mem0_req_wdata),
        .req_wbe(mem0_req_wbe),
        .req_size(mem0_req_size),
        .req_write(mem0_req_write),
        .resp_valid(mem0_resp_valid),
        .resp_id(mem0_resp_id),
        .resp_rdata(mem0_resp_rdata),
        .bridge_error(mem0_bridge_error),
        .m_axi_awid(m_axi_ddr0_awid),
        .m_axi_awaddr(m_axi_ddr0_awaddr),
        .m_axi_awlen(m_axi_ddr0_awlen),
        .m_axi_awsize(m_axi_ddr0_awsize),
        .m_axi_awburst(m_axi_ddr0_awburst),
        .m_axi_awlock(m_axi_ddr0_awlock),
        .m_axi_awcache(m_axi_ddr0_awcache),
        .m_axi_awprot(m_axi_ddr0_awprot),
        .m_axi_awqos(m_axi_ddr0_awqos),
        .m_axi_awvalid(m_axi_ddr0_awvalid),
        .m_axi_awready(m_axi_ddr0_awready),
        .m_axi_wdata(m_axi_ddr0_wdata),
        .m_axi_wstrb(m_axi_ddr0_wstrb),
        .m_axi_wlast(m_axi_ddr0_wlast),
        .m_axi_wvalid(m_axi_ddr0_wvalid),
        .m_axi_wready(m_axi_ddr0_wready),
        .m_axi_bid(m_axi_ddr0_bid),
        .m_axi_bresp(m_axi_ddr0_bresp),
        .m_axi_bvalid(m_axi_ddr0_bvalid),
        .m_axi_bready(m_axi_ddr0_bready),
        .m_axi_arid(m_axi_ddr0_arid),
        .m_axi_araddr(m_axi_ddr0_araddr),
        .m_axi_arlen(m_axi_ddr0_arlen),
        .m_axi_arsize(m_axi_ddr0_arsize),
        .m_axi_arburst(m_axi_ddr0_arburst),
        .m_axi_arlock(m_axi_ddr0_arlock),
        .m_axi_arcache(m_axi_ddr0_arcache),
        .m_axi_arprot(m_axi_ddr0_arprot),
        .m_axi_arqos(m_axi_ddr0_arqos),
        .m_axi_arvalid(m_axi_ddr0_arvalid),
        .m_axi_arready(m_axi_ddr0_arready),
        .m_axi_rid(m_axi_ddr0_rid),
        .m_axi_rdata(m_axi_ddr0_rdata),
        .m_axi_rresp(m_axi_ddr0_rresp),
        .m_axi_rlast(m_axi_ddr0_rlast),
        .m_axi_rvalid(m_axi_ddr0_rvalid),
        .m_axi_rready(m_axi_ddr0_rready)
    );

    global_mem_axi_bridge #(
        .AXI_ADDR_WIDTH(33),
        .AXI_DATA_WIDTH(256),
        .AXI_ID_WIDTH(8)
    ) ddr1_bridge (
        .clock(clock),
        .reset(reset),
        .req_valid(mem1_req_valid),
        .req_ready(mem1_req_ready),
        .req_id(mem1_req_id),
        .req_addr(mem1_req_addr),
        .req_wdata(mem1_req_wdata),
        .req_wbe(mem1_req_wbe),
        .req_size(mem1_req_size),
        .req_write(mem1_req_write),
        .resp_valid(mem1_resp_valid),
        .resp_id(mem1_resp_id),
        .resp_rdata(mem1_resp_rdata),
        .bridge_error(mem1_bridge_error),
        .m_axi_awid(m_axi_ddr1_awid),
        .m_axi_awaddr(m_axi_ddr1_awaddr),
        .m_axi_awlen(m_axi_ddr1_awlen),
        .m_axi_awsize(m_axi_ddr1_awsize),
        .m_axi_awburst(m_axi_ddr1_awburst),
        .m_axi_awlock(m_axi_ddr1_awlock),
        .m_axi_awcache(m_axi_ddr1_awcache),
        .m_axi_awprot(m_axi_ddr1_awprot),
        .m_axi_awqos(m_axi_ddr1_awqos),
        .m_axi_awvalid(m_axi_ddr1_awvalid),
        .m_axi_awready(m_axi_ddr1_awready),
        .m_axi_wdata(m_axi_ddr1_wdata),
        .m_axi_wstrb(m_axi_ddr1_wstrb),
        .m_axi_wlast(m_axi_ddr1_wlast),
        .m_axi_wvalid(m_axi_ddr1_wvalid),
        .m_axi_wready(m_axi_ddr1_wready),
        .m_axi_bid(m_axi_ddr1_bid),
        .m_axi_bresp(m_axi_ddr1_bresp),
        .m_axi_bvalid(m_axi_ddr1_bvalid),
        .m_axi_bready(m_axi_ddr1_bready),
        .m_axi_arid(m_axi_ddr1_arid),
        .m_axi_araddr(m_axi_ddr1_araddr),
        .m_axi_arlen(m_axi_ddr1_arlen),
        .m_axi_arsize(m_axi_ddr1_arsize),
        .m_axi_arburst(m_axi_ddr1_arburst),
        .m_axi_arlock(m_axi_ddr1_arlock),
        .m_axi_arcache(m_axi_ddr1_arcache),
        .m_axi_arprot(m_axi_ddr1_arprot),
        .m_axi_arqos(m_axi_ddr1_arqos),
        .m_axi_arvalid(m_axi_ddr1_arvalid),
        .m_axi_arready(m_axi_ddr1_arready),
        .m_axi_rid(m_axi_ddr1_rid),
        .m_axi_rdata(m_axi_ddr1_rdata),
        .m_axi_rresp(m_axi_ddr1_rresp),
        .m_axi_rlast(m_axi_ddr1_rlast),
        .m_axi_rvalid(m_axi_ddr1_rvalid),
        .m_axi_rready(m_axi_ddr1_rready)
    );

    peripheral_axi_bridge #(
        .FLASH_PHYS_OFFSET(FLASH_PHYS_OFFSET),
        .FLASH_WINDOW_SIZE(FLASH_WINDOW_SIZE),
        .AXI_ID_WIDTH(8)
    ) periph_bridge (
        .clock(clock),
        .reset(reset),
        .req_valid(periph_req_valid),
        .req_ready(periph_req_ready),
        .req_id(periph_req_id),
        .req_addr(periph_req_addr),
        .req_wdata(periph_req_wdata),
        .req_wbe(periph_req_wbe),
        .req_size(periph_req_size),
        .req_write(periph_req_write),
        .resp_valid(periph_resp_valid),
        .resp_id(periph_resp_id),
        .resp_rdata(periph_resp_rdata),
        .bridge_error(periph_bridge_error),
        .m_axi_awid(m_axi_periph_awid),
        .m_axi_awaddr(m_axi_periph_awaddr),
        .m_axi_awlen(m_axi_periph_awlen),
        .m_axi_awsize(m_axi_periph_awsize),
        .m_axi_awburst(m_axi_periph_awburst),
        .m_axi_awlock(m_axi_periph_awlock),
        .m_axi_awcache(m_axi_periph_awcache),
        .m_axi_awprot(m_axi_periph_awprot),
        .m_axi_awqos(m_axi_periph_awqos),
        .m_axi_awvalid(m_axi_periph_awvalid),
        .m_axi_awready(m_axi_periph_awready),
        .m_axi_wdata(m_axi_periph_wdata),
        .m_axi_wstrb(m_axi_periph_wstrb),
        .m_axi_wlast(m_axi_periph_wlast),
        .m_axi_wvalid(m_axi_periph_wvalid),
        .m_axi_wready(m_axi_periph_wready),
        .m_axi_bid(m_axi_periph_bid),
        .m_axi_bresp(m_axi_periph_bresp),
        .m_axi_bvalid(m_axi_periph_bvalid),
        .m_axi_bready(m_axi_periph_bready),
        .m_axi_arid(m_axi_periph_arid),
        .m_axi_araddr(m_axi_periph_araddr),
        .m_axi_arlen(m_axi_periph_arlen),
        .m_axi_arsize(m_axi_periph_arsize),
        .m_axi_arburst(m_axi_periph_arburst),
        .m_axi_arlock(m_axi_periph_arlock),
        .m_axi_arcache(m_axi_periph_arcache),
        .m_axi_arprot(m_axi_periph_arprot),
        .m_axi_arqos(m_axi_periph_arqos),
        .m_axi_arvalid(m_axi_periph_arvalid),
        .m_axi_arready(m_axi_periph_arready),
        .m_axi_rid(m_axi_periph_rid),
        .m_axi_rdata(m_axi_periph_rdata),
        .m_axi_rresp(m_axi_periph_rresp),
        .m_axi_rlast(m_axi_periph_rlast),
        .m_axi_rvalid(m_axi_periph_rvalid),
        .m_axi_rready(m_axi_periph_rready)
    );

endmodule

`default_nettype wire
