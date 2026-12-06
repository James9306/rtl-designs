`timescale 1ns / 1ps

interface async_fifo_if #(
    parameter DATA_WIDTH = 8
)(
    input logic i_wr_clk,
    input logic i_rd_clk
);
    logic                  i_rst = 1'b1;
	logic [DATA_WIDTH-1:0] i_wr_data = '0;
	logic                  i_wr_en = 1'b0;
	logic                  i_rd_en = 1'b0;
	logic [DATA_WIDTH-1:0] o_rd_data;
	logic                  o_empty;
	logic                  o_full;

	clocking cb_wr @(posedge i_wr_clk);
		default input #1step output #1; 
		output i_rst, i_wr_data, i_wr_en;
		input o_full;
	endclocking

	clocking cb_rd @(posedge i_rd_clk);
		default input #1step output #1; 
		output i_rd_en;
		input o_rd_data, o_empty;
	endclocking

endinterface