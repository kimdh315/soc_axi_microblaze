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
