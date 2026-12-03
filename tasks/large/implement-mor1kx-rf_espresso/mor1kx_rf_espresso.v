`include "mor1kx-defines.v"
module mor1kx_rf_espresso
  (/*AUTOARG*/
   // Outputs
   rfa_o, rfb_o,
   // Inputs
   clk, rst, rfd_adr_i, rfa_adr_i, rfb_adr_i, rf_we_i, rf_re_i,
   result_i
   );

	parameter OPTION_RF_ADDR_WIDTH = 5;
	parameter OPTION_RF_WORDS = 32;
	parameter OPTION_OPERAND_WIDTH = 32;
	input clk, rst;
	input [OPTION_RF_ADDR_WIDTH-1:0]      rfd_adr_i;
	input [OPTION_RF_ADDR_WIDTH-1:0]      rfa_adr_i;
	input [OPTION_RF_ADDR_WIDTH-1:0]      rfb_adr_i;
	input 				 rf_we_i;
	input 				 rf_re_i;
	input [OPTION_OPERAND_WIDTH-1:0] 	 result_i;
	output [OPTION_OPERAND_WIDTH-1:0] rfa_o;
	output [OPTION_OPERAND_WIDTH-1:0] rfb_o;

	// TODO: implement the module body (see spec.md).

endmodule
