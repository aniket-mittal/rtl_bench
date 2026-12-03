// Hidden tests: 5000 cycles of seeded random inputs (seed 2705116534); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 269;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [31:0] i_4;
  reg [0:0] i_5;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_decoder dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .branch_taken_i(i_1),
    .instr_first_cycle_i(i_2),
    .instr_rdata_i(i_3),
    .instr_rdata_alu_i(i_4),
    .illegal_c_insn_i(i_5),
    .illegal_insn_o(out_dut[268:268]),
    .ebrk_insn_o(out_dut[267:267]),
    .mret_insn_o(out_dut[266:266]),
    .dret_insn_o(out_dut[265:265]),
    .ecall_insn_o(out_dut[264:264]),
    .wfi_insn_o(out_dut[263:263]),
    .jump_set_o(out_dut[262:262]),
    .icache_inval_o(out_dut[261:261]),
    .imm_a_mux_sel_o(out_dut[260:260]),
    .imm_b_mux_sel_o(out_dut[259:257]),
    .bt_a_mux_sel_o(out_dut[256:255]),
    .bt_b_mux_sel_o(out_dut[254:252]),
    .imm_i_type_o(out_dut[251:220]),
    .imm_s_type_o(out_dut[219:188]),
    .imm_b_type_o(out_dut[187:156]),
    .imm_u_type_o(out_dut[155:124]),
    .imm_j_type_o(out_dut[123:92]),
    .zimm_rs1_type_o(out_dut[91:60]),
    .rf_wdata_sel_o(out_dut[59:59]),
    .rf_we_o(out_dut[58:58]),
    .rf_raddr_a_o(out_dut[57:53]),
    .rf_raddr_b_o(out_dut[52:48]),
    .rf_waddr_o(out_dut[47:43]),
    .rf_ren_a_o(out_dut[42:42]),
    .rf_ren_b_o(out_dut[41:41]),
    .alu_operator_o(out_dut[40:34]),
    .alu_op_a_mux_sel_o(out_dut[33:32]),
    .alu_op_b_mux_sel_o(out_dut[31:31]),
    .alu_multicycle_o(out_dut[30:30]),
    .mult_en_o(out_dut[29:29]),
    .div_en_o(out_dut[28:28]),
    .mult_sel_o(out_dut[27:27]),
    .div_sel_o(out_dut[26:26]),
    .multdiv_operator_o(out_dut[25:24]),
    .multdiv_signed_mode_o(out_dut[23:22]),
    .csr_access_o(out_dut[21:21]),
    .csr_op_o(out_dut[20:19]),
    .csr_addr_o(out_dut[18:7]),
    .data_req_o(out_dut[6:6]),
    .data_we_o(out_dut[5:5]),
    .data_type_o(out_dut[4:3]),
    .data_sign_extension_o(out_dut[2:2]),
    .jump_in_dec_o(out_dut[1:1]),
    .branch_in_dec_o(out_dut[0:0])
  );
  ibex_decoder__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .branch_taken_i(i_1),
    .instr_first_cycle_i(i_2),
    .instr_rdata_i(i_3),
    .instr_rdata_alu_i(i_4),
    .illegal_c_insn_i(i_5),
    .illegal_insn_o(out_ref[268:268]),
    .ebrk_insn_o(out_ref[267:267]),
    .mret_insn_o(out_ref[266:266]),
    .dret_insn_o(out_ref[265:265]),
    .ecall_insn_o(out_ref[264:264]),
    .wfi_insn_o(out_ref[263:263]),
    .jump_set_o(out_ref[262:262]),
    .icache_inval_o(out_ref[261:261]),
    .imm_a_mux_sel_o(out_ref[260:260]),
    .imm_b_mux_sel_o(out_ref[259:257]),
    .bt_a_mux_sel_o(out_ref[256:255]),
    .bt_b_mux_sel_o(out_ref[254:252]),
    .imm_i_type_o(out_ref[251:220]),
    .imm_s_type_o(out_ref[219:188]),
    .imm_b_type_o(out_ref[187:156]),
    .imm_u_type_o(out_ref[155:124]),
    .imm_j_type_o(out_ref[123:92]),
    .zimm_rs1_type_o(out_ref[91:60]),
    .rf_wdata_sel_o(out_ref[59:59]),
    .rf_we_o(out_ref[58:58]),
    .rf_raddr_a_o(out_ref[57:53]),
    .rf_raddr_b_o(out_ref[52:48]),
    .rf_waddr_o(out_ref[47:43]),
    .rf_ren_a_o(out_ref[42:42]),
    .rf_ren_b_o(out_ref[41:41]),
    .alu_operator_o(out_ref[40:34]),
    .alu_op_a_mux_sel_o(out_ref[33:32]),
    .alu_op_b_mux_sel_o(out_ref[31:31]),
    .alu_multicycle_o(out_ref[30:30]),
    .mult_en_o(out_ref[29:29]),
    .div_en_o(out_ref[28:28]),
    .mult_sel_o(out_ref[27:27]),
    .div_sel_o(out_ref[26:26]),
    .multdiv_operator_o(out_ref[25:24]),
    .multdiv_signed_mode_o(out_ref[23:22]),
    .csr_access_o(out_ref[21:21]),
    .csr_op_o(out_ref[20:19]),
    .csr_addr_o(out_ref[18:7]),
    .data_req_o(out_ref[6:6]),
    .data_we_o(out_ref[5:5]),
    .data_type_o(out_ref[4:3]),
    .data_sign_extension_o(out_ref[2:2]),
    .jump_in_dec_o(out_ref[1:1]),
    .branch_in_dec_o(out_ref[0:0])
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
    seed = 2705116534;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
