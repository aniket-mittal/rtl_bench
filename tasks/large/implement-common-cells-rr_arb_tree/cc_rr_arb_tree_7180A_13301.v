module cc_rr_arb_tree_7180A_13301 (
	clk_i,
	rst_ni,
	clr_i,
	rr_i,
	req_i,
	gnt_o,
	data_i,
	req_o,
	gnt_i,
	data_o,
	idx_o
);

	parameter [31:0] data_t_DataWidth = 1;
	parameter [31:0] NumIn = 1;
	parameter [31:0] DataWidth = 32;
	parameter [0:0] ExtPrio = 1'b0;
	parameter [0:0] AxiVldRdy = 1'b1;
	parameter [0:0] LockIn = 1'b1;
	parameter [0:0] FairArb = 1'b1;
	localparam [31:0] IdxWidth = (NumIn > 32'd1 ? $unsigned($clog2(NumIn)) : 32'd1);
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire [IdxWidth - 1:0] rr_i;
	input wire [NumIn - 1:0] req_i;
	output wire [NumIn - 1:0] gnt_o;
	input wire [(NumIn * data_t_DataWidth) - 1:0] data_i;
	output wire req_o;
	input wire gnt_i;
	output wire [data_t_DataWidth - 1:0] data_o;
	output wire [IdxWidth - 1:0] idx_o;

	// TODO: implement the module body (see spec.md).

endmodule
