module cc_spill_register_50665_B4A32 (
	clk_i,
	rst_ni,
	clr_i,
	valid_i,
	ready_o,
	data_i,
	valid_o,
	ready_i,
	data_o
);
	parameter [31:0] data_t_IdxWidth = 0;
	parameter [31:0] data_t_payload_t_DataWidth = 0;
	parameter [31:0] data_t_payload_t_IdxWidth = 0;
	parameter integer data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D = 0;
	parameter [0:0] Bypass = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire valid_i;
	output wire ready_o;
	input wire [(((data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_payload_t_DataWidth) + data_t_payload_t_IdxWidth) + data_t_IdxWidth) - 1:0] data_i;
	output wire valid_o;
	input wire ready_i;
	output wire [(((data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_payload_t_DataWidth) + data_t_payload_t_IdxWidth) + data_t_IdxWidth) - 1:0] data_o;
	cc_spill_register_flushable_FD9DE_16571 #(
		.data_t_data_t_IdxWidth(data_t_IdxWidth),
		.data_t_data_t_payload_t_DataWidth(data_t_payload_t_DataWidth),
		.data_t_data_t_payload_t_IdxWidth(data_t_payload_t_IdxWidth),
		.data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D(data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D),
		.Bypass(Bypass)
	) spill_register_flushable_i(
		.clk_i(clk_i),
		.rst_ni(rst_ni),
		.clr_i(clr_i),
		.valid_i(valid_i),
		.flush_i(1'b0),
		.ready_o(ready_o),
		.data_i(data_i),
		.valid_o(valid_o),
		.ready_i(ready_i),
		.data_o(data_o)
	);
endmodule
