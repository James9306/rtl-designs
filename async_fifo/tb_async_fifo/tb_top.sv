`timescale 1ns / 1ps

module tb_top;

    localparam DATA_WIDTH = 8;
    localparam DEPTH      = 16;

    logic i_wr_clk;
    logic i_rd_clk;

    async_fifo_if #(
        .DATA_WIDTH(DATA_WIDTH)
    ) aif (
        .i_wr_clk (i_wr_clk),
        .i_rd_clk (i_rd_clk)
    );

    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) async_fifo_inst (
        .i_wr_clk  (aif.i_wr_clk),
        .i_rst     (aif.i_rst),
        .i_wr_data (aif.i_wr_data),
        .i_wr_en   (aif.i_wr_en),
        .i_rd_clk  (aif.i_rd_clk),
        .i_rd_en   (aif.i_rd_en),
        .o_rd_data (aif.o_rd_data),
        .o_empty   (aif.o_empty),
        .o_full    (aif.o_full)
    );

    initial begin
        i_wr_clk = 1'b0;
        i_rd_clk = 1'b0;
        aif.i_rst = 1;
        aif.i_wr_en = 0;
        aif.i_wr_data = 0;
        aif.i_rd_en = 0;
        $display("Reset asserted");

        repeat (5) @(posedge i_wr_clk);
        aif.i_rst = 0;
        $display("Reset deasserted");

        // Test sequence
        repeat (2) @(posedge i_wr_clk);
        repeat (2) @(posedge i_rd_clk);

        if (aif.o_empty == 1 && aif.o_full == 0) begin
            $display("PASS: fifo empty after reset");
        end else begin
            $error("FAIL: FIFO flags incorrect after reset");
        end

        #200;
        $finish;
    end

    always #5 i_wr_clk = ~i_wr_clk;  // 100MHz
    always #10 i_rd_clk = ~i_rd_clk; // 50MHz


endmodule 