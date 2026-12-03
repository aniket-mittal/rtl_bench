module cc_mem_to_banks_detailed (
	clk_i,
	rst_ni,
	clr_i,
	req_i,
	gnt_o,
	addr_i,
	wdata_i,
	strb_i,
	wuser_i,
	we_i,
	rvalid_o,
	rdata_o,
	ruser_o,
	bank_req_o,
	bank_gnt_i,
	bank_addr_o,
	bank_wdata_o,
	bank_strb_o,
	bank_wuser_o,
	bank_we_o,
	bank_rvalid_i,
	bank_rdata_i,
	bank_ruser_i
);

	parameter [31:0] AddrWidth = 32'd1;
	parameter [31:0] DataWidth = 32'd8;
	parameter [31:0] WUserWidth = 32'd1;
	parameter [31:0] RUserWidth = 32'd1;
	parameter [31:0] NumBanks = 32'd1;
	parameter [0:0] HideStrb = 1'b0;
	parameter [31:0] MaxTrans = 32'd1;
	parameter [31:0] FifoDepth = 32'd1;
	input wire clk_i;
	input wire rst_ni;
	input wire clr_i;
	input wire req_i;
	output wire gnt_o;
	input wire [AddrWidth - 1:0] addr_i;
	input wire [DataWidth - 1:0] wdata_i;
	input wire [(DataWidth / 8) - 1:0] strb_i;
	input wire [WUserWidth - 1:0] wuser_i;
	input wire we_i;
	output wire rvalid_o;
	output wire [DataWidth - 1:0] rdata_o;
	output wire [(NumBanks * RUserWidth) - 1:0] ruser_o;
	output wire [NumBanks - 1:0] bank_req_o;
	input wire [NumBanks - 1:0] bank_gnt_i;
	output wire [(NumBanks * AddrWidth) - 1:0] bank_addr_o;
	output wire [(NumBanks * (DataWidth / NumBanks)) - 1:0] bank_wdata_o;
	output wire [(NumBanks * ((DataWidth / NumBanks) / 8)) - 1:0] bank_strb_o;
	output wire [(NumBanks * WUserWidth) - 1:0] bank_wuser_o;
	output wire [NumBanks - 1:0] bank_we_o;
	input wire [NumBanks - 1:0] bank_rvalid_i;
	input wire [(NumBanks * (DataWidth / NumBanks)) - 1:0] bank_rdata_i;
	input wire [(NumBanks * RUserWidth) - 1:0] bank_ruser_i;

	// TODO: implement the module body (see spec.md).

endmodule
