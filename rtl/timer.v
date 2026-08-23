`timescale 1ns / 1ps

module TimerCounter (
    input         clk,
    input         rst_n,
    input         cnt_en,
    input         intr_en,
    input  [31:0] psc,
    input  [31:0] arr,
    input         cnt_valid,
    input  [31:0] i_cnt,
    output [31:0] o_cnt,
    output        intr
);

    // -----------------------------
    // [0] Signal
    // -----------------------------
    wire        psc_tick;

    wire [31:0] counter;
    wire        intr_tick;

    // -----------------------------
    // [1] PreScaler Counter
    // -----------------------------
    prescaler_counter U_PSC (
        .clk     (clk),
        .rst_n   (rst_n),
        .cnt_en  (cnt_en),
        .psc     (psc),
        .psc_tick(psc_tick)
    );

    // -----------------------------
    // [2] Counter
    // -----------------------------
    counter U_CNT (
        .clk      (clk),
        .rst_n    (rst_n),
        .psc_tick (psc_tick),
        .arr      (arr),
        .cnt_valid(cnt_valid),
        .i_cnt    (i_cnt),
        .counter  (counter),
        .intr_tick(intr_tick)
    );

    // -----------------------------
    // [3] Output Logic
    // -----------------------------
    assign o_cnt = counter;
    assign intr  = intr_tick & intr_en;
endmodule

module counter (
    input             clk,
    input             rst_n,
    input             psc_tick,
    input      [31:0] arr,
    input             cnt_valid,
    input      [31:0] i_cnt,
    output reg [31:0] counter,
    output reg        intr_tick
);

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            counter   <= 0;
            intr_tick <= 1'b0;
        end else begin
            intr_tick <= 1'b0;
            if (cnt_valid) begin
                counter <= i_cnt;
            end else if (psc_tick) begin
                if (counter == arr) begin
                    counter   <= 0;
                    intr_tick <= 1'b1;
                end else begin
                    counter <= counter + 1;
                end
            end
        end
    end

endmodule

module prescaler_counter (
    input             clk,
    input             rst_n,
    input             cnt_en,
    input      [31:0] psc,
    output reg        psc_tick
);
    reg [31:0] psc_counter;

    always @(posedge clk or negedge rst_n) begin
        if (~rst_n) begin
            psc_counter <= 0;
            psc_tick    <= 1'b0;
        end else begin
            psc_tick <= 1'b0;
            if (cnt_en) begin
                if (psc_counter == psc) begin
                    psc_counter <= 0;
                    psc_tick    <= 1'b1;
                end else begin
                    psc_counter <= psc_counter + 1;
                end
            end
        end
    end
endmodule
