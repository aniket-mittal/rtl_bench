`timescale 1 ns / 1 ps
`ifdef DEBUG
  `define debug(debug_command) debug_command
`else
  `define debug(debug_command)
`endif
`ifdef FORMAL
  `define FORMAL_KEEP (* keep *)
  `define assert(assert_expr) assert(assert_expr)
`else
  `ifdef DEBUGNETS
    `define FORMAL_KEEP (* keep *)
  `else
    `define FORMAL_KEEP
  `endif
  `define assert(assert_expr) empty_statement
`endif
`define PICORV32_V
module picorv32_axi #(
	parameter [ 0:0] ENABLE_COUNTERS = 1'b1,
	parameter [ 0:0] ENABLE_COUNTERS64 = 1'b1,
	parameter [ 0:0] ENABLE_REGS_16_31 = 1'b1,
	parameter [ 0:0] ENABLE_REGS_DUALPORT = 1'b1,
	parameter [ 0:0] TWO_STAGE_SHIFT = 1'b1,
	parameter [ 0:0] BARREL_SHIFTER = 1'b0,
	parameter [ 0:0] TWO_CYCLE_COMPARE = 1'b0,
	parameter [ 0:0] TWO_CYCLE_ALU = 1'b0,
	parameter [ 0:0] COMPRESSED_ISA = 1'b0,
	parameter [ 0:0] CATCH_MISALIGN = 1'b1,
	parameter [ 0:0] CATCH_ILLINSN = 1'b1,
	parameter [ 0:0] ENABLE_PCPI = 1'b0,
	parameter [ 0:0] ENABLE_MUL = 1'b1,
	parameter [ 0:0] ENABLE_FAST_MUL = 1'b0,
	parameter [ 0:0] ENABLE_DIV = 1'b1,
	parameter [ 0:0] ENABLE_IRQ = 1'b0,
	parameter [ 0:0] ENABLE_IRQ_QREGS = 1'b1,
	parameter [ 0:0] ENABLE_IRQ_TIMER = 1'b1,
	parameter [ 0:0] ENABLE_TRACE = 1'b0,
	parameter [ 0:0] REGS_INIT_ZERO = 1'b0,
	parameter [31:0] MASKED_IRQ = 0,
	parameter [31:0] LATCHED_IRQ = 32'b11111111111111111111111111111111,
	parameter [31:0] PROGADDR_RESET = 0,
	parameter [31:0] PROGADDR_IRQ = 16,
	parameter [31:0] STACKADDR = 32'b11111111111111111111111111111111
) (
	input clk, resetn,
	output trap,

	// AXI4-lite master memory interface

	output        mem_axi_awvalid,
	input         mem_axi_awready,
	output [31:0] mem_axi_awaddr,
	output [ 2:0] mem_axi_awprot,

	output        mem_axi_wvalid,
	input         mem_axi_wready,
	output [31:0] mem_axi_wdata,
	output [ 3:0] mem_axi_wstrb,

	input         mem_axi_bvalid,
	output        mem_axi_bready,

	output        mem_axi_arvalid,
	input         mem_axi_arready,
	output [31:0] mem_axi_araddr,
	output [ 2:0] mem_axi_arprot,

	input         mem_axi_rvalid,
	output        mem_axi_rready,
	input  [31:0] mem_axi_rdata,

	// Pico Co-Processor Interface (PCPI)
	output        pcpi_valid,
	output [31:0] pcpi_insn,
	output [31:0] pcpi_rs1,
	output [31:0] pcpi_rs2,
	input         pcpi_wr,
	input  [31:0] pcpi_rd,
	input         pcpi_wait,
	input         pcpi_ready,

	// IRQ interface
	input  [31:0] irq,
	output [31:0] eoi,

`ifdef RISCV_FORMAL
	output        rvfi_valid,
	output [63:0] rvfi_order,
	output [31:0] rvfi_insn,
	output        rvfi_trap,
	output        rvfi_halt,
	output        rvfi_intr,
	output [ 4:0] rvfi_rs1_addr,
	output [ 4:0] rvfi_rs2_addr,
	output [31:0] rvfi_rs1_rdata,
	output [31:0] rvfi_rs2_rdata,
	output [ 4:0] rvfi_rd_addr,
	output [31:0] rvfi_rd_wdata,
	output [31:0] rvfi_pc_rdata,
	output [31:0] rvfi_pc_wdata,
	output [31:0] rvfi_mem_addr,
	output [ 3:0] rvfi_mem_rmask,
	output [ 3:0] rvfi_mem_wmask,
	output [31:0] rvfi_mem_rdata,
	output [31:0] rvfi_mem_wdata,
`endif

	// Trace Interface
	output        trace_valid,
	output [35:0] trace_data
);

	// TODO: implement the module body (see spec.md).

endmodule
