module cc_stream_fifo_2084E_2BA2C (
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
	parameter [31:0] data_t_AddrWidth = 0;
	parameter [31:0] data_t_DataWidth = 0;
	parameter [31:0] data_t_NumBanks = 0;
	parameter [31:0] data_t_WUserWidth = 0;
	parameter [0:0] FallThrough = 1'b0;
	parameter [31:0] DataWidth = 32;
	parameter [31:0] Depth = 8;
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
	input wire [(((data_t_AddrWidth + (data_t_DataWidth / data_t_NumBanks)) + ((data_t_DataWidth / data_t_NumBanks) / 8)) + data_t_WUserWidth) + 0:0] data_i;
	input wire valid_i;
	output wire ready_o;
	output wire [(((data_t_AddrWidth + (data_t_DataWidth / data_t_NumBanks)) + ((data_t_DataWidth / data_t_NumBanks) / 8)) + data_t_WUserWidth) + 0:0] data_o;
	output wire valid_o;
	input wire ready_i;
	wire push;
	wire pop;
	wire empty;
	wire full;
	assign push = valid_i & ~full;
	assign pop = ready_i & ~empty;
	assign ready_o = ~full;
	assign valid_o = ~empty;
	cc_fifo_88853_0873C #(
		.data_t_data_t_AddrWidth(data_t_AddrWidth),
		.data_t_data_t_DataWidth(data_t_DataWidth),
		.data_t_data_t_NumBanks(data_t_NumBanks),
		.data_t_data_t_WUserWidth(data_t_WUserWidth),
		.FallThrough(FallThrough),
		.DataWidth(DataWidth),
		.Depth(Depth)
	) fifo_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.clr_i(clr_i),
		.flush_i(flush_i),
		.full_o(full),
		.empty_o(empty),
		.usage_o(usage_o),
		.data_i(data_i),
		.push_i(push),
		.data_o(data_o),
		.pop_i(pop)
	);
endmodule
