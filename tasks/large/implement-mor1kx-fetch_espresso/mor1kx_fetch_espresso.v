`include "mor1kx-defines.v"
module mor1kx_fetch_espresso
  (/*AUTOARG*/
   // Outputs
   ibus_adr_o, ibus_req_o, ibus_burst_o, decode_insn_o,
   next_fetch_done_o, fetch_rfa_adr_o, fetch_rfb_adr_o, pc_fetch_o,
   pc_fetch_next_o, decode_except_ibus_err_o, fetch_advancing_o,
   // Inputs
   clk, rst, ibus_err_i, ibus_ack_i, ibus_dat_i, padv_i,
   branch_occur_i, branch_dest_i, du_restart_i, du_restart_pc_i,
   fetch_take_exception_branch_i, execute_waiting_i, du_stall_i,
   stepping_i
   );

	parameter OPTION_OPERAND_WIDTH = 32;
	parameter OPTION_RF_ADDR_WIDTH = 5;
	parameter OPTION_RESET_PC = {{(OPTION_OPERAND_WIDTH-13){1'b0}},
				`OR1K_RESET_VECTOR,8'd0};
	input clk, rst;
	output [OPTION_OPERAND_WIDTH-1:0] ibus_adr_o;
	output 			      ibus_req_o;
	output 			      ibus_burst_o;
	input 			      ibus_err_i;
	input 			      ibus_ack_i;
	input [`OR1K_INSN_WIDTH-1:0]       ibus_dat_i;
	input 			      padv_i;
	output reg [`OR1K_INSN_WIDTH-1:0] 	 decode_insn_o;
	output  				 next_fetch_done_o;
	output [OPTION_RF_ADDR_WIDTH-1:0] 	 fetch_rfa_adr_o;
	output [OPTION_RF_ADDR_WIDTH-1:0] 	 fetch_rfb_adr_o;
	output [OPTION_OPERAND_WIDTH-1:0] 	 pc_fetch_o;
	output [OPTION_OPERAND_WIDTH-1:0] 	 pc_fetch_next_o;
	input 				  branch_occur_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	  branch_dest_i;
	input 				  du_restart_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	  du_restart_pc_i;
	input 				  fetch_take_exception_branch_i;
	input 				  execute_waiting_i;
	input 				  du_stall_i;
	input 				  stepping_i;
	output reg 				  decode_except_ibus_err_o;
	output 				  fetch_advancing_o;

	// TODO: implement the module body (see spec.md).

endmodule
