`timescale 1ns / 1ps

module tb_top;

    localparam DATA_WIDTH = 8;
    localparam DEPTH      = 16;

    logic i_wr_clk = 1'b0;
    logic i_rd_clk = 1'b0;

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
        logic [DATA_WIDTH-1:0] dout;

        reset_fifo();
        if (aif.cb_rd.o_empty !== 1 || aif.cb_wr.o_full !== 0)
            $error("Flags wrong after reset: empty=%b full=%b", aif.cb_rd.o_empty, aif.cb_wr.o_full);

        write_fifo(8'hAA); write_fifo(8'hBB); write_fifo(8'hCC);
        read_fifo(dout); if (dout !== 8'hAA) $error("FAIL: Expected 8'hAA, got %h", dout);
        read_fifo(dout); if (dout !== 8'hBB) $error("FAIL: Expected 8'hBB, got %h", dout);
        read_fifo(dout); if (dout !== 8'hCC) $error("FAIL: Expected 8'hCC, got %h", dout);
        $display("Finished");
        $finish;
    end

    always #5 i_wr_clk = ~i_wr_clk;  // 100MHz
    always #10 i_rd_clk = ~i_rd_clk; // 50MHz

    task automatic write_fifo(input logic [DATA_WIDTH-1:0] din);
        do @(aif.cb_wr);
        while (aif.cb_wr.o_full == 1);
        aif.cb_wr.i_wr_data <= din;
        aif.cb_wr.i_wr_en <= 1'b1;
        @(aif.cb_wr);
        aif.cb_wr.i_wr_en <= 1'b0;  
    endtask

    task automatic read_fifo(output logic [DATA_WIDTH-1:0] dout);
        do @(aif.cb_rd);
        while (aif.cb_rd.o_empty == 1);
        aif.cb_rd.i_rd_en <= 1'b1;
        @(aif.cb_rd);
        aif.cb_rd.i_rd_en <= 1'b0;
        @(aif.cb_rd);
        dout = aif.cb_rd.o_rd_data;
    endtask

    task automatic reset_fifo();
        @(aif.cb_wr);
        aif.cb_wr.i_rst <= 1'b1;
        aif.cb_wr.i_wr_en <= 1'b0;
        @(aif.cb_rd);
        aif.cb_rd.i_rd_en <= 1'b0;
        repeat (3) @(aif.cb_wr);
        aif.cb_wr.i_rst <= 1'b0;
        repeat (3) @(aif.cb_rd);
    endtask


endmodule 