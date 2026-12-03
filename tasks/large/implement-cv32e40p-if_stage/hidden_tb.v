// Hidden tests: 5000 cycles of seeded random inputs (seed 2496525658); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 136;
  reg clk;
  reg [0:0] i_0;
  reg [23:0] i_1;
  reg [23:0] i_2;
  reg [1:0] i_3;
  reg [31:0] i_4;
  reg [31:0] i_5;
  reg [31:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [31:0] i_15;
  reg [31:0] i_16;
  reg [31:0] i_17;
  reg [3:0] i_18;
  reg [2:0] i_19;
  reg [4:0] i_20;
  reg [4:0] i_21;
  reg [31:0] i_22;
  reg [31:0] i_23;
  reg [0:0] i_24;
  reg [31:0] i_25;
  reg [0:0] i_26;
  reg [0:0] i_27;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cv32e40p_if_stage dut (
    .clk(clk),
    .rst_n(i_0),
    .m_trap_base_addr_i(i_1),
    .u_trap_base_addr_i(i_2),
    .trap_addr_mux_i(i_3),
    .boot_addr_i(i_4),
    .dm_exception_addr_i(i_5),
    .dm_halt_addr_i(i_6),
    .req_i(i_7),
    .instr_gnt_i(i_8),
    .instr_rvalid_i(i_9),
    .instr_rdata_i(i_10),
    .instr_err_i(i_11),
    .instr_err_pmp_i(i_12),
    .clear_instr_valid_i(i_13),
    .pc_set_i(i_14),
    .mepc_i(i_15),
    .uepc_i(i_16),
    .depc_i(i_17),
    .pc_mux_i(i_18),
    .exc_pc_mux_i(i_19),
    .m_exc_vec_pc_mux_i(i_20),
    .u_exc_vec_pc_mux_i(i_21),
    .jump_target_id_i(i_22),
    .jump_target_ex_i(i_23),
    .hwlp_jump_i(i_24),
    .hwlp_target_i(i_25),
    .halt_if_i(i_26),
    .id_ready_i(i_27),
    .instr_req_o(out_dut[135:135]),
    .instr_addr_o(out_dut[134:103]),
    .instr_valid_id_o(out_dut[102:102]),
    .instr_rdata_id_o(out_dut[101:70]),
    .is_compressed_id_o(out_dut[69:69]),
    .illegal_c_insn_id_o(out_dut[68:68]),
    .pc_if_o(out_dut[67:36]),
    .pc_id_o(out_dut[35:4]),
    .is_fetch_failed_o(out_dut[3:3]),
    .csr_mtvec_init_o(out_dut[2:2]),
    .if_busy_o(out_dut[1:1]),
    .perf_imiss_o(out_dut[0:0])
  );
  cv32e40p_if_stage__ref ref_i (
    .clk(clk),
    .rst_n(i_0),
    .m_trap_base_addr_i(i_1),
    .u_trap_base_addr_i(i_2),
    .trap_addr_mux_i(i_3),
    .boot_addr_i(i_4),
    .dm_exception_addr_i(i_5),
    .dm_halt_addr_i(i_6),
    .req_i(i_7),
    .instr_gnt_i(i_8),
    .instr_rvalid_i(i_9),
    .instr_rdata_i(i_10),
    .instr_err_i(i_11),
    .instr_err_pmp_i(i_12),
    .clear_instr_valid_i(i_13),
    .pc_set_i(i_14),
    .mepc_i(i_15),
    .uepc_i(i_16),
    .depc_i(i_17),
    .pc_mux_i(i_18),
    .exc_pc_mux_i(i_19),
    .m_exc_vec_pc_mux_i(i_20),
    .u_exc_vec_pc_mux_i(i_21),
    .jump_target_id_i(i_22),
    .jump_target_ex_i(i_23),
    .hwlp_jump_i(i_24),
    .hwlp_target_i(i_25),
    .halt_if_i(i_26),
    .id_ready_i(i_27),
    .instr_req_o(out_ref[135:135]),
    .instr_addr_o(out_ref[134:103]),
    .instr_valid_id_o(out_ref[102:102]),
    .instr_rdata_id_o(out_ref[101:70]),
    .is_compressed_id_o(out_ref[69:69]),
    .illegal_c_insn_id_o(out_ref[68:68]),
    .pc_if_o(out_ref[67:36]),
    .pc_id_o(out_ref[35:4]),
    .is_fetch_failed_o(out_ref[3:3]),
    .csr_mtvec_init_o(out_ref[2:2]),
    .if_busy_o(out_ref[1:1]),
    .perf_imiss_o(out_ref[0:0])
  );

  task check;
    begin
      bad = 0;
      for (b = 0; b < OW; b = b + 1)
        if (out_ref[b] !== 1'bx && out_dut[b] !== out_ref[b]) bad = 1;
      if (bad) begin
        mismatches = mismatches + 1;
        if (shown < 10) begin
          $display("MISMATCH cycle %0d: expected=%h got=%h", c, out_ref, out_dut);
          shown = shown + 1;
        end
      end
    end
  endtask

  initial begin
    seed = 2496525658;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b0 : 1'b1;
      i_1 = {$random(seed)};
      i_2 = {$random(seed)};
      i_3 = {$random(seed)};
      i_4 = {$random(seed)};
      i_5 = {$random(seed)};
      i_6 = {$random(seed)};
      i_7 = {$random(seed)};
      i_8 = {$random(seed)};
      i_9 = {$random(seed)};
      i_10 = {$random(seed)};
      i_11 = {$random(seed)};
      i_12 = {$random(seed)};
      i_13 = {$random(seed)};
      i_14 = {$random(seed)};
      i_15 = {$random(seed)};
      i_16 = {$random(seed)};
      i_17 = {$random(seed)};
      i_18 = {$random(seed)};
      i_19 = {$random(seed)};
      i_20 = {$random(seed)};
      i_21 = {$random(seed)};
      i_22 = {$random(seed)};
      i_23 = {$random(seed)};
      i_24 = {$random(seed)};
      i_25 = {$random(seed)};
      i_26 = {$random(seed)};
      i_27 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
