`timescale 1ns / 1ps

module spi_fnd_controller (
    input  wire       clk,
    input  wire       rst_n,
    // SPI signals
    input  wire       sclk,
    input  wire       mosi,
    output wire       miso,
    input  wire       ss_n,
    // FND signals
    output wire [3:0] fnd_com,
    output wire [7:0] fnd_data
);

    wire [7:0] w_rx_data;
    wire w_busy, w_done;

    spi_slave U_SPI_SLAVE (
        .clk(clk),
        .rst_n(rst_n),
        .tx_data(8'h00),
        .rx_data(w_rx_data),
        .busy(w_busy),
        .done(w_done),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n)
    );

    fnd_controller U_FND_CONTROLLER (
        .clk(clk),
        .reset(~rst_n),
        .fnd_in(w_rx_data),
        .fnd_com(fnd_com),
        .fnd_data(fnd_data)
    );

endmodule