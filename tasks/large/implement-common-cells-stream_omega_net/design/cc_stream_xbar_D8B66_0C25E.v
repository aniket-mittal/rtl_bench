module cc_stream_xbar_D8B66_0C25E (
	clk_i,
	rst_ni,
	clr_i,
	clr_arb_i,
	rr_i,
	data_i,
	sel_i,
	valid_i,
	ready_o,
	data_o,
	idx_o,
	valid_o,
	ready_i
);
	parameter [31:0] payload_t_DataWidth = 0;
	parameter [31:0] payload_t_IdxWidth = 0;
	parameter integer payload_t_i_stream_xbar_sv2v_pfunc_7505D = 0;
	reg _sv2v_0;
	parameter [31:0] NumInp = 32'd1;
	parameter [31:0] NumOut = 32'd1;
	parameter [31:0] DataWidth = 32'd1;
	parameter [0:0] OutSpillReg = 1'b0;
	parameter [0:0] ExtPrio = 1'b0;
	parameter [0:0] AxiVldRdy = 1'b1;
	parameter [0:0] LockIn = 1'b1;
	parameter [((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) - 1:0] AxiVldMask = 1'sb1;
	localparam [31:0] SelWidth = (NumOut > 32'd1 ? $unsigned($clog2(NumOut)) : 32'd1);
	localparam [31:0] IdxWidth = (NumInp > 32'd1 ? $unsigned($clog2(NumInp)) : 32'd1);
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire clr_arb_i;
	input wire [(NumOut * IdxWidth) - 1:0] rr_i;
	input wire [(NumInp * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)) - 1:0] data_i;
	input wire [(NumInp * SelWidth) - 1:0] sel_i;
	input wire [NumInp - 1:0] valid_i;
	output wire [NumInp - 1:0] ready_o;
	output reg [(NumOut * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)) - 1:0] data_o;
	output reg [(NumOut * IdxWidth) - 1:0] idx_o;
	output wire [NumOut - 1:0] valid_o;
	input wire [NumOut - 1:0] ready_i;
	wire [(NumInp * NumOut) - 1:0] inp_valid;
	wire [(NumInp * NumOut) - 1:0] inp_ready;
	wire [((NumOut * NumInp) * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)) - 1:0] out_data;
	wire [(NumOut * NumInp) - 1:0] out_valid;
	wire [(NumOut * NumInp) - 1:0] out_ready;
	genvar _gv_i_8;
	generate
		for (_gv_i_8 = 0; $unsigned(_gv_i_8) < NumInp; _gv_i_8 = _gv_i_8 + 1) begin : gen_inps
			localparam i = _gv_i_8;
			cc_stream_demux #(.NumOup(NumOut)) i_stream_demux(
				.inp_valid_i(valid_i[i]),
				.inp_ready_o(ready_o[i]),
				.oup_sel_i(sel_i[i * SelWidth+:SelWidth]),
				.oup_valid_o(inp_valid[i * NumOut+:NumOut]),
				.oup_ready_i(inp_ready[i * NumOut+:NumOut])
			);
			genvar _gv_j_4;
			for (_gv_j_4 = 0; $unsigned(_gv_j_4) < NumOut; _gv_j_4 = _gv_j_4 + 1) begin : gen_cross
				localparam j = _gv_j_4;
				assign out_data[((j * NumInp) + i) * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)+:(payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth] = data_i[i * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)+:(payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth];
				assign out_valid[(j * NumInp) + i] = inp_valid[(i * NumOut) + j];
				assign inp_ready[(i * NumOut) + j] = out_ready[(j * NumInp) + i];
			end
		end
	endgenerate
	genvar _gv_j_5;
	generate
		for (_gv_j_5 = 0; $unsigned(_gv_j_5) < NumOut; _gv_j_5 = _gv_j_5 + 1) begin : gen_outs
			localparam j = _gv_j_5;
			wire [(((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + IdxWidth) - 1:0] arb;
			wire arb_valid;
			wire arb_ready;
			cc_rr_arb_tree_4C80B_73486 #(
				.data_t_payload_t_DataWidth(payload_t_DataWidth),
				.data_t_payload_t_IdxWidth(payload_t_IdxWidth),
				.data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D(payload_t_i_stream_xbar_sv2v_pfunc_7505D),
				.NumIn(NumInp),
				.ExtPrio(ExtPrio),
				.AxiVldRdy(AxiVldRdy),
				.LockIn(LockIn)
			) i_rr_arb_tree(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_arb_i || clr_i),
				.rr_i(rr_i[j * IdxWidth+:IdxWidth]),
				.req_i(out_valid[j * NumInp+:NumInp]),
				.gnt_o(out_ready[j * NumInp+:NumInp]),
				.data_i(out_data[((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) * (j * NumInp)+:((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) * NumInp]),
				.req_o(arb_valid),
				.gnt_i(arb_ready),
				.data_o(arb[((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)-:((((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)) >= (IdxWidth + 0) ? ((((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)) - (IdxWidth + 0)) + 1 : ((IdxWidth + 0) - (((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1))) + 1)]),
				.idx_o(arb[IdxWidth - 1-:IdxWidth])
			);
			wire [(((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + IdxWidth) - 1:0] spill;
			cc_spill_register_50665_B4A32 #(
				.data_t_IdxWidth(IdxWidth),
				.data_t_payload_t_DataWidth(payload_t_DataWidth),
				.data_t_payload_t_IdxWidth(payload_t_IdxWidth),
				.data_t_payload_t_i_stream_xbar_sv2v_pfunc_7505D(payload_t_i_stream_xbar_sv2v_pfunc_7505D),
				.Bypass(!OutSpillReg)
			) i_spill_register(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_i),
				.valid_i(arb_valid),
				.ready_o(arb_ready),
				.data_i(arb),
				.valid_o(valid_o[j]),
				.ready_i(ready_i[j]),
				.data_o(spill)
			);
			always @(*) begin
				if (_sv2v_0)
					;
				data_o[j * ((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth)+:(payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth] = spill[((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)-:((((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)) >= (IdxWidth + 0) ? ((((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1)) - (IdxWidth + 0)) + 1 : ((IdxWidth + 0) - (((payload_t_i_stream_xbar_sv2v_pfunc_7505D + payload_t_DataWidth) + payload_t_IdxWidth) + (IdxWidth - 1))) + 1)];
				idx_o[j * IdxWidth+:IdxWidth] = spill[IdxWidth - 1-:IdxWidth];
			end
		end
	endgenerate
	genvar _gv_i_9;
	generate
		if (AxiVldRdy) begin : gen_handshake_assertions
			genvar _gv_i_10;
			genvar _gv_i_11;
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
