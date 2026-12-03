module cv32e40p_ff_one (
	in_i,
	first_one_o,
	no_ones_o
);

	parameter LEN = 32;
	input wire [LEN - 1:0] in_i;
	output wire [$clog2(LEN) - 1:0] first_one_o;
	output wire no_ones_o;

	// TODO: implement the module body (see spec.md).

endmodule
