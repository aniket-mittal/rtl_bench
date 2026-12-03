module cc_id_queue (
	clk_i,
	rst_ni,
	clr_i,
	inp_id_i,
	inp_data_i,
	inp_req_i,
	inp_gnt_o,
	exists_data_i,
	exists_mask_i,
	exists_req_i,
	exists_o,
	exists_gnt_o,
	oup_id_i,
	oup_pop_i,
	oup_req_i,
	oup_data_o,
	oup_data_valid_o,
	oup_gnt_o,
	full_o,
	empty_o
);
	reg _sv2v_0;
	parameter [31:0] IdWidth = 1;
	parameter [31:0] Capacity = 1;
	parameter [0:0] FullBw = 0;
	parameter [0:0] CutOupPopInpGnt = 0;
	parameter [31:0] NumCmpPorts = 1;
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire [IdWidth - 1:0] inp_id_i;
	input wire [31:0] inp_data_i;
	input wire inp_req_i;
	output wire inp_gnt_o;
	input wire [(NumCmpPorts * 32) - 1:0] exists_data_i;
	input wire [(NumCmpPorts * 32) - 1:0] exists_mask_i;
	input wire [NumCmpPorts - 1:0] exists_req_i;
	output reg [NumCmpPorts - 1:0] exists_o;
	output reg [NumCmpPorts - 1:0] exists_gnt_o;
	input wire [IdWidth - 1:0] oup_id_i;
	input wire oup_pop_i;
	input wire oup_req_i;
	output reg [31:0] oup_data_o;
	output reg oup_data_valid_o;
	output reg oup_gnt_o;
	output wire full_o;
	output wire empty_o;
	localparam [31:0] NIds = 2 ** IdWidth;
	localparam [31:0] HtCapacity = (NIds <= Capacity ? NIds : Capacity);
	function automatic [31:0] cc_pkg_idx_width;
		input reg [31:0] num_idx;
		if (num_idx > 32'd1)
			cc_pkg_idx_width = $unsigned($clog2(num_idx));
		else
			cc_pkg_idx_width = 32'd1;
	endfunction
	localparam [31:0] HtIdxWidth = cc_pkg_idx_width(HtCapacity);
	localparam [31:0] LdIdxWidth = cc_pkg_idx_width(Capacity);
	reg [((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (HtCapacity * (((IdWidth + LdIdxWidth) + LdIdxWidth) + 1)) - 1 : (HtCapacity * (1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + (((IdWidth + LdIdxWidth) + LdIdxWidth) - 1)):((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)] head_tail_d;
	reg [((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (HtCapacity * (((IdWidth + LdIdxWidth) + LdIdxWidth) + 1)) - 1 : (HtCapacity * (1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + (((IdWidth + LdIdxWidth) + LdIdxWidth) - 1)):((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)] head_tail_q;
	reg [(((32 + LdIdxWidth) + 0) >= 0 ? (Capacity * ((32 + LdIdxWidth) + 1)) - 1 : (Capacity * (1 - ((32 + LdIdxWidth) + 0))) + ((32 + LdIdxWidth) - 1)):(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)] linked_data_d;
	reg [(((32 + LdIdxWidth) + 0) >= 0 ? (Capacity * ((32 + LdIdxWidth) + 1)) - 1 : (Capacity * (1 - ((32 + LdIdxWidth) + 0))) + ((32 + LdIdxWidth) - 1)):(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)] linked_data_q;
	wire empty;
	wire full;
	reg match_in_id_valid;
	reg match_out_id_valid;
	wire no_in_id_match;
	wire no_out_id_match;
	wire [HtCapacity - 1:0] head_tail_free;
	wire [HtCapacity - 1:0] idx_matches_in_id;
	wire [HtCapacity - 1:0] idx_matches_out_id;
	wire [(NumCmpPorts * Capacity) - 1:0] exists_match;
	wire [Capacity - 1:0] linked_data_free;
	reg [IdWidth - 1:0] match_in_id;
	reg [IdWidth - 1:0] match_out_id;
	wire [HtIdxWidth - 1:0] head_tail_free_idx;
	wire [HtIdxWidth - 1:0] match_in_idx;
	wire [HtIdxWidth - 1:0] match_out_idx;
	wire [LdIdxWidth - 1:0] linked_data_free_idx;
	wire [LdIdxWidth - 1:0] oup_data_free_idx;
	reg oup_data_popped;
	reg oup_ht_popped;
	genvar _gv_i_1;
	generate
		for (_gv_i_1 = 0; _gv_i_1 < HtCapacity; _gv_i_1 = _gv_i_1 + 1) begin : gen_idx_match
			localparam i = _gv_i_1;
			assign idx_matches_in_id[i] = (match_in_id_valid && (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? IdWidth + (LdIdxWidth + (LdIdxWidth + 0)) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) : (((i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? IdWidth + (LdIdxWidth + (LdIdxWidth + 0)) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0))))) + ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) >= (LdIdxWidth + (LdIdxWidth + 1)) ? ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) - (LdIdxWidth + (LdIdxWidth + 1))) + 1 : ((LdIdxWidth + (LdIdxWidth + 1)) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) + 1)) - 1)-:((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) >= (LdIdxWidth + (LdIdxWidth + 1)) ? ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) - (LdIdxWidth + (LdIdxWidth + 1))) + 1 : ((LdIdxWidth + (LdIdxWidth + 1)) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) + 1)] == match_in_id)) && !head_tail_q[(i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)];
			assign idx_matches_out_id[i] = (match_out_id_valid && (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? IdWidth + (LdIdxWidth + (LdIdxWidth + 0)) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) : (((i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? IdWidth + (LdIdxWidth + (LdIdxWidth + 0)) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0))))) + ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) >= (LdIdxWidth + (LdIdxWidth + 1)) ? ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) - (LdIdxWidth + (LdIdxWidth + 1))) + 1 : ((LdIdxWidth + (LdIdxWidth + 1)) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) + 1)) - 1)-:((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) >= (LdIdxWidth + (LdIdxWidth + 1)) ? ((IdWidth + (LdIdxWidth + (LdIdxWidth + 0))) - (LdIdxWidth + (LdIdxWidth + 1))) + 1 : ((LdIdxWidth + (LdIdxWidth + 1)) - (IdWidth + (LdIdxWidth + (LdIdxWidth + 0)))) + 1)] == match_out_id)) && !head_tail_q[(i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)];
		end
	endgenerate
	assign no_in_id_match = !(|idx_matches_in_id);
	assign no_out_id_match = !(|idx_matches_out_id);
	cc_onehot_to_bin #(.OnehotWidth(HtCapacity)) i_id_ohb_in(
		.onehot_i(idx_matches_in_id),
		.bin_o(match_in_idx)
	);
	generate
		if (FullBw) begin : gen_ohb_out
			cc_onehot_to_bin #(.OnehotWidth(HtCapacity)) i_id_ohb_out(
				.onehot_i(idx_matches_out_id),
				.bin_o(match_out_idx)
			);
		end
		else begin : gen_ohb_out_tie
			assign match_out_idx = 1'sb0;
		end
	endgenerate
	genvar _gv_i_2;
	generate
		for (_gv_i_2 = 0; _gv_i_2 < HtCapacity; _gv_i_2 = _gv_i_2 + 1) begin : gen_head_tail_free
			localparam i = _gv_i_2;
			assign head_tail_free[i] = head_tail_q[(i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)];
		end
	endgenerate
	cc_lzc #(
		.Width(HtCapacity),
		.Mode(1'b0)
	) i_ht_free_lzc(
		.in_i(head_tail_free),
		.cnt_o(head_tail_free_idx),
		.empty_o()
	);
	genvar _gv_i_3;
	generate
		for (_gv_i_3 = 0; _gv_i_3 < Capacity; _gv_i_3 = _gv_i_3 + 1) begin : gen_linked_data_free
			localparam i = _gv_i_3;
			assign linked_data_free[i] = linked_data_q[(i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)];
		end
	endgenerate
	cc_lzc #(
		.Width(Capacity),
		.Mode(1'b0)
	) i_ld_free_lzc(
		.in_i(linked_data_free),
		.cnt_o(linked_data_free_idx),
		.empty_o()
	);
	assign full = !(|linked_data_free);
	assign empty = &linked_data_free;
	assign oup_data_free_idx = head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)];
	assign inp_gnt_o = ~full || ((oup_data_popped && FullBw) && ~CutOupPopInpGnt);
	function automatic [IdWidth - 1:0] sv2v_cast_01EC0;
		input reg [IdWidth - 1:0] inp;
		sv2v_cast_01EC0 = inp;
	endfunction
	function automatic [LdIdxWidth - 1:0] sv2v_cast_6A851;
		input reg [LdIdxWidth - 1:0] inp;
		sv2v_cast_6A851 = inp;
	endfunction
	function automatic [IdWidth - 1:0] sv2v_cast_E58B3;
		input reg [IdWidth - 1:0] inp;
		sv2v_cast_E58B3 = inp;
	endfunction
	function automatic [LdIdxWidth - 1:0] sv2v_cast_A2487;
		input reg [LdIdxWidth - 1:0] inp;
		sv2v_cast_A2487 = inp;
	endfunction
	function automatic [31:0] sv2v_cast_32;
		input reg [31:0] inp;
		sv2v_cast_32 = inp;
	endfunction
	always @(*) begin
		if (_sv2v_0)
			;
		match_in_id = 1'sb0;
		match_out_id = 1'sb0;
		match_in_id_valid = 1'b0;
		match_out_id_valid = 1'b0;
		head_tail_d = head_tail_q;
		linked_data_d = linked_data_q;
		oup_gnt_o = 1'b0;
		oup_data_o = 32'b00000000000000000000000000000000;
		oup_data_valid_o = 1'b0;
		oup_data_popped = 1'b0;
		oup_ht_popped = 1'b0;
		if (!FullBw) begin
			if (inp_req_i && !full) begin
				match_in_id = inp_id_i;
				match_in_id_valid = 1'b1;
				if (no_in_id_match)
					head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (head_tail_free_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_01EC0(inp_id_i), sv2v_cast_6A851(linked_data_free_idx), sv2v_cast_6A851(linked_data_free_idx), 1'b0};
				else begin
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = linked_data_free_idx;
					head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = linked_data_free_idx;
				end
				linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (linked_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
			end
			else if (oup_req_i) begin
				match_in_id = oup_id_i;
				match_in_id_valid = 1'b1;
				if (!no_in_id_match) begin
					oup_data_o = sv2v_cast_32(linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0))) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0)))) + ((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)) - 1)-:((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)]);
					oup_data_valid_o = 1'b1;
					if (oup_pop_i) begin
						linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = 1'sb0;
						linked_data_d[(head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)] = 1'b1;
						if (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] == head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))])
							head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_E58B3(1'sb0), sv2v_cast_A2487(1'sb0), sv2v_cast_A2487(1'sb0), 1'b1};
						else
							head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] = linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))];
					end
				end
				oup_gnt_o = 1'b1;
			end
		end
		else begin
			if (oup_req_i) begin
				match_out_id = oup_id_i;
				match_out_id_valid = 1'b1;
				if (!no_out_id_match) begin
					oup_data_o = sv2v_cast_32(linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0))) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0)))) + ((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)) - 1)-:((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)]);
					oup_data_valid_o = 1'b1;
					if (oup_pop_i) begin
						oup_data_popped = 1'b1;
						linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = 1'sb0;
						linked_data_d[(head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)] = 1'b1;
						if (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] == head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))]) begin
							oup_ht_popped = 1'b1;
							head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_E58B3(1'sb0), sv2v_cast_A2487(1'sb0), sv2v_cast_A2487(1'sb0), 1'b1};
						end
						else
							head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] = linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0))) : (((match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + (LdIdxWidth + 0) : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + (LdIdxWidth + 0)))) + ((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)) - 1)-:((LdIdxWidth + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((LdIdxWidth + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (LdIdxWidth + (LdIdxWidth + 0))) + 1)] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))];
					end
				end
				oup_gnt_o = 1'b1;
			end
			if (inp_req_i && inp_gnt_o) begin
				match_in_id = inp_id_i;
				match_in_id_valid = 1'b1;
				if (oup_ht_popped && (oup_id_i == inp_id_i)) begin
					head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_01EC0(inp_id_i), sv2v_cast_6A851(oup_data_free_idx), sv2v_cast_6A851(oup_data_free_idx), 1'b0};
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (oup_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
				end
				else if (no_in_id_match) begin
					if (oup_ht_popped) begin
						head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (match_out_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_01EC0(inp_id_i), sv2v_cast_6A851(oup_data_free_idx), sv2v_cast_6A851(oup_data_free_idx), 1'b0};
						linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (oup_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
					end
					else if (oup_data_popped) begin
						head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (head_tail_free_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_01EC0(inp_id_i), sv2v_cast_6A851(oup_data_free_idx), sv2v_cast_6A851(oup_data_free_idx), 1'b0};
						linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (oup_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
					end
					else begin
						head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (head_tail_free_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] = {sv2v_cast_01EC0(inp_id_i), sv2v_cast_6A851(linked_data_free_idx), sv2v_cast_6A851(linked_data_free_idx), 1'b0};
						linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (linked_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
					end
				end
				else if (oup_data_popped) begin
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = oup_data_free_idx;
					head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = oup_data_free_idx;
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (oup_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
				end
				else begin
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? (head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : ((32 + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = linked_data_free_idx;
					head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? (match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0)) : (((match_in_idx * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))) + ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? LdIdxWidth + 0 : (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) - (LdIdxWidth + 0))) + ((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))) - 1)-:((LdIdxWidth + 0) >= 1 ? LdIdxWidth + 0 : 2 - (LdIdxWidth + 0))] = linked_data_free_idx;
					linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (linked_data_free_idx * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] = {inp_data_i, sv2v_cast_6A851(1'sb0), 1'b0};
				end
			end
		end
	end
	genvar _gv_k_1;
	generate
		for (_gv_k_1 = 0; _gv_k_1 < NumCmpPorts; _gv_k_1 = _gv_k_1 + 1) begin : gen_lookup_port
			localparam k = _gv_k_1;
			genvar _gv_i_4;
			for (_gv_i_4 = 0; _gv_i_4 < Capacity; _gv_i_4 = _gv_i_4 + 1) begin : gen_lookup
				localparam i = _gv_i_4;
				assign exists_match[(k * Capacity) + i] = ~linked_data_q[(i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0)] & ((linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? (i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0))) : (((i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))) + (((32 + LdIdxWidth) + 0) >= 0 ? 32 + (LdIdxWidth + 0) : ((32 + LdIdxWidth) + 0) - (32 + (LdIdxWidth + 0)))) + ((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)) - 1)-:((32 + (LdIdxWidth + 0)) >= (LdIdxWidth + 1) ? ((32 + (LdIdxWidth + 0)) - (LdIdxWidth + 1)) + 1 : ((LdIdxWidth + 1) - (32 + (LdIdxWidth + 0))) + 1)] & exists_mask_i[k * 32+:32]) == (exists_data_i[k * 32+:32] & exists_mask_i[k * 32+:32]));
			end
			always @(*) begin
				if (_sv2v_0)
					;
				exists_gnt_o[k] = 1'b0;
				exists_o[k] = 1'sb0;
				if (exists_req_i[k]) begin
					exists_gnt_o[k] = 1'b1;
					exists_o[k] = |exists_match[k * Capacity+:Capacity];
				end
			end
		end
	endgenerate
	genvar _gv_i_5;
	function automatic [((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)) - 1:0] sv2v_cast_3E684;
		input reg [((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)) - 1:0] inp;
		sv2v_cast_3E684 = inp;
	endfunction
	generate
		for (_gv_i_5 = 0; _gv_i_5 < HtCapacity; _gv_i_5 = _gv_i_5 + 1) begin : gen_ht_ffs
			localparam i = _gv_i_5;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] <= sv2v_cast_3E684({sv2v_cast_E58B3(1'sb0), sv2v_cast_A2487(1'sb0), sv2v_cast_A2487(1'sb0), 1'b1});
				else if (clr_i)
					head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] <= sv2v_cast_3E684({sv2v_cast_E58B3(1'sb0), sv2v_cast_A2487(1'sb0), sv2v_cast_A2487(1'sb0), 1'b1});
				else
					head_tail_q[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))] <= head_tail_d[((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? 0 : ((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) + (i * ((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0)))+:((((IdWidth + LdIdxWidth) + LdIdxWidth) + 0) >= 0 ? ((IdWidth + LdIdxWidth) + LdIdxWidth) + 1 : 1 - (((IdWidth + LdIdxWidth) + LdIdxWidth) + 0))];
		end
	endgenerate
	genvar _gv_i_6;
	function automatic [(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)) - 1:0] sv2v_cast_6FDE5;
		input reg [(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)) - 1:0] inp;
		sv2v_cast_6FDE5 = inp;
	endfunction
	generate
		for (_gv_i_6 = 0; _gv_i_6 < Capacity; _gv_i_6 = _gv_i_6 + 1) begin : gen_data_ffs
			localparam i = _gv_i_6;
			always @(posedge clk_i or negedge rst_ni)
				if (!rst_ni)
					linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] <= sv2v_cast_6FDE5({32'b00000000000000000000000000000000, sv2v_cast_6A851(1'sb0), 1'b1});
				else if (clr_i)
					linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] <= sv2v_cast_6FDE5({32'b00000000000000000000000000000000, sv2v_cast_6A851(1'sb0), 1'b1});
				else
					linked_data_q[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))] <= linked_data_d[(((32 + LdIdxWidth) + 0) >= 0 ? 0 : (32 + LdIdxWidth) + 0) + (i * (((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0)))+:(((32 + LdIdxWidth) + 0) >= 0 ? (32 + LdIdxWidth) + 1 : 1 - ((32 + LdIdxWidth) + 0))];
		end
	endgenerate
	assign full_o = full;
	assign empty_o = empty;
	initial _sv2v_0 = 0;
endmodule
