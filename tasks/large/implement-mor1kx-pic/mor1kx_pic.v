`include "mor1kx-defines.v"
module mor1kx_pic
  (/*AUTOARG*/
   // Outputs
   spr_picmr_o, spr_picsr_o, spr_bus_ack, spr_dat_o,
   // Inputs
   clk, rst, irq_i, spr_access_i, spr_we_i, spr_addr_i, spr_dat_i
   );

	parameter OPTION_PIC_TRIGGER="LEVEL";
	parameter OPTION_PIC_NMI_WIDTH = 0;
	input clk;
	input rst;
	input [31:0] irq_i;
	output [31:0] spr_picmr_o;
	output [31:0] spr_picsr_o;
	input         spr_access_i;
	input         spr_we_i;
	input [15:0]  spr_addr_i;
	input [31:0]  spr_dat_i;
	output        spr_bus_ack;
	output [31:0] spr_dat_o;

	// TODO: implement the module body (see spec.md).

endmodule
