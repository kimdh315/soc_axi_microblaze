
`timescale 1 ns / 1 ps

module spi_master_v1_1 #(
    // Users to add parameters here

    // User parameters ends
    // Do not modify the parameters beyond this line


    // Parameters of Axi Slave Bus Interface S00_AXI
    parameter integer C_S00_AXI_DATA_WIDTH = 32,
    parameter integer C_S00_AXI_ADDR_WIDTH = 4
) (
    // Users to add ports here
    output wire sclk,
    output wire mosi,
    input  wire miso,
    output wire ss_n,
    output wire intr,

    // User ports ends
    // Do not modify the ports beyond this line


    // Ports of Axi Slave Bus Interface S00_AXI
    input wire s00_axi_aclk,
    input wire s00_axi_aresetn,
    input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_awaddr,
    input wire [2 : 0] s00_axi_awprot,
    input wire s00_axi_awvalid,
    output wire s00_axi_awready,
    input wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_wdata,
    input wire [(C_S00_AXI_DATA_WIDTH/8)-1 : 0] s00_axi_wstrb,
    input wire s00_axi_wvalid,
    output wire s00_axi_wready,
    output wire [1 : 0] s00_axi_bresp,
    output wire s00_axi_bvalid,
    input wire s00_axi_bready,
    input wire [C_S00_AXI_ADDR_WIDTH-1 : 0] s00_axi_araddr,
    input wire [2 : 0] s00_axi_arprot,
    input wire s00_axi_arvalid,
    output wire s00_axi_arready,
    output wire [C_S00_AXI_DATA_WIDTH-1 : 0] s00_axi_rdata,
    output wire [1 : 0] s00_axi_rresp,
    output wire s00_axi_rvalid,
    input wire s00_axi_rready
);
    // Wire to Connect IP & AXI Slave
    wire       start;
    wire       cpol;
    wire       cpha;
    wire [7:0] clk_div;
    wire [7:0] tx_data;
    wire       busy;
    wire [7:0] rx_data;
    wire       rx_valid;
    wire       rx_ie;

    // Instantiation of Axi Bus Interface S00_AXI
    spi_master_v1_1_S00_AXI #(
        .C_S_AXI_DATA_WIDTH(C_S00_AXI_DATA_WIDTH),
        .C_S_AXI_ADDR_WIDTH(C_S00_AXI_ADDR_WIDTH)
    ) spi_master_v1_1_S00_AXI_inst (
        .start        (start),
        .cpol         (cpol),
        .cpha         (cpha),
        .clk_div      (clk_div),
        .tx_data      (tx_data),
        .busy         (busy),
        .rx_data      (rx_data),
        .rx_valid     (rx_valid),
        .rx_ie        (rx_ie),
        .S_AXI_ACLK   (s00_axi_aclk),
        .S_AXI_ARESETN(s00_axi_aresetn),
        .S_AXI_AWADDR (s00_axi_awaddr),
        .S_AXI_AWPROT (s00_axi_awprot),
        .S_AXI_AWVALID(s00_axi_awvalid),
        .S_AXI_AWREADY(s00_axi_awready),
        .S_AXI_WDATA  (s00_axi_wdata),
        .S_AXI_WSTRB  (s00_axi_wstrb),
        .S_AXI_WVALID (s00_axi_wvalid),
        .S_AXI_WREADY (s00_axi_wready),
        .S_AXI_BRESP  (s00_axi_bresp),
        .S_AXI_BVALID (s00_axi_bvalid),
        .S_AXI_BREADY (s00_axi_bready),
        .S_AXI_ARADDR (s00_axi_araddr),
        .S_AXI_ARPROT (s00_axi_arprot),
        .S_AXI_ARVALID(s00_axi_arvalid),
        .S_AXI_ARREADY(s00_axi_arready),
        .S_AXI_RDATA  (s00_axi_rdata),
        .S_AXI_RRESP  (s00_axi_rresp),
        .S_AXI_RVALID (s00_axi_rvalid),
        .S_AXI_RREADY (s00_axi_rready)
    );

    // Add user logic here
    spi_master U_SPI_MASTER_IP (
        .clk     (s00_axi_aclk),
        .rst_n   (s00_axi_aresetn),
        .start   (start),
        .cpol    (cpol),
        .cpha    (cpha),
        .clk_div (clk_div),
        .tx_data (tx_data),
        .busy    (busy),
        .rx_data (rx_data),
        .rx_valid(rx_valid),
        .sclk    (sclk),
        .mosi    (mosi),
        .miso    (miso),
        .ss_n    (ss_n)
    );

    assign intr = rx_valid & rx_ie;

    // User logic ends

endmodule

`timescale 1ns / 1ps

