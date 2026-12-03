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

	// TODO: implement the module body (see spec.md).

endmodule
