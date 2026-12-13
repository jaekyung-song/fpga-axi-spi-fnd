`timescale 1ns / 1ps

module tb_axi_spi ();

    logic s00_axi_aclk;
    logic s00_axi_aresetn;

    logic [3:0] s00_axi_awaddr;
    logic [2:0] s00_axi_awprot;
    logic s00_axi_awvalid;
    wire  s00_axi_awready;

    logic [31:0] s00_axi_wdata;
    logic [3:0] s00_axi_wstrb;
    logic s00_axi_wvalid;
    wire  s00_axi_wready;

    wire [1:0] s00_axi_bresp;
    wire s00_axi_bvalid;
    logic s00_axi_bready;

    logic [3:0] s00_axi_araddr;
    logic [2:0] s00_axi_arprot;
    logic s00_axi_arvalid;
    wire  s00_axi_arready;

    wire [31:0] s00_axi_rdata;
    wire [1:0] s00_axi_rresp;
    wire s00_axi_rvalid;
    logic s00_axi_rready;

    wire sclk;
    wire mosi;
    wire miso;
    wire ss_n;

    assign miso = mosi;

    logic [31:0] read_data;

    localparam SR  = 4'h0;
    localparam TDR = 4'h4;
    localparam RDR = 4'h8;
    localparam BRR = 4'hC;

    initial s00_axi_aclk = 0;
    always #5 s00_axi_aclk = ~s00_axi_aclk;

    spi_v1_0 dut (.*);

    task AXI_WriteData(
        logic [3:0] addr,
        logic [31:0] data
    );
        @(negedge s00_axi_aclk);

        s00_axi_awaddr  = addr;
        s00_axi_awvalid = 1'b1;
        s00_axi_wdata   = data;
        s00_axi_wstrb   = 4'b1111;
        s00_axi_wvalid  = 1'b1;

        do begin
            @(posedge s00_axi_aclk);
        end while (!(s00_axi_awready && s00_axi_wready));

        @(negedge s00_axi_aclk);

        s00_axi_awvalid = 1'b0;
        s00_axi_wvalid  = 1'b0;
        s00_axi_bready  = 1'b1;

        do begin
            @(posedge s00_axi_aclk);
        end while (!s00_axi_bvalid);

        if (s00_axi_bresp !== 2'b00)
            $fatal(1, "AXI WRITE FAIL");

        @(negedge s00_axi_aclk);
        s00_axi_bready = 1'b0;

    endtask

    task AXI_ReadData(
        logic [3:0] addr,
        output logic [31:0] data
    );
        @(negedge s00_axi_aclk);

        s00_axi_araddr  = addr;
        s00_axi_arvalid = 1'b1;

        do begin
            @(posedge s00_axi_aclk);
        end while (!s00_axi_arready);

        @(negedge s00_axi_aclk);

        s00_axi_arvalid = 1'b0;
        s00_axi_rready  = 1'b1;

        do begin
            @(posedge s00_axi_aclk);
        end while (!s00_axi_rvalid);

        data = s00_axi_rdata;

        if (s00_axi_rresp !== 2'b00)
            $fatal(1, "AXI READ FAIL");

        @(negedge s00_axi_aclk);
        s00_axi_rready = 1'b0;

    endtask

    task spi_send_data(logic [7:0] data);

        AXI_WriteData(TDR, {24'b0, data});

        AXI_ReadData(TDR, read_data);

        if (read_data !== {24'b0, data})
            $fatal(1, "TDR FAIL");

        // SPI Receive Complete
        do begin
            AXI_ReadData(SR, read_data);
        end while (read_data[0] || !read_data[1]);

        AXI_ReadData(RDR, read_data);

        if (read_data === {24'b0, data}) begin
            $display("PASS : TX = %h, RX = %h",
                     data, read_data[7:0]);
        end else begin
            $fatal(1, "FAIL : TX = %h, RX = %h",
                   data, read_data[7:0]);
        end

        // RX_FLAG Clear
        AXI_ReadData(SR, read_data);

        if (read_data[1] !== 1'b0)
            $fatal(1, "RX_FLAG CLEAR FAIL");

    endtask

    initial begin

        s00_axi_aresetn  = 0;

        s00_axi_awaddr   = 0;
        s00_axi_awprot   = 0;
        s00_axi_awvalid  = 0;

        s00_axi_wdata    = 0;
        s00_axi_wstrb    = 0;
        s00_axi_wvalid   = 0;

        s00_axi_bready   = 0;

        s00_axi_araddr   = 0;
        s00_axi_arprot   = 0;
        s00_axi_arvalid  = 0;

        s00_axi_rready   = 0;

        repeat(5) @(negedge s00_axi_aclk);
        s00_axi_aresetn = 1;

        repeat(3) @(negedge s00_axi_aclk);

        AXI_ReadData(SR, read_data);

        if (read_data !== 32'd0)
            $fatal(1, "SR RESET FAIL");

        AXI_ReadData(BRR, read_data);

        if (read_data !== 32'd49)
            $fatal(1, "BRR RESET FAIL");

        // SCLK = 1MHz
        AXI_WriteData(BRR, 32'd49);

        $display("SCLK = 1MHz");

        spi_send_data(8'hAA);
        spi_send_data(8'h55);

            // SCLK = 10MHz
        AXI_WriteData(BRR, 32'd4);
        AXI_ReadData(BRR, read_data);

        if (read_data !== 32'd4)
            $fatal(1, "BRR WRITE FAIL");

        $display("SCLK = 10MHz");

        spi_send_data(8'h96);
        spi_send_data(8'h3D);

        $display("ALL TEST PASS");

        #3000;
        $finish;

    end

    initial begin
        #100000;
        $fatal(1, "Simulation Timeout");
    end

endmodule