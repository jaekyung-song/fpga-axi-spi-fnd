`timescale 1ns / 1ps

module tb_spi_fnd_controller ();

    logic clk;
    logic rst_n;

    // Master internal signals
    logic [7:0] clk_div;
    logic start;
    logic [7:0] tx_data;
    wire  [7:0] rx_data;
    wire busy;
    wire done;

    // SPI signals
    wire sclk;
    wire mosi;
    wire miso;
    wire ss_n;

    // FND signals
    wire [3:0] fnd_com;
    wire [7:0] fnd_data;

    initial clk = 0;
    always #5 clk = ~clk;

    spi_master U_SPI_MASTER (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div),
        .start(start),
        .tx_data(tx_data),
        .rx_data(rx_data),
        .busy(busy),
        .done(done),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n)
    );

    spi_fnd_controller U_SPI_FND_CONTROLLER (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n),
        .fnd_com(fnd_com),
        .fnd_data(fnd_data)
    );

    task spi_send_data(logic [7:0] data);
        @(negedge clk);

        tx_data = data;
        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        wait(done);

        repeat(10) @(negedge clk);

        if (U_SPI_FND_CONTROLLER.w_rx_data !== data)
            $fatal(1, "SPI RX FAIL");

        // FND 전체 자릿수 표시 확인
        repeat(4) begin
            @(fnd_com);
            #10;

            $display("RX = %h, DEC = %0d, COM = %b, SEG = %h",
                     U_SPI_FND_CONTROLLER.w_rx_data,
                     U_SPI_FND_CONTROLLER.w_rx_data,
                     fnd_com,
                     fnd_data);
        end
    endtask

    initial begin
        rst_n   = 0;
        start   = 0;
        tx_data = 0;
        clk_div = 49;

        repeat(5) @(negedge clk);
        rst_n = 1;

        repeat(3) @(negedge clk);

        spi_send_data(8'hAA);
        spi_send_data(8'h55);
        spi_send_data(8'hFF);

        $finish;
    end

    // Simulation Timeout
    initial begin
        #20000000;
        $fatal(1, "Simulation Timeout");
    end

endmodule