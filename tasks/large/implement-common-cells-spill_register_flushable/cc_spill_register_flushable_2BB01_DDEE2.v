module cc_spill_register_flushable_2BB01_DDEE2 (
	clk_i,
	rst_ni,
	clr_i,
	valid_i,
	flush_i,
	ready_o,
	data_i,
	valid_o,
	ready_i,
	data_o
);

	parameter [31:0] data_t_data_t_DataWidth = 1;
	parameter [31:0] data_t_data_t_IdxWidth = 1;
	parameter [0:0] Bypass = 1'b1;
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire valid_i;
	input wire flush_i;
	output wire ready_o;
	input wire [(data_t_data_t_DataWidth + data_t_data_t_IdxWidth) - 1:0] data_i;
	output wire valid_o;
	input wire ready_i;
	output wire [(data_t_data_t_DataWidth + data_t_data_t_IdxWidth) - 1:0] data_o;

	// TODO: implement the module body (see spec.md).

endmodule
