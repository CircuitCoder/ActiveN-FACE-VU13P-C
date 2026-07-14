`timescale 1ns / 1ps
`default_nettype none

module global_mem_axi_bridge #(
    parameter integer AXI_ADDR_WIDTH = 33,
    parameter integer AXI_DATA_WIDTH = 256,
    parameter integer AXI_ID_WIDTH = 8
) (
    input  wire                         clock,
    input  wire                         reset,

    input  wire                         req_valid,
    output wire                         req_ready,
    input  wire [7:0]                   req_id,
    input  wire [31:0]                  req_addr,
    input  wire [255:0]                 req_wdata,
    input  wire [31:0]                  req_wbe,
    input  wire [2:0]                   req_size,
    input  wire                         req_write,

    output reg                          resp_valid,
    output reg  [7:0]                   resp_id,
    output reg  [255:0]                 resp_rdata,
    output reg                          bridge_error,

    output wire [AXI_ID_WIDTH-1:0]      m_axi_awid,
    output wire [AXI_ADDR_WIDTH-1:0]    m_axi_awaddr,
    output wire [7:0]                   m_axi_awlen,
    output wire [2:0]                   m_axi_awsize,
    output wire [1:0]                   m_axi_awburst,
    output wire                         m_axi_awlock,
    output wire [3:0]                   m_axi_awcache,
    output wire [2:0]                   m_axi_awprot,
    output wire [3:0]                   m_axi_awqos,
    output wire                         m_axi_awvalid,
    input  wire                         m_axi_awready,

    output wire [AXI_DATA_WIDTH-1:0]    m_axi_wdata,
    output wire [AXI_DATA_WIDTH/8-1:0]  m_axi_wstrb,
    output wire                         m_axi_wlast,
    output wire                         m_axi_wvalid,
    input  wire                         m_axi_wready,

    input  wire [AXI_ID_WIDTH-1:0]      m_axi_bid,
    input  wire [1:0]                   m_axi_bresp,
    input  wire                         m_axi_bvalid,
    output wire                         m_axi_bready,

    output wire [AXI_ID_WIDTH-1:0]      m_axi_arid,
    output wire [AXI_ADDR_WIDTH-1:0]    m_axi_araddr,
    output wire [7:0]                   m_axi_arlen,
    output wire [2:0]                   m_axi_arsize,
    output wire [1:0]                   m_axi_arburst,
    output wire                         m_axi_arlock,
    output wire [3:0]                   m_axi_arcache,
    output wire [2:0]                   m_axi_arprot,
    output wire [3:0]                   m_axi_arqos,
    output wire                         m_axi_arvalid,
    input  wire                         m_axi_arready,

    input  wire [AXI_ID_WIDTH-1:0]      m_axi_rid,
    input  wire [AXI_DATA_WIDTH-1:0]    m_axi_rdata,
    input  wire [1:0]                   m_axi_rresp,
    input  wire                         m_axi_rlast,
    input  wire                         m_axi_rvalid,
    output wire                         m_axi_rready
);

    localparam integer AXI_BYTES = AXI_DATA_WIDTH / 8;
    localparam [2:0] AXI_SIZE = 3'd5;

    reg                         pending;
    reg                         pending_write;
    reg [AXI_ID_WIDTH-1:0]      pending_id;
    reg [AXI_ADDR_WIDTH-1:0]    pending_addr;
    reg [AXI_DATA_WIDTH-1:0]    pending_wdata;
    reg [AXI_BYTES-1:0]         pending_wstrb;
    reg                         aw_sent;
    reg                         w_sent;
    reg                         prefer_b_response;

    wire request_fire = req_valid && req_ready;
    wire aw_fire = m_axi_awvalid && m_axi_awready;
    wire w_fire = m_axi_wvalid && m_axi_wready;
    wire ar_fire = m_axi_arvalid && m_axi_arready;
    wire aw_complete = aw_sent || aw_fire;
    wire w_complete = w_sent || w_fire;

    function automatic [31:0] write_strobe;
        input [2:0] size;
        input [4:0] offset;
        input [31:0] byte_enable;
        reg [31:0] base_mask;
        begin
            case (size)
                3'd0: base_mask = 32'h0000_0001;
                3'd1: base_mask = 32'h0000_0003;
                3'd2: base_mask = 32'h0000_000f;
                3'd3: base_mask = 32'h0000_00ff;
                3'd4: base_mask = 32'h0000_ffff;
                3'd5: base_mask = 32'hffff_ffff;
                default: base_mask = 32'h0000_0000;
            endcase
            write_strobe = (base_mask << offset) & byte_enable;
        end
    endfunction

    function automatic request_is_misaligned;
        input [2:0] size;
        input [4:0] offset;
        begin
            case (size)
                3'd0: request_is_misaligned = 1'b0;
                3'd1: request_is_misaligned = offset[0];
                3'd2: request_is_misaligned = |offset[1:0];
                3'd3: request_is_misaligned = |offset[2:0];
                3'd4: request_is_misaligned = |offset[3:0];
                3'd5: request_is_misaligned = |offset[4:0];
                default: request_is_misaligned = 1'b1;
            endcase
        end
    endfunction

    initial begin
        if (AXI_ADDR_WIDTH < 32)
            $error("AXI_ADDR_WIDTH must be at least 32");
        if (AXI_DATA_WIDTH != 256)
            $error("global_mem_axi_bridge requires a 256-bit AXI data interface");
        if (AXI_ID_WIDTH < 8)
            $error("AXI_ID_WIDTH must preserve the complete ActiveN request ID");
    end

    assign req_ready = !reset && !pending;

    always @(posedge clock) begin
        if (reset) begin
            pending <= 1'b0;
            pending_write <= 1'b0;
            pending_id <= {AXI_ID_WIDTH{1'b0}};
            pending_addr <= {AXI_ADDR_WIDTH{1'b0}};
            pending_wdata <= {AXI_DATA_WIDTH{1'b0}};
            pending_wstrb <= {AXI_BYTES{1'b0}};
            aw_sent <= 1'b0;
            w_sent <= 1'b0;
        end else begin
            if (request_fire) begin
                pending <= 1'b1;
                pending_write <= req_write;
                pending_id <= req_id;
                pending_addr <= {
                    {(AXI_ADDR_WIDTH - 32){1'b0}},
                    req_addr[31:5],
                    5'b0
                };
                pending_wdata <= req_wdata;
                pending_wstrb <= write_strobe(req_size, req_addr[4:0], req_wbe);
                aw_sent <= 1'b0;
                w_sent <= 1'b0;
            end else if (pending && pending_write) begin
                if (aw_fire)
                    aw_sent <= 1'b1;
                if (w_fire)
                    w_sent <= 1'b1;
                if (aw_complete && w_complete) begin
                    pending <= 1'b0;
                    aw_sent <= 1'b0;
                    w_sent <= 1'b0;
                end
            end else if (pending && !pending_write && ar_fire) begin
                pending <= 1'b0;
            end
        end
    end

    assign m_axi_awid = pending_id;
    assign m_axi_awaddr = pending_addr;
    assign m_axi_awlen = 8'd0;
    assign m_axi_awsize = AXI_SIZE;
    assign m_axi_awburst = 2'b01;
    assign m_axi_awlock = 1'b0;
    assign m_axi_awcache = 4'b0011;
    assign m_axi_awprot = 3'b000;
    assign m_axi_awqos = 4'b0000;
    assign m_axi_awvalid = pending && pending_write && !aw_sent;

    assign m_axi_wdata = pending_wdata;
    assign m_axi_wstrb = pending_wstrb;
    assign m_axi_wlast = 1'b1;
    assign m_axi_wvalid = pending && pending_write && !w_sent;

    assign m_axi_arid = pending_id;
    assign m_axi_araddr = pending_addr;
    assign m_axi_arlen = 8'd0;
    assign m_axi_arsize = AXI_SIZE;
    assign m_axi_arburst = 2'b01;
    assign m_axi_arlock = 1'b0;
    assign m_axi_arcache = 4'b0011;
    assign m_axi_arprot = 3'b000;
    assign m_axi_arqos = 4'b0000;
    assign m_axi_arvalid = pending && !pending_write;

    // ActiveN has no response-ready signal, so accept one AXI response per
    // cycle and alternate priority when read and write responses collide.
    assign m_axi_rready =
        !reset && (!m_axi_bvalid || !prefer_b_response);
    assign m_axi_bready =
        !reset && (!m_axi_rvalid || prefer_b_response);

    always @(posedge clock) begin
        if (reset) begin
            resp_valid <= 1'b0;
            resp_id <= 8'b0;
            resp_rdata <= 256'b0;
            bridge_error <= 1'b0;
            prefer_b_response <= 1'b0;
        end else begin
            resp_valid <= 1'b0;

            if (request_fire &&
                (req_size > 3'd5 ||
                 request_is_misaligned(req_size, req_addr[4:0]))) begin
                bridge_error <= 1'b1;
            end

            if (m_axi_rvalid && m_axi_rready) begin
                resp_valid <= 1'b1;
                resp_id <= m_axi_rid[7:0];
                resp_rdata <= m_axi_rdata;
                prefer_b_response <= 1'b1;
                if (m_axi_rresp != 2'b00 || !m_axi_rlast)
                    bridge_error <= 1'b1;
            end else if (m_axi_bvalid && m_axi_bready) begin
                resp_valid <= 1'b1;
                resp_id <= m_axi_bid[7:0];
                resp_rdata <= 256'b0;
                prefer_b_response <= 1'b0;
                if (m_axi_bresp != 2'b00)
                    bridge_error <= 1'b1;
            end
        end
    end

endmodule

`default_nettype wire
