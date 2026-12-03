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

	// TODO: implement the module body (see spec.md).

endmodule
