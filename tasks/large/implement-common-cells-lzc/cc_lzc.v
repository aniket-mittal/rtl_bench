module cc_lzc (
	in_i,
	cnt_o,
	empty_o
);

	parameter [31:0] Width = 1;
	parameter [0:0] Mode = 1'b0;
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

	// TODO: implement the module body (see spec.md).

endmodule
