module cc_lzc (
	in_i,
	cnt_o,
	empty_o
);
	reg _sv2v_0;
	parameter [31:0] Width = 2;
	parameter [0:0] Mode = 1'b1;
	function automatic [31:0] cc_pkg_idx_width;
		input reg [31:0] num_idx;
		if (num_idx > 32'd1)
			cc_pkg_idx_width = $unsigned($clog2(num_idx));
		else
			cc_pkg_idx_width = 32'd1;
	endfunction
	localparam [31:0] CntWidth = cc_pkg_idx_width(Width);
	input wire [Width - 1:0] in_i;
	output wire [CntWidth - 1:0] cnt_o;
	output wire empty_o;
	generate
		if (Width <= 1) begin : gen_degenerate_lzc
			assign cnt_o[0] = !in_i[0];
			assign empty_o = !in_i[0];
		end
		else begin : gen_lzc
			localparam [31:0] NumLevels = $clog2(Width);
			wire [(Width * NumLevels) - 1:0] index_lut;
			wire [(2 ** NumLevels) - 1:0] sel_nodes;
			wire [((2 ** NumLevels) * NumLevels) - 1:0] index_nodes;
			reg [Width - 1:0] in_tmp;
			if (Mode == 1'b1) begin : g_flip
				always @(*) begin : flip_vector
					if (_sv2v_0)
						;
					begin : sv2v_autoblock_1
						reg [31:0] i;
						for (i = 0; i < Width; i = i + 1)
							in_tmp[i] = in_i[(Width - 1) - i];
					end
				end
			end
			else begin : g_no_flip
				wire [Width:1] sv2v_tmp_9FD19;
				assign sv2v_tmp_9FD19 = in_i;
				always @(*) in_tmp = sv2v_tmp_9FD19;
			end
			genvar _gv_j_1;
			for (_gv_j_1 = 0; $unsigned(_gv_j_1) < Width; _gv_j_1 = _gv_j_1 + 1) begin : g_index_lut
				localparam j = _gv_j_1;
				function automatic [NumLevels - 1:0] sv2v_cast_CD1FF;
					input reg [NumLevels - 1:0] inp;
					sv2v_cast_CD1FF = inp;
				endfunction
				assign index_lut[j * NumLevels+:NumLevels] = sv2v_cast_CD1FF($unsigned(j));
			end
			genvar _gv_level_1;
			for (_gv_level_1 = 0; $unsigned(_gv_level_1) < NumLevels; _gv_level_1 = _gv_level_1 + 1) begin : g_levels
				localparam level = _gv_level_1;
				if ($unsigned(level) == (NumLevels - 1)) begin : g_last_level
					genvar _gv_k_2;
					for (_gv_k_2 = 0; _gv_k_2 < (2 ** level); _gv_k_2 = _gv_k_2 + 1) begin : g_level
						localparam k = _gv_k_2;
						if (($unsigned(k) * 2) < (Width - 1)) begin : g_reduce
							assign sel_nodes[((2 ** level) - 1) + k] = in_tmp[k * 2] | in_tmp[(k * 2) + 1];
							assign index_nodes[(((2 ** level) - 1) + k) * NumLevels+:NumLevels] = (in_tmp[k * 2] == 1'b1 ? index_lut[(k * 2) * NumLevels+:NumLevels] : index_lut[((k * 2) + 1) * NumLevels+:NumLevels]);
						end
						if (($unsigned(k) * 2) == (Width - 1)) begin : g_base
							assign sel_nodes[((2 ** level) - 1) + k] = in_tmp[k * 2];
							assign index_nodes[(((2 ** level) - 1) + k) * NumLevels+:NumLevels] = index_lut[(k * 2) * NumLevels+:NumLevels];
						end
						if (($unsigned(k) * 2) > (Width - 1)) begin : g_out_of_range
							assign sel_nodes[((2 ** level) - 1) + k] = 1'b0;
							function automatic [NumLevels - 1:0] sv2v_cast_CD1FF;
								input reg [NumLevels - 1:0] inp;
								sv2v_cast_CD1FF = inp;
							endfunction
							assign index_nodes[(((2 ** level) - 1) + k) * NumLevels+:NumLevels] = sv2v_cast_CD1FF(Width - 1);
						end
					end
				end
				else begin : g_not_last_level
					genvar _gv_l_1;
					for (_gv_l_1 = 0; _gv_l_1 < (2 ** level); _gv_l_1 = _gv_l_1 + 1) begin : g_level
						localparam l = _gv_l_1;
						assign sel_nodes[((2 ** level) - 1) + l] = sel_nodes[((2 ** (level + 1)) - 1) + (l * 2)] | sel_nodes[(((2 ** (level + 1)) - 1) + (l * 2)) + 1];
						assign index_nodes[(((2 ** level) - 1) + l) * NumLevels+:NumLevels] = (sel_nodes[((2 ** (level + 1)) - 1) + (l * 2)] == 1'b1 ? index_nodes[(((2 ** (level + 1)) - 1) + (l * 2)) * NumLevels+:NumLevels] : index_nodes[((((2 ** (level + 1)) - 1) + (l * 2)) + 1) * NumLevels+:NumLevels]);
					end
				end
			end
			assign cnt_o = (NumLevels > $unsigned(0) ? index_nodes[0+:NumLevels] : {$clog2(Width) {1'b0}});
			assign empty_o = (NumLevels > $unsigned(0) ? ~sel_nodes[0] : ~(|in_i));
		end
	endgenerate
	initial _sv2v_0 = 0;
endmodule
