//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Sun Aug 23 14:16:41 2026
//Host        : DESKTOP-7CFQ9ND running 64-bit major release  (build 9200)
//Command     : generate_target design_1_wrapper.bd
//Design      : design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module design_1_wrapper
   (GPIOA,
    GPIOB,
    GPIOC,
    GPIOD,
    miso,
    mosi,
    reset,
    rx,
    scl,
    sclk,
    sda,
    ss_n,
    sys_clock,
    tx,
    usb_uart_rxd,
    usb_uart_txd);
  inout [7:0]GPIOA;
  inout [7:0]GPIOB;
  inout [7:0]GPIOC;
  inout [7:0]GPIOD;
  input miso;
  output mosi;
  input reset;
  input rx;
  output scl;
  output sclk;
  inout sda;
  output ss_n;
  input sys_clock;
  output tx;
  input usb_uart_rxd;
  output usb_uart_txd;

  wire [7:0]GPIOA;
  wire [7:0]GPIOB;
  wire [7:0]GPIOC;
  wire [7:0]GPIOD;
  wire miso;
  wire mosi;
  wire reset;
  wire rx;
  wire scl;
  wire sclk;
  wire sda;
  wire ss_n;
  wire sys_clock;
  wire tx;
  wire usb_uart_rxd;
  wire usb_uart_txd;

  design_1 design_1_i
       (.GPIOA(GPIOA),
        .GPIOB(GPIOB),
        .GPIOC(GPIOC),
        .GPIOD(GPIOD),
        .miso(miso),
        .mosi(mosi),
        .reset(reset),
        .rx(rx),
        .scl(scl),
        .sclk(sclk),
        .sda(sda),
        .ss_n(ss_n),
        .sys_clock(sys_clock),
        .tx(tx),
        .usb_uart_rxd(usb_uart_rxd),
        .usb_uart_txd(usb_uart_txd));
endmodule
