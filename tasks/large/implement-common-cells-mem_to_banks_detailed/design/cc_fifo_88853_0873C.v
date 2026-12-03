module cc_fifo_88853_0873C (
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
	parameter [31:0] data_t_data_t_AddrWidth = 0;
	parameter [31:0] data_t_data_t_DataWidth = 0;
	parameter [31:0] data_t_data_t_NumBanks = 0;
	parameter [31:0] data_t_data_t_WUserWidth = 0;
	reg _sv2v_0;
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
	output wire full_o;
	output wire empty_o;
	output wire [UsageWidth - 1:0] usage_o;
	input wire [(((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0:0] data_i;
	input wire push_i;
	output reg [(((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0:0] data_o;
	input wire pop_i;
	localparam [31:0] FifoDepth = (Depth > 0 ? Depth : 1);
	localparam [31:0] PtrWidth = cc_pkg_idx_width(Depth);
	reg gate_clock;
	reg [PtrWidth - 1:0] read_pointer_n;
	reg [PtrWidth - 1:0] read_pointer_q;
	reg [PtrWidth - 1:0] write_pointer_n;
	reg [PtrWidth - 1:0] write_pointer_q;
	reg [UsageWidth - 1:0] status_cnt_n;
	reg [UsageWidth - 1:0] status_cnt_q;
	reg [(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (FifoDepth * ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1)) - 1 : (FifoDepth * (1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0))) + ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) - 1)):(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? 0 : (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)] mem_n;
	reg [(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (FifoDepth * ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1)) - 1 : (FifoDepth * (1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0))) + ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) - 1)):(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? 0 : (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)] mem_q;
	assign usage_o = status_cnt_q;
	generate
		if (Depth == 0) begin : gen_pass_through
			assign empty_o = ~push_i;
			assign full_o = ~pop_i;
		end
		else begin : gen_fifo
			assign full_o = status_cnt_q == FifoDepth[UsageWidth - 1:0];
			assign empty_o = (status_cnt_q == 0) & ~(FallThrough & push_i);
		end
	endgenerate
	always @(*) begin : read_write_comb
		if (_sv2v_0)
			;
		read_pointer_n = read_pointer_q;
		write_pointer_n = write_pointer_q;
		status_cnt_n = status_cnt_q;
		data_o = (Depth == 0 ? data_i : mem_q[(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? 0 : (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) + (read_pointer_q * (((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)))+:(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0))]);
		mem_n = mem_q;
		gate_clock = 1'b1;
		if (push_i && ~full_o) begin
			mem_n[(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? 0 : (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) + (write_pointer_q * (((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)))+:(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0))] = data_i;
			gate_clock = 1'b0;
			if (write_pointer_q == (FifoDepth[PtrWidth - 1:0] - 1))
				write_pointer_n = 1'sb0;
			else
				write_pointer_n = write_pointer_q + 1;
			status_cnt_n = status_cnt_q + 1;
		end
		if (pop_i && ~empty_o) begin
			if (read_pointer_n == (FifoDepth[PtrWidth - 1:0] - 1))
				read_pointer_n = 1'sb0;
			else
				read_pointer_n = read_pointer_q + 1;
			status_cnt_n = status_cnt_q - 1;
		end
		if (((push_i && pop_i) && ~full_o) && ~empty_o)
			status_cnt_n = status_cnt_q;
		if ((FallThrough && (status_cnt_q == 0)) && push_i) begin
			data_o = data_i;
			if (pop_i) begin
				status_cnt_n = status_cnt_q;
				read_pointer_n = read_pointer_q;
				write_pointer_n = write_pointer_q;
			end
		end
	end
	wire clr_or_flush;
	assign clr_or_flush = clr_i || flush_i;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			read_pointer_q <= 1'sb0;
		else if (clr_or_flush)
			read_pointer_q <= 1'sb0;
		else
			read_pointer_q <= read_pointer_n;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			write_pointer_q <= 1'sb0;
		else if (clr_or_flush)
			write_pointer_q <= 1'sb0;
		else
			write_pointer_q <= write_pointer_n;
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			status_cnt_q <= 1'sb0;
		else if (clr_or_flush)
			status_cnt_q <= 1'sb0;
		else
			status_cnt_q <= status_cnt_n;
	function automatic [(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)) - 1:0] sv2v_cast_1A896;
		input reg [(((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0) >= 0 ? (((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 1 : 1 - ((((data_t_data_t_AddrWidth + (data_t_data_t_DataWidth / data_t_data_t_NumBanks)) + ((data_t_data_t_DataWidth / data_t_data_t_NumBanks) / 8)) + data_t_data_t_WUserWidth) + 0)) - 1:0] inp;
		sv2v_cast_1A896 = inp;
	endfunction
	always @(posedge clk_i or negedge rst_ni)
		if (!rst_ni)
			mem_q <= {FifoDepth {sv2v_cast_1A896(1'sb0)}};
		else if (clr_i)
			mem_q <= {FifoDepth {sv2v_cast_1A896(1'sb0)}};
		else if (!gate_clock)
			mem_q <= mem_n;
	initial _sv2v_0 = 0;
endmodule
