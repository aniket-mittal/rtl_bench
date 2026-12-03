module fpnew_classifier (
	operands_i,
	is_boxed_i,
	info_o
);

	function automatic [2:0] sv2v_cast_9FB13;
		input reg [2:0] inp;
		sv2v_cast_9FB13 = inp;
	endfunction
	parameter [2:0] FpFormat = sv2v_cast_9FB13(0);
	parameter [31:0] NumOperands = 1;
	localparam [319:0] fpnew_pkg_FP_ENCODINGS = 320'h8000000170000000b00000034000000050000000a00000005000000020000000800000007;
	function automatic [31:0] fpnew_pkg_fp_width;
		input reg [2:0] fmt;
		fpnew_pkg_fp_width = (fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 63-:32] + fpnew_pkg_FP_ENCODINGS[((4 - fmt) * 64) + 31-:32]) + 1;
	endfunction
	localparam [31:0] WIDTH = fpnew_pkg_fp_width(FpFormat);
	input wire [(NumOperands * WIDTH) - 1:0] operands_i;
	input wire [NumOperands - 1:0] is_boxed_i;
	output reg [(NumOperands * 8) - 1:0] info_o;

	// TODO: implement the module body (see spec.md).

endmodule
