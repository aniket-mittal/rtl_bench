module cc_onehot_to_bin (
	onehot_i,
	bin_o
);
	parameter [31:0] OnehotWidth = 16;
	localparam [31:0] BinWidth = (OnehotWidth == 1 ? 1 : $clog2(OnehotWidth));
	input wire [OnehotWidth - 1:0] onehot_i;
	output wire [BinWidth - 1:0] bin_o;
	genvar _gv_j_2;
	function automatic signed [BinWidth - 1:0] sv2v_cast_772F0_signed;
		input reg signed [BinWidth - 1:0] inp;
		sv2v_cast_772F0_signed = inp;
	endfunction
	generate
		for (_gv_j_2 = 0; _gv_j_2 < BinWidth; _gv_j_2 = _gv_j_2 + 1) begin : gen_jl
			localparam j = _gv_j_2;
			wire [OnehotWidth - 1:0] tmp_mask;
			genvar _gv_i_7;
			for (_gv_i_7 = 0; _gv_i_7 < OnehotWidth; _gv_i_7 = _gv_i_7 + 1) begin : gen_il
				localparam i = _gv_i_7;
				wire [BinWidth - 1:0] tmp_i;
				assign tmp_i = sv2v_cast_772F0_signed(i);
				assign tmp_mask[i] = tmp_i[j];
			end
			assign bin_o[j] = |(tmp_mask & onehot_i);
		end
	endgenerate
endmodule
