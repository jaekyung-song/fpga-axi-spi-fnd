`timescale 1ns / 1ps

module spi_slave (
    input  wire       clk,
    input  wire       rst_n,
    // internal signals
    input  wire [7:0] tx_data,
    output wire [7:0] rx_data,
    output wire       busy,
    output wire       done,
    // external port
    input  wire       sclk,
    input  wire       mosi,
    output wire       miso,
    input  wire       ss_n
);

    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3;

    reg [1:0] state;
    reg busy_r, done_r, miso_r;
    reg [7:0] tx_shift_reg, rx_shift_reg;
    reg [7:0] rx_data_r;
    reg [2:0] bit_cnt;

    reg sclk_meta, sclk_sync, sclk_prev;
    reg ss_meta, ss_sync;
    reg mosi_meta, mosi_sync;

    wire sclk_posedge;
    wire sclk_negedge;

    assign busy    = busy_r;
    assign done    = done_r;
    assign miso    = miso_r;
    assign rx_data = rx_data_r;

    // Edge Detection
    assign sclk_posedge = sclk_sync & ~sclk_prev;
    assign sclk_negedge = ~sclk_sync & sclk_prev;

    // Synchronizer
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            sclk_meta <= 1'b0;
            sclk_sync <= 1'b0;
            sclk_prev <= 1'b0;

            ss_meta   <= 1'b1;
            ss_sync   <= 1'b1;

            mosi_meta <= 1'b0;
            mosi_sync <= 1'b0;
        end else begin
            sclk_meta <= sclk;
            sclk_sync <= sclk_meta;
            sclk_prev <= sclk_sync;

            ss_meta   <= ss_n;
            ss_sync   <= ss_meta;

            mosi_meta <= mosi;
            mosi_sync <= mosi_meta;
        end
    end

    // FSM
    always @(posedge clk, negedge rst_n) begin
        if (!rst_n) begin
            state        <= IDLE;
            busy_r       <= 1'b0;
            done_r       <= 1'b0;
            miso_r       <= 1'b1;
            tx_shift_reg <= 0;
            rx_shift_reg <= 0;
            rx_data_r    <= 0;
            bit_cnt      <= 0;
        end else begin
            case (state)

                IDLE: begin
                    busy_r <= 1'b0;
                    done_r <= 1'b0;
                    miso_r <= 1'b1;

                    if (!ss_sync) begin
                        state        <= START;
                        busy_r       <= 1'b1;
                        tx_shift_reg <= tx_data;
                        rx_shift_reg <= 0;
                        bit_cnt      <= 0;
                    end
                end

                START: begin
                    if (ss_sync) begin
                        state  <= IDLE;
                        busy_r <= 1'b0;
                    end else begin
                        state        <= DATA;
                        miso_r       <= tx_shift_reg[7];
                        tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                    end
                end

                DATA: begin
                    if (ss_sync) begin
                        state  <= IDLE;
                        busy_r <= 1'b0;
                    end else begin

                        // 수신 구간
                        if (sclk_posedge) begin
                            rx_shift_reg <= {rx_shift_reg[6:0], mosi_sync};

                            if (bit_cnt == 7) begin
                                state     <= STOP;
                                rx_data_r <= {rx_shift_reg[6:0], mosi_sync};
                            end else begin
                                bit_cnt <= bit_cnt + 1;
                            end
                        end

                        // 송신 구간
                        if (sclk_negedge) begin
                            miso_r       <= tx_shift_reg[7];
                            tx_shift_reg <= {tx_shift_reg[6:0], 1'b0};
                        end

                    end
                end

                STOP: begin
                    if (ss_sync) begin
                        state  <= IDLE;
                        busy_r <= 1'b0;
                        done_r <= 1'b1;
                        miso_r <= 1'b1;
                    end
                end

                default: begin
                    state <= IDLE;
                end

            endcase
        end
    end

endmodule