`include "mor1kx-defines.v"
module mor1kx_fetch_prontoespresso
  (/*AUTOARG*/
   // Outputs
   ibus_adr_o, ibus_req_o, ibus_burst_o, decode_insn_o, fetched_pc_o,
   fetch_ready_o, fetch_rfa_adr_o, fetch_rfb_adr_o, fetch_rf_re_o,
   pc_fetch_next_o, decode_except_ibus_err_o, fetch_sleep_o,
   fetch_quick_branch_o, spr_bus_dat_ic_o, spr_bus_ack_ic_o,
   // Inputs
   clk, rst, ibus_err_i, ibus_ack_i, ibus_dat_i, ic_enable, padv_i,
   branch_occur_i, branch_dest_i, ctrl_insn_done_i, du_restart_i,
   du_restart_pc_i, fetch_take_exception_branch_i, execute_waiting_i,
   du_stall_i, stepping_i, flag_i, flag_clear_i, flag_set_i,
   spr_bus_addr_i, spr_bus_we_i, spr_bus_stb_i, spr_bus_dat_i
   );

	parameter OPTION_OPERAND_WIDTH = 32;
	parameter OPTION_RF_ADDR_WIDTH = 5;
	parameter OPTION_RESET_PC = 256;
	parameter FEATURE_INSTRUCTIONCACHE = "NONE";
	parameter OPTION_ICACHE_BLOCK_WIDTH = 5;
	parameter FEATURE_QUICK_BRANCH_DETECTION = "NONE";
	input clk, rst;
	output [OPTION_OPERAND_WIDTH-1:0] ibus_adr_o;
	output 			     ibus_req_o;
	output 			     ibus_burst_o;
	input 			     ibus_err_i;
	input 			     ibus_ack_i;
	input [`OR1K_INSN_WIDTH-1:0]      ibus_dat_i;
	input 			     ic_enable;
	input 			      padv_i;
	output reg [`OR1K_INSN_WIDTH-1:0]  decode_insn_o;
	output     [OPTION_OPERAND_WIDTH-1:0] fetched_pc_o;
	output 				 fetch_ready_o;
	output [OPTION_RF_ADDR_WIDTH-1:0] 	 fetch_rfa_adr_o;
	output [OPTION_RF_ADDR_WIDTH-1:0] 	 fetch_rfb_adr_o;
	output 				 fetch_rf_re_o;
	output [OPTION_OPERAND_WIDTH-1:0] 	 pc_fetch_next_o;
	input 				  branch_occur_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	  branch_dest_i;
	input 				  ctrl_insn_done_i;
	input 				  du_restart_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	  du_restart_pc_i;
	input 				  fetch_take_exception_branch_i;
	input 				  execute_waiting_i;
	input 				  du_stall_i;
	input 				  stepping_i;
	input 				  flag_i, flag_clear_i, flag_set_i;
	output reg 				  decode_except_ibus_err_o;
	output 				  fetch_sleep_o;
	output 				  fetch_quick_branch_o;
	input [15:0] 			  spr_bus_addr_i;
	input 				  spr_bus_we_i;
	input 				  spr_bus_stb_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	  spr_bus_dat_i;
	output [OPTION_OPERAND_WIDTH-1:0] 	  spr_bus_dat_ic_o;
	output 				  spr_bus_ack_ic_o;

	// TODO: implement the module body (see spec.md).

endmodule
