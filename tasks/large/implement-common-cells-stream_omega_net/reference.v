module cc_stream_omega_net (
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
	parameter [31:0] NumInp = 32'd1;
	parameter [31:0] NumOut = 32'd1;
	parameter [31:0] Radix = 32'd2;
	parameter [31:0] DataWidth = 32'd1;
	parameter [0:0] SpillReg = 1'b0;
	parameter [0:0] ExtPrio = 1'b0;
	parameter [0:0] AxiVldRdy = 1'b1;
	parameter [0:0] LockIn = 1'b1;
	parameter [DataWidth - 1:0] AxiVldMask = 1'sb1;
	localparam [31:0] SelWidth = (NumOut > 32'd1 ? $unsigned($clog2(NumOut)) : 32'd1);
	localparam [31:0] IdxWidth = (NumInp > 32'd1 ? $unsigned($clog2(NumInp)) : 32'd1);
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire clr_arb_i;
	input wire [(NumOut * IdxWidth) - 1:0] rr_i;
	input wire [(NumInp * DataWidth) - 1:0] data_i;
	input wire [(NumInp * SelWidth) - 1:0] sel_i;
	input wire [NumInp - 1:0] valid_i;
	output wire [NumInp - 1:0] ready_o;
	output wire [(NumOut * DataWidth) - 1:0] data_o;
	output wire [(NumOut * IdxWidth) - 1:0] idx_o;
	output wire [NumOut - 1:0] valid_o;
	input wire [NumOut - 1:0] ready_i;
	function automatic [63:0] cc_pkg_ceil_div;
		input reg [63:0] dividend;
		input reg [63:0] divisor;
		reg [63:0] quotient;
		begin
			quotient = 0;
			quotient = dividend / divisor;
			if ((dividend % divisor) != 0)
				quotient = quotient + 1;
			cc_pkg_ceil_div = quotient;
		end
	endfunction
	function automatic [IdxWidth - 1:0] sv2v_cast_BCC4E;
		input reg [IdxWidth - 1:0] inp;
		sv2v_cast_BCC4E = inp;
	endfunction
	function automatic [DataWidth - 1:0] sv2v_cast_9719B;
		input reg [DataWidth - 1:0] inp;
		sv2v_cast_9719B = inp;
	endfunction
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;
		sv2v_cast_32 = inp;
	endfunction
	generate
		if ((NumInp <= Radix) && (NumOut <= Radix)) begin : gen_degenerate_omega_net
			cc_stream_xbar_C7377_AA1FF #(
				.payload_t_DataWidth(DataWidth),
				.NumInp(NumInp),
				.NumOut(NumOut),
				.OutSpillReg(SpillReg),
				.ExtPrio(ExtPrio),
				.AxiVldRdy(AxiVldRdy),
				.LockIn(LockIn)
			) i_stream_xbar(
				.clk_i(clk_i),
				.rst_ni(rst_ni),
				.clr_i(clr_i),
				.clr_arb_i(clr_arb_i),
				.rr_i(rr_i),
				.data_i(data_i),
				.sel_i(sel_i),
				.valid_i(valid_i),
				.ready_o(ready_o),
				.data_o(data_o),
				.idx_o(idx_o),
				.valid_o(valid_o),
				.ready_i(ready_i)
			);
		end
		else begin : gen_omega_net
			localparam [31:0] NumLanes = (NumOut > NumInp ? $unsigned(Radix ** cc_pkg_ceil_div($clog2(NumOut), $clog2(Radix))) : $unsigned(Radix ** cc_pkg_ceil_div($clog2(NumInp), $clog2(Radix))));
			localparam [31:0] NumLevels = $unsigned((($clog2(NumLanes) + $clog2(Radix)) - 1) / $clog2(Radix));
			localparam [31:0] NumRouters = NumLanes / Radix;
			localparam [31:0] SelW = $unsigned($clog2(Radix));
			initial begin : proc_selw
				$display("SelW is:    %0d", SelW);
				$display("SelDstW is: %0d", $clog2(NumLanes));
			end
			wire [(((NumLevels * NumRouters) * Radix) * (($clog2(NumLanes) + DataWidth) + IdxWidth)) - 1:0] inp_router_data;
			wire [((NumLevels * NumRouters) * Radix) - 1:0] inp_router_valid;
			wire [((NumLevels * NumRouters) * Radix) - 1:0] inp_router_ready;
			wire [(((NumLevels * NumRouters) * Radix) * (($clog2(NumLanes) + DataWidth) + IdxWidth)) - 1:0] out_router_data;
			wire [((NumLevels * NumRouters) * Radix) - 1:0] out_router_valid;
			wire [((NumLevels * NumRouters) * Radix) - 1:0] out_router_ready;
			genvar _gv_i_2;
			for (_gv_i_2 = 0; $unsigned(_gv_i_2) < (NumLevels - 1); _gv_i_2 = _gv_i_2 + 1) begin : gen_shuffle_levels
				localparam i = _gv_i_2;
				genvar _gv_j_2;
				for (_gv_j_2 = 0; $unsigned(_gv_j_2) < NumRouters; _gv_j_2 = _gv_j_2 + 1) begin : gen_shuffle_routers
					localparam j = _gv_j_2;
					genvar _gv_k_2;
					for (_gv_k_2 = 0; $unsigned(_gv_k_2) < Radix; _gv_k_2 = _gv_k_2 + 1) begin : gen_shuffle_radix
						localparam k = _gv_k_2;
						localparam [31:0] IdxLane = (Radix * j) + k;
						assign inp_router_data[(((((i + 1) * NumRouters) + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)) * (($clog2(NumLanes) + DataWidth) + IdxWidth)+:($clog2(NumLanes) + DataWidth) + IdxWidth] = out_router_data[((((i * NumRouters) + j) * Radix) + k) * (($clog2(NumLanes) + DataWidth) + IdxWidth)+:($clog2(NumLanes) + DataWidth) + IdxWidth];
						assign inp_router_valid[((((i + 1) * NumRouters) + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)] = out_router_valid[(((i * NumRouters) + j) * Radix) + k];
						assign out_router_ready[(((i * NumRouters) + j) * Radix) + k] = inp_router_ready[((((i + 1) * NumRouters) + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)];
						if (i == 0) begin : gen_shuffle_inp
							if ((NumLanes - IdxLane) <= NumInp) begin : gen_inp_ports
								localparam [31:0] IdxInp = (NumLanes - IdxLane) - 32'd1;
								function automatic [$clog2(NumLanes) - 1:0] sv2v_cast_FFD16;
									input reg [$clog2(NumLanes) - 1:0] inp;
									sv2v_cast_FFD16 = inp;
								endfunction
								assign inp_router_data[(((0 + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)) * (($clog2(NumLanes) + DataWidth) + IdxWidth)+:($clog2(NumLanes) + DataWidth) + IdxWidth] = {sv2v_cast_FFD16(sel_i[IdxInp * SelWidth+:SelWidth]), sv2v_cast_9719B(data_i[IdxInp * DataWidth+:DataWidth]), sv2v_cast_BCC4E(sv2v_cast_BCC4E(IdxInp))};
								assign inp_router_valid[((0 + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)] = valid_i[IdxInp];
								assign ready_o[IdxInp] = inp_router_ready[((0 + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)];
							end
							else begin : gen_tie_off
								function automatic [$clog2(NumLanes) - 1:0] sv2v_cast_FFD16;
									input reg [$clog2(NumLanes) - 1:0] inp;
									sv2v_cast_FFD16 = inp;
								endfunction
								assign inp_router_data[(((0 + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)) * (($clog2(NumLanes) + DataWidth) + IdxWidth)+:($clog2(NumLanes) + DataWidth) + IdxWidth] = {sv2v_cast_FFD16(1'sb0), sv2v_cast_9719B(1'sb0), sv2v_cast_BCC4E(1'sb0)};
								assign inp_router_valid[((0 + (IdxLane % NumRouters)) * Radix) + (IdxLane / NumRouters)] = 1'b0;
							end
						end
					end
				end
			end
			genvar _gv_i_3;
			for (_gv_i_3 = 0; $unsigned(_gv_i_3) < NumLevels; _gv_i_3 = _gv_i_3 + 1) begin : gen_router_levels
				localparam i = _gv_i_3;
				genvar _gv_j_3;
				for (_gv_j_3 = 0; $unsigned(_gv_j_3) < NumRouters; _gv_j_3 = _gv_j_3 + 1) begin : gen_routers
					localparam j = _gv_j_3;
					wire [(Radix * SelW) - 1:0] sel_router;
					genvar _gv_k_3;
					for (_gv_k_3 = 0; $unsigned(_gv_k_3) < Radix; _gv_k_3 = _gv_k_3 + 1) begin : gen_router_sel
						localparam k = _gv_k_3;
						assign sel_router[k * SelW+:SelW] = inp_router_data[(((((i * NumRouters) + j) * Radix) + k) * (($clog2(NumLanes) + DataWidth) + IdxWidth)) + (($clog2(NumLanes) + (DataWidth + (IdxWidth - 1))) - (($clog2(NumLanes) - 1) - (SelW * ((NumLevels - i) - 1))))+:SelW];
					end
					localparam integer i_stream_xbar_sv2v_pfunc_7505D = $clog2(NumLanes);
					localparam [31:0] sv2v_uu_i_stream_xbar_NumInp = Radix;
					localparam [31:0] sv2v_uu_i_stream_xbar_IdxWidth = (sv2v_uu_i_stream_xbar_NumInp > 32'd1 ? $unsigned($clog2(sv2v_uu_i_stream_xbar_NumInp)) : 32'd1);
					localparam [31:0] sv2v_uu_i_stream_xbar_NumOut = Radix;
					localparam [(Radix * sv2v_cast_32((Radix > 32'd1 ? $unsigned($clog2(Radix)) : 32'd1))) - 1:0] sv2v_uu_i_stream_xbar_ext_rr_i_0 = 1'sb0;
					cc_stream_xbar_D8B66_0C25E #(
						.payload_t_DataWidth(DataWidth),
						.payload_t_IdxWidth(IdxWidth),
						.payload_t_i_stream_xbar_sv2v_pfunc_7505D(i_stream_xbar_sv2v_pfunc_7505D),
						.NumInp(Radix),
						.NumOut(Radix),
						.OutSpillReg(SpillReg),
						.ExtPrio(1'b0),
						.AxiVldRdy(AxiVldRdy),
						.LockIn(LockIn)
					) i_stream_xbar(
						.clk_i(clk_i),
						.rst_ni(rst_ni),
						.clr_i(clr_i),
						.clr_arb_i(clr_arb_i),
						.rr_i(sv2v_uu_i_stream_xbar_ext_rr_i_0),
						.data_i(inp_router_data[(($clog2(NumLanes) + DataWidth) + IdxWidth) * (((i * NumRouters) + j) * Radix)+:(($clog2(NumLanes) + DataWidth) + IdxWidth) * Radix]),
						.sel_i(sel_router),
						.valid_i(inp_router_valid[((i * NumRouters) + j) * Radix+:Radix]),
						.ready_o(inp_router_ready[((i * NumRouters) + j) * Radix+:Radix]),
						.data_o(out_router_data[(($clog2(NumLanes) + DataWidth) + IdxWidth) * (((i * NumRouters) + j) * Radix)+:(($clog2(NumLanes) + DataWidth) + IdxWidth) * Radix]),
						.idx_o(),
						.valid_o(out_router_valid[((i * NumRouters) + j) * Radix+:Radix]),
						.ready_i(out_router_ready[((i * NumRouters) + j) * Radix+:Radix])
					);
				end
			end
			genvar _gv_i_4;
			for (_gv_i_4 = 0; $unsigned(_gv_i_4) < NumLanes; _gv_i_4 = _gv_i_4 + 1) begin : gen_outputs
				localparam i = _gv_i_4;
				if (i < NumOut) begin : gen_connect
					assign data_o[i * DataWidth+:DataWidth] = out_router_data[((((((NumLevels - 1) * NumRouters) + (i / Radix)) * Radix) + (i % Radix)) * (($clog2(NumLanes) + DataWidth) + IdxWidth)) + (DataWidth + (IdxWidth - 1))-:((DataWidth + (IdxWidth - 1)) >= (IdxWidth + 0) ? ((DataWidth + (IdxWidth - 1)) - (IdxWidth + 0)) + 1 : ((IdxWidth + 0) - (DataWidth + (IdxWidth - 1))) + 1)];
					assign idx_o[i * IdxWidth+:IdxWidth] = out_router_data[((((((NumLevels - 1) * NumRouters) + (i / Radix)) * Radix) + (i % Radix)) * (($clog2(NumLanes) + DataWidth) + IdxWidth)) + (IdxWidth - 1)-:IdxWidth];
					assign valid_o[i] = out_router_valid[((((NumLevels - 1) * NumRouters) + (i / Radix)) * Radix) + (i % Radix)];
					assign out_router_ready[((((NumLevels - 1) * NumRouters) + (i / Radix)) * Radix) + (i % Radix)] = ready_i[i];
				end
				else begin : gen_tie_off
					assign out_router_ready[((((NumLevels - 1) * NumRouters) + (i / Radix)) * Radix) + (i % Radix)] = 1'b0;
				end
			end
			initial begin : proc_debug_print
				$display("NumInp:     %0d", NumInp);
				$display("NumOut:     %0d", NumOut);
				$display("Radix:      %0d", Radix);
				$display("NumLanes:   %0d", NumLanes);
				$display("NumLevels:  %0d", NumLevels);
				$display("NumRouters: %0d", NumRouters);
			end
			genvar _gv_i_5;
			if (AxiVldRdy) begin : gen_handshake_assertions
				genvar _gv_i_6;
				genvar _gv_i_7;
			end
		end
	endgenerate
endmodule