module spi_master (
    // global signals
    input  wire       clk,
    input  wire       rst_n,
    // internal signals
    input  wire       start,
    input  wire       cpol,      // clock polarity
    input  wire       cpha,      // clock phase
    input  wire [7:0] clk_div,   // dividing ratio to calculate speed of SCLK
    input  wire [7:0] tx_data,
    output reg        busy,
    output reg  [7:0] rx_data,
    output reg        rx_valid,
    // external signals
    output wire       sclk,
    output reg        mosi,
    input  wire       miso,
    output reg        ss_n
);

    // State
    localparam [1:0] IDLE = 2'b00;
    localparam [1:0] START = 2'b01;
    localparam [1:0] DATA = 2'b10;
    localparam [1:0] STOP = 2'b11;

    reg [1:0] state;

    reg [8:0] div_cnt;
    reg [8:0] clk_div_reg;
    reg       half_tick;
    reg [7:0] tx_shiftreg;
    reg [7:0] rx_shiftreg;
    reg [2:0] bit_cnt;
    reg       step;

    reg       cpol_reg;
    reg       cpha_reg;

    reg       sclk_reg;

    // -----------------------------------
    // [1] Tick Generator
    // -----------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            div_cnt   <= 0;
            half_tick <= 1'b0;
        end else begin
            half_tick <= 1'b0;
            div_cnt   <= 0;
            if (state == DATA) begin
                if (div_cnt == clk_div_reg + 9) begin
                    div_cnt   <= 0;
                    half_tick <= 1'b1;
                end else begin
                    div_cnt   <= div_cnt + 1;
                    half_tick <= 1'b0;
                end
            end
        end
    end

    // -----------------------------------
    // [2] Synchronizer
    // -----------------------------------
    reg misosync1, misosync2;

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            misosync1 <= 0;
            misosync2 <= 0;
        end else begin
            misosync1 <= miso;
            misosync2 <= misosync1;
        end
    end

    // -----------------------------------
    // [3] FSM
    // -----------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            state       <= IDLE;
            ss_n        <= 1'b1;
            sclk_reg    <= 1'b0;
            mosi        <= 1'b1;
            step        <= 1'b0;
            bit_cnt     <= 0;
            clk_div_reg <= 0;
            tx_shiftreg <= 0;
            busy        <= 1'b0;
            rx_shiftreg <= 0;
            rx_data     <= 0;
            rx_valid    <= 1'b0;
            cpol_reg    <= 1'b0;
            cpha_reg    <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            case (state)
                IDLE: begin
                    ss_n     <= 1'b1;
                    sclk_reg <= cpol;
                    mosi     <= 1'b1;
                    if (start) begin
                        state       <= START;
                        cpol_reg    <= cpol;  // latching
                        cpha_reg    <= cpha;  // latching
                        clk_div_reg <= {1'b0, clk_div};  // latching
                        tx_shiftreg <= tx_data;  // latching
                        bit_cnt     <= 0;
                        busy        <= 1'b1;
                        step        <= 1'b0;
                    end
                end
                START: begin
                    state       <= DATA;
                    ss_n        <= 1'b0;
                    mosi        <= tx_shiftreg[7];
                    tx_shiftreg <= {tx_shiftreg[6:0], 1'b0};
                end
                DATA: begin
                    if (half_tick) begin
                        sclk_reg <= ~sclk_reg;
                        // Clock Phase
                        if (cpha_reg) begin
                            cpha_reg <= 1'b0;
                        end else begin
                            // First Edge
                            if (~step) begin
                                // Receive Process
                                state       <= DATA;
                                rx_shiftreg <= {rx_shiftreg[6:0], misosync2};
                                step        <= 1'b1;
                            end  // Second Edge
                            else begin
                                // Transmit Process
                                if (bit_cnt < 7) begin
                                    state       <= DATA;
                                    mosi        <= tx_shiftreg[7];
                                    tx_shiftreg <= {tx_shiftreg[6:0], 1'b0};
                                    step        <= 1'b0;
                                    bit_cnt     <= bit_cnt + 1;
                                end else begin
                                    state <= STOP;
                                end
                            end
                        end
                    end
                end
                STOP: begin
                    state    <= IDLE;
                    sclk_reg <= cpol_reg;
                    ss_n     <= 1'b1;
                    rx_data  <= rx_shiftreg;
                    rx_valid <= 1'b1;
                    busy     <= 1'b0;
                end
                default: state <= IDLE;
            endcase
        end
    end

    // -----------------------------------
    // [4] SCLK Output
    // -----------------------------------
    assign sclk = sclk_reg;
endmodule
