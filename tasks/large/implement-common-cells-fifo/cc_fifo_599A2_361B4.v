module cc_fifo_599A2_361B4 (
	clk_i,
	rst_ni,
	clr_i,
	flush_i,
	full_o,
	empty_o,
	usage_o,
	data_i,
	push_i,
	data_o,
	pop_i
);

	parameter [31:0] data_t_DataWidth = 9;
	parameter [0:0] FallThrough = 1'b1;
	parameter [31:0] DataWidth = 9;
	parameter [31:0] Depth = 1;
	function automatic [31:0] cc_pkg_idx_width;
		input reg [31:0] num_idx;
		if (num_idx > 32'd1)
			cc_pkg_idx_width = $unsigned($clog2(num_idx));
		else
			cc_pkg_idx_width = 32'd1;
	endfunction
	function automatic [31:0] cc_pkg_cnt_width;
		input reg [31:0] max_cnt;
		cc_pkg_cnt_width = cc_pkg_idx_width(max_cnt + 1);
	endfunction
	localparam [31:0] UsageWidth = cc_pkg_cnt_width(Depth);
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire flush_i;
	output wire full_o;
	output wire empty_o;
	output wire [UsageWidth - 1:0] usage_o;
	input wire [data_t_DataWidth - 1:0] data_i;
	input wire push_i;
	output reg [data_t_DataWidth - 1:0] data_o;
	input wire pop_i;

	// TODO: implement the module body (see spec.md).

endmodule
