module cc_spill_register_flushable_FD9DE_16571 (
	clk_i,
	rst_ni,
	clr_i,
	valid_i,
	flush_i,
	ready_o,
	data_i,
	valid_o,
	ready_i,
	data_o
);
	parameter [31:0] data_t_data_t_IdxWidth = 0;
	parameter [31:0] data_t_data_t_payload_t_DataWidth = 0;
	parameter [31:0] data_t_data_t_payload_t_IdxWidth = 0;
	parameter integer data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D = 0;
	parameter [0:0] Bypass = 1'b0;
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire valid_i;
	input wire flush_i;
	output wire ready_o;
	input wire [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] data_i;
	output wire valid_o;
	input wire ready_i;
	output wire [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] data_o;
	function automatic [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] sv2v_cast_3F053;
		input reg [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] inp;
		sv2v_cast_3F053 = inp;
	endfunction
	generate
		if (Bypass) begin : gen_bypass
			assign valid_o = valid_i;
			assign ready_o = ready_i;
			assign data_o = data_i;
		end
		else begin : gen_spill_reg
			reg [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] a_data_q;
			reg a_full_q;
			wire a_fill;
			wire a_drain;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					a_data_q <= sv2v_cast_3F053(1'sb0);
				else if (clr_i)
					a_data_q <= sv2v_cast_3F053(1'sb0);
				else if (a_fill)
					a_data_q <= data_i;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					a_full_q <= 1'sb0;
				else if (clr_i)
					a_full_q <= 1'sb0;
				else if (a_fill || a_drain)
					a_full_q <= a_fill;
			reg [(((data_t_data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D + data_t_data_t_payload_t_DataWidth) + data_t_data_t_payload_t_IdxWidth) + data_t_data_t_IdxWidth) - 1:0] b_data_q;
			reg b_full_q;
			wire b_fill;
			wire b_drain;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					b_data_q <= sv2v_cast_3F053(1'sb0);
				else if (clr_i)
					b_data_q <= sv2v_cast_3F053(1'sb0);
				else if (b_fill)
					b_data_q <= a_data_q;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					b_full_q <= 1'sb0;
				else if (clr_i)
					b_full_q <= 1'sb0;
				else if (b_fill || b_drain)
					b_full_q <= b_fill;
			assign a_fill = (valid_i && ready_o) && !flush_i;
			assign a_drain = (a_full_q && !b_full_q) || flush_i;
			assign b_fill = (a_drain && !ready_i) && !flush_i;
			assign b_drain = (b_full_q && ready_i) || flush_i;
			assign ready_o = !a_full_q || !b_full_q;
			assign valid_o = a_full_q | b_full_q;
			assign data_o = (b_full_q ? b_data_q : a_data_q);
		end
	endgenerate
endmodule
