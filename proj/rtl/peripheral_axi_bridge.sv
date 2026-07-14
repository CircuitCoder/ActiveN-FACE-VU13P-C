`timescale 1ns / 1ps
`default_nettype none

module peripheral_axi_bridge #(
    parameter [31:0] FLASH_NATIVE_BASE = 32'h2000_0000,
    parameter [31:0] FLASH_PHYS_OFFSET = 32'h0700_0000,
    parameter [31:0] FLASH_WINDOW_SIZE = 32'h0100_0000,
    parameter [31:0] MMIO_AXI_BASE = 32'h1000_0000,
    parameter [31:0] MMIO_WINDOW_SIZE = 32'h0002_0000,
    parameter integer AXI_ID_WIDTH = 8
) (
    input  wire                     clock,
    input  wire                     reset,

    input  wire                     req_valid,
    output wire                     req_ready,
    input  wire [7:0]               req_id,
    input  wire [31:0]              req_addr,
    input  wire [255:0]             req_wdata,
    input  wire [31:0]              req_wbe,
    input  wire [2:0]               req_size,
    input  wire                     req_write,

    output reg                      resp_valid,
    output reg  [7:0]               resp_id,
    output reg  [255:0]             resp_rdata,
    output reg                      bridge_error,

    output wire [AXI_ID_WIDTH-1:0]  m_axi_awid,
    output wire [31:0]              m_axi_awaddr,
    output wire [7:0]               m_axi_awlen,
    output wire [2:0]               m_axi_awsize,
    output wire [1:0]               m_axi_awburst,
    output wire                     m_axi_awlock,
    output wire [3:0]               m_axi_awcache,
    output wire [2:0]               m_axi_awprot,
    output wire [3:0]               m_axi_awqos,
    output wire                     m_axi_awvalid,
    input  wire                     m_axi_awready,

    output wire [31:0]              m_axi_wdata,
    output wire [3:0]               m_axi_wstrb,
    output wire                     m_axi_wlast,
    output wire                     m_axi_wvalid,
    input  wire                     m_axi_wready,

    input  wire [AXI_ID_WIDTH-1:0]  m_axi_bid,
    input  wire [1:0]               m_axi_bresp,
    input  wire                     m_axi_bvalid,
    output wire                     m_axi_bready,

    output wire [AXI_ID_WIDTH-1:0]  m_axi_arid,
    output wire [31:0]              m_axi_araddr,
    output wire [7:0]               m_axi_arlen,
    output wire [2:0]               m_axi_arsize,
    output wire [1:0]               m_axi_arburst,
    output wire                     m_axi_arlock,
    output wire [3:0]               m_axi_arcache,
    output wire [2:0]               m_axi_arprot,
    output wire [3:0]               m_axi_arqos,
    output wire                     m_axi_arvalid,
    input  wire                     m_axi_arready,

    input  wire [AXI_ID_WIDTH-1:0]  m_axi_rid,
    input  wire [31:0]              m_axi_rdata,
    input  wire [1:0]               m_axi_rresp,
    input  wire                     m_axi_rlast,
    input  wire                     m_axi_rvalid,
    output wire                     m_axi_rready
);

    localparam [3:0] STATE_IDLE = 4'd0;
    localparam [3:0] STATE_FLASH_AR = 4'd1;
    localparam [3:0] STATE_FLASH_R = 4'd2;
    localparam [3:0] STATE_MMIO_AR = 4'd3;
    localparam [3:0] STATE_MMIO_R = 4'd4;
    localparam [3:0] STATE_MMIO_WRITE = 4'd5;
    localparam [3:0] STATE_MMIO_B = 4'd6;

    reg [3:0] state;
    reg [AXI_ID_WIDTH-1:0] request_id;
    reg [31:0] mmio_axi_addr;
    reg [31:0] request_wdata;
    reg [3:0] request_wstrb;
    reg [2:0] native_word_index;
    reg [31:0] flash_line_addr;
    reg [2:0] flash_word_index;
    reg [223:0] flash_line_data;
    reg aw_sent;
    reg w_sent;

    wire request_fire = req_valid && req_ready;
    wire aw_fire = m_axi_awvalid && m_axi_awready;
    wire w_fire = m_axi_wvalid && m_axi_wready;
    wire b_fire = m_axi_bvalid && m_axi_bready;
    wire ar_fire = m_axi_arvalid && m_axi_arready;
    wire r_fire = m_axi_rvalid && m_axi_rready;
    wire aw_complete = aw_sent || aw_fire;
    wire w_complete = w_sent || w_fire;

    wire flash_hit =
        req_addr >= FLASH_NATIVE_BASE &&
        req_addr < FLASH_NATIVE_BASE + FLASH_WINDOW_SIZE;
    wire mmio_hit = req_addr < MMIO_WINDOW_SIZE;

    function automatic [3:0] mmio_write_strobe;
        input [2:0] size;
        input [1:0] offset;
        input [3:0] byte_enable;
        reg [3:0] base_mask;
        begin
            case (size)
                3'd0: base_mask = 4'b0001;
                3'd1: base_mask = 4'b0011;
                3'd2: base_mask = 4'b1111;
                default: base_mask = 4'b0000;
            endcase
            mmio_write_strobe = (base_mask << offset) & byte_enable;
        end
    endfunction

    function automatic mmio_request_is_misaligned;
        input [2:0] size;
        input [1:0] offset;
        begin
            case (size)
                3'd0: mmio_request_is_misaligned = 1'b0;
                3'd1: mmio_request_is_misaligned = offset[0];
                3'd2: mmio_request_is_misaligned = |offset;
                default: mmio_request_is_misaligned = 1'b1;
            endcase
        end
    endfunction

    function automatic [255:0] place_mmio_word;
        input [2:0] word_index;
        input [31:0] word_data;
        reg [255:0] line;
        begin
            line = 256'b0;
            line[word_index * 32 +: 32] = word_data;
            place_mmio_word = line;
        end
    endfunction

    initial begin
        if (AXI_ID_WIDTH < 8)
            $error("AXI_ID_WIDTH must preserve the complete ActiveN request ID");
        if (FLASH_PHYS_OFFSET + FLASH_WINDOW_SIZE > 32'h0800_0000)
            $error("ActiveN boot image exceeds the 128 MiB configuration flash");
    end

    assign req_ready = !reset && state == STATE_IDLE;

    assign m_axi_awid = request_id;
    assign m_axi_awaddr = mmio_axi_addr;
    assign m_axi_awlen = 8'd0;
    assign m_axi_awsize = 3'd2;
    assign m_axi_awburst = 2'b01;
    assign m_axi_awlock = 1'b0;
    assign m_axi_awcache = 4'b0000;
    assign m_axi_awprot = 3'b000;
    assign m_axi_awqos = 4'b0000;
    assign m_axi_awvalid = state == STATE_MMIO_WRITE && !aw_sent;

    assign m_axi_wdata = request_wdata;
    assign m_axi_wstrb = request_wstrb;
    assign m_axi_wlast = 1'b1;
    assign m_axi_wvalid = state == STATE_MMIO_WRITE && !w_sent;

    assign m_axi_bready = state == STATE_MMIO_B;

    assign m_axi_arid = request_id;
    assign m_axi_araddr =
        state == STATE_FLASH_AR
            ? flash_line_addr + {27'b0, flash_word_index, 2'b00}
            : mmio_axi_addr;
    assign m_axi_arlen = 8'd0;
    assign m_axi_arsize = 3'd2;
    assign m_axi_arburst = 2'b01;
    assign m_axi_arlock = 1'b0;
    assign m_axi_arcache =
        state == STATE_FLASH_AR ? 4'b0011 : 4'b0000;
    assign m_axi_arprot = 3'b000;
    assign m_axi_arqos = 4'b0000;
    assign m_axi_arvalid =
        state == STATE_FLASH_AR || state == STATE_MMIO_AR;

    assign m_axi_rready =
        state == STATE_FLASH_R || state == STATE_MMIO_R;

    always @(posedge clock) begin
        if (reset) begin
            state <= STATE_IDLE;
            request_id <= {AXI_ID_WIDTH{1'b0}};
            mmio_axi_addr <= 32'b0;
            request_wdata <= 32'b0;
            request_wstrb <= 4'b0;
            native_word_index <= 3'b0;
            flash_line_addr <= 32'b0;
            flash_word_index <= 3'b0;
            flash_line_data <= 224'b0;
            aw_sent <= 1'b0;
            w_sent <= 1'b0;
            resp_valid <= 1'b0;
            resp_id <= 8'b0;
            resp_rdata <= 256'b0;
            bridge_error <= 1'b0;
        end else begin
            resp_valid <= 1'b0;

            case (state)
                STATE_IDLE: begin
                    aw_sent <= 1'b0;
                    w_sent <= 1'b0;

                    if (request_fire) begin
                        request_id <= req_id;
                        native_word_index <= req_addr[4:2];

                        if (flash_hit) begin
                            if (req_write) begin
                                bridge_error <= 1'b1;
                                resp_valid <= 1'b1;
                                resp_id <= req_id;
                                resp_rdata <= 256'b0;
                            end else begin
                                flash_line_addr <=
                                    FLASH_PHYS_OFFSET +
                                    ((req_addr - FLASH_NATIVE_BASE) &
                                     32'hffff_ffe0);
                                flash_word_index <= 3'b0;
                                flash_line_data <= 224'b0;
                                state <= STATE_FLASH_AR;
                            end
                        end else if (mmio_hit &&
                                     req_size <= 3'd2 &&
                                     !mmio_request_is_misaligned(
                                         req_size,
                                         req_addr[1:0])) begin
                            mmio_axi_addr <=
                                MMIO_AXI_BASE +
                                {req_addr[31:2], 2'b00};
                            request_wdata <= req_wdata[31:0];
                            request_wstrb <= mmio_write_strobe(
                                req_size,
                                req_addr[1:0],
                                req_wbe[3:0]);
                            state <= req_write
                                ? STATE_MMIO_WRITE
                                : STATE_MMIO_AR;
                        end else begin
                            bridge_error <= 1'b1;
                            resp_valid <= 1'b1;
                            resp_id <= req_id;
                            resp_rdata <= 256'b0;
                        end
                    end
                end

                STATE_FLASH_AR: begin
                    if (ar_fire)
                        state <= STATE_FLASH_R;
                end

                STATE_FLASH_R: begin
                    if (r_fire) begin
                        if (m_axi_rresp != 2'b00 || !m_axi_rlast ||
                            m_axi_rid[7:0] != request_id[7:0]) begin
                            bridge_error <= 1'b1;
                        end

                        if (flash_word_index == 3'd7) begin
                            resp_valid <= 1'b1;
                            resp_id <= request_id[7:0];
                            resp_rdata <= {
                                m_axi_rdata,
                                flash_line_data[223:0]
                            };
                            state <= STATE_IDLE;
                        end else begin
                            flash_line_data[
                                flash_word_index * 32 +: 32
                            ] <= m_axi_rdata;
                            flash_word_index <= flash_word_index + 3'd1;
                            state <= STATE_FLASH_AR;
                        end
                    end
                end

                STATE_MMIO_AR: begin
                    if (ar_fire)
                        state <= STATE_MMIO_R;
                end

                STATE_MMIO_R: begin
                    if (r_fire) begin
                        resp_valid <= 1'b1;
                        resp_id <= request_id[7:0];
                        resp_rdata <= place_mmio_word(
                            native_word_index,
                            m_axi_rdata);
                        if (m_axi_rresp != 2'b00 || !m_axi_rlast ||
                            m_axi_rid[7:0] != request_id[7:0]) begin
                            bridge_error <= 1'b1;
                        end
                        state <= STATE_IDLE;
                    end
                end

                STATE_MMIO_WRITE: begin
                    if (aw_fire)
                        aw_sent <= 1'b1;
                    if (w_fire)
                        w_sent <= 1'b1;
                    if (aw_complete && w_complete) begin
                        aw_sent <= 1'b0;
                        w_sent <= 1'b0;
                        state <= STATE_MMIO_B;
                    end
                end

                STATE_MMIO_B: begin
                    if (b_fire) begin
                        resp_valid <= 1'b1;
                        resp_id <= request_id[7:0];
                        resp_rdata <= 256'b0;
                        if (m_axi_bresp != 2'b00 ||
                            m_axi_bid[7:0] != request_id[7:0]) begin
                            bridge_error <= 1'b1;
                        end
                        state <= STATE_IDLE;
                    end
                end

                default: begin
                    state <= STATE_IDLE;
                    bridge_error <= 1'b1;
                end
            endcase
        end
    end

endmodule

`default_nettype wire
