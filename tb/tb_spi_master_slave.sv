`timescale 1ns / 1ps

module tb_spi_master_slave ();

    logic clk;
    logic rst_n;

    // Master internal signals
    logic [7:0] clk_div;
    logic start;
    logic [7:0] master_tx_data;
    logic [7:0] master_rx_data;
    logic master_busy;
    logic master_done;

    // Slave internal signals
    logic [7:0] slave_tx_data;
    logic [7:0] slave_rx_data;
    logic slave_busy;
    logic slave_done;

    // SPI signals
    wire sclk;
    wire mosi;
    wire miso;
    wire ss_n;

    initial clk = 0;
    always #5 clk = ~clk;

    // SPI Master
    spi_master u_master (
        .clk(clk),
        .rst_n(rst_n),
        .clk_div(clk_div),
        .start(start),
        .tx_data(master_tx_data),
        .rx_data(master_rx_data),
        .busy(master_busy),
        .done(master_done),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n)
    );

    // SPI Slave
    spi_slave u_slave (
        .clk(clk),
        .rst_n(rst_n),
        .tx_data(slave_tx_data),
        .rx_data(slave_rx_data),
        .busy(slave_busy),
        .done(slave_done),
        .sclk(sclk),
        .mosi(mosi),
        .miso(miso),
        .ss_n(ss_n)
    );

    task spi_send_data(logic [7:0] master_data, logic [7:0] slave_data);
        @(negedge clk);

        master_tx_data = master_data;
        slave_tx_data = slave_data;

        start = 1'b1;

        @(negedge clk);
        start = 1'b0;

        wait (master_done);
        wait (slave_done);

        @(negedge clk);

        if ((master_rx_data === slave_data) &&
            (slave_rx_data === master_data)) begin

            $display("PASS : MASTER RX = %h, SLAVE RX = %h", master_rx_data,
                     slave_rx_data);

        end else begin

            $error("FAIL : MASTER RX = %h, SLAVE RX = %h", master_rx_data,
                   slave_rx_data);

        end

        repeat (10) @(negedge clk);

    endtask

    initial begin
        rst_n          = 0;
        start          = 0;
        clk_div        = 49;
        master_tx_data = 0;
        slave_tx_data  = 0;

        repeat (5) @(negedge clk);
        rst_n = 1;

        repeat (3) @(negedge clk);

        // 1MHz Test
        clk_div = 49;

        spi_send_data(8'haa, 8'h55);
        spi_send_data(8'h96, 8'h3d);

        // 10MHz Test
        clk_div = 4;

        spi_send_data(8'haa, 8'h55);
        spi_send_data(8'h96, 8'h3d);

        #1000;
        $finish;
    end

    // Simulation Timeout
    initial begin
        #100000;
        $fatal(1, "Simulation Timeout");
    end

endmodule
