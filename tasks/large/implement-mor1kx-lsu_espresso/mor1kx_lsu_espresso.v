`include "mor1kx-defines.v"
module mor1kx_lsu_espresso
  (/*AUTOARG*/
   // Outputs
   lsu_result_o, lsu_valid_o, lsu_except_dbus_o, lsu_except_align_o,
   dbus_adr_o, dbus_req_o, dbus_dat_o, dbus_bsel_o, dbus_we_o,
   dbus_burst_o,
   // Inputs
   clk, rst, padv_fetch_i, lsu_adr_i, rfb_i, op_lsu_load_i,
   op_lsu_store_i, lsu_length_i, lsu_zext_i, exception_taken_i,
   du_restart_i, stepping_i, next_fetch_done_i, dbus_err_i,
   dbus_ack_i, dbus_dat_i
   );

	parameter OPTION_OPERAND_WIDTH = 32;
	parameter OPTION_REGISTERED_IO = "NO";
	input clk, rst;
	input padv_fetch_i;
	input [OPTION_OPERAND_WIDTH-1:0] lsu_adr_i;
	input [OPTION_OPERAND_WIDTH-1:0] rfb_i;
	input 			    op_lsu_load_i;
	input 			    op_lsu_store_i;
	input [1:0] 			    lsu_length_i;
	input 			    lsu_zext_i;
	input 			    exception_taken_i;
	input 			    du_restart_i;
	input 			    stepping_i;
	input 			    next_fetch_done_i;
	output [OPTION_OPERAND_WIDTH-1:0] lsu_result_o;
	output 			     lsu_valid_o;
	output 			     lsu_except_dbus_o;
	output 			     lsu_except_align_o;
	output [OPTION_OPERAND_WIDTH-1:0] dbus_adr_o;
	output 			     dbus_req_o;
	output [OPTION_OPERAND_WIDTH-1:0] dbus_dat_o;
	output [3:0] 		     dbus_bsel_o;
	output 			     dbus_we_o;
	output 			     dbus_burst_o;
	input 			     dbus_err_i;
	input 			     dbus_ack_i;
	input [OPTION_OPERAND_WIDTH-1:0]  dbus_dat_i;

	// TODO: implement the module body (see spec.md).

endmodule
