//Copyright 1986-2020 Xilinx, Inc. All Rights Reserved.
//--------------------------------------------------------------------------------
//Tool Version: Vivado v.2020.2 (win64) Build 3064766 Wed Nov 18 09:12:45 MST 2020
//Date        : Sat Nov 28 15:00:29 2026
//Host        : DESKTOP-JV91KNS running 64-bit major release  (build 9200)
//Command     : generate_target spi_design_1_wrapper.bd
//Design      : spi_design_1_wrapper
//Purpose     : IP block netlist
//--------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module spi_design_1_wrapper
   (fnd_com,
    fnd_data,
    master_miso,
    master_mosi,
    master_sclk,
    master_ss_n,
    reset,
    slave_miso,
    slave_mosi,
    slave_sclk,
    slave_ss_n,
    sys_clock,
    usb_uart_rxd,
    usb_uart_txd);
  output [3:0]fnd_com;
  output [7:0]fnd_data;
  input master_miso;
  output master_mosi;
  output master_sclk;
  output master_ss_n;
  input reset;
  output slave_miso;
  input slave_mosi;
  input slave_sclk;
  input slave_ss_n;
  input sys_clock;
  input usb_uart_rxd;
  output usb_uart_txd;

  wire [3:0]fnd_com;
  wire [7:0]fnd_data;
  wire master_miso;
  wire master_mosi;
  wire master_sclk;
  wire master_ss_n;
  wire reset;
  wire slave_miso;
  wire slave_mosi;
  wire slave_sclk;
  wire slave_ss_n;
  wire sys_clock;
  wire usb_uart_rxd;
  wire usb_uart_txd;

  spi_design_1 spi_design_1_i
       (.fnd_com(fnd_com),
        .fnd_data(fnd_data),
        .master_miso(master_miso),
        .master_mosi(master_mosi),
        .master_sclk(master_sclk),
        .master_ss_n(master_ss_n),
        .reset(reset),
        .slave_miso(slave_miso),
        .slave_mosi(slave_mosi),
        .slave_sclk(slave_sclk),
        .slave_ss_n(slave_ss_n),
        .sys_clock(sys_clock),
        .usb_uart_rxd(usb_uart_rxd),
        .usb_uart_txd(usb_uart_txd));
endmodule
