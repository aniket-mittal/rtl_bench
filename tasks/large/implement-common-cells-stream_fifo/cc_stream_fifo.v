module cc_stream_fifo (
	clk_i,
	rst_ni,
	clr_i,
	flush_i,
	usage_o,
	data_i,
	valid_i,
	ready_o,
	data_o,
	valid_o,
	ready_i
);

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
	output wire [UsageWidth - 1:0] usage_o;
	input wire [DataWidth - 1:0] data_i;
	input wire valid_i;
	output wire ready_o;
	output wire [DataWidth - 1:0] data_o;
	output wire valid_o;
	input wire ready_i;

	// TODO: implement the module body (see spec.md).

endmodule
