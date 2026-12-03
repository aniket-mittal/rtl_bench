// Hidden tests: 5000 cycles of seeded random inputs (seed 1289318018); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 132;
  reg clk;
  reg [0:0] i_0;
  reg [31:0] i_1;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_decode dut (
    .clk(clk),
    .rst(i_0),
    .decode_insn_i(i_1),
    .decode_opc_alu_o(out_dut[131:128]),
    .decode_opc_alu_secondary_o(out_dut[127:124]),
    .decode_imm16_o(out_dut[123:108]),
    .decode_immediate_o(out_dut[107:76]),
    .decode_immediate_sel_o(out_dut[75:75]),
    .decode_immjbr_upper_o(out_dut[74:65]),
    .decode_rfd_adr_o(out_dut[64:60]),
    .decode_rfa_adr_o(out_dut[59:55]),
    .decode_rfb_adr_o(out_dut[54:50]),
    .decode_rf_wb_o(out_dut[49:49]),
    .decode_op_jbr_o(out_dut[48:48]),
    .decode_op_jr_o(out_dut[47:47]),
    .decode_op_jal_o(out_dut[46:46]),
    .decode_op_bf_o(out_dut[45:45]),
    .decode_op_bnf_o(out_dut[44:44]),
    .decode_op_brcond_o(out_dut[43:43]),
    .decode_op_branch_o(out_dut[42:42]),
    .decode_op_alu_o(out_dut[41:41]),
    .decode_op_lsu_load_o(out_dut[40:40]),
    .decode_op_lsu_store_o(out_dut[39:39]),
    .decode_op_lsu_atomic_o(out_dut[38:38]),
    .decode_lsu_length_o(out_dut[37:36]),
    .decode_lsu_zext_o(out_dut[35:35]),
    .decode_op_mfspr_o(out_dut[34:34]),
    .decode_op_mtspr_o(out_dut[33:33]),
    .decode_op_rfe_o(out_dut[32:32]),
    .decode_op_setflag_o(out_dut[31:31]),
    .decode_op_add_o(out_dut[30:30]),
    .decode_op_mul_o(out_dut[29:29]),
    .decode_op_mul_signed_o(out_dut[28:28]),
    .decode_op_mul_unsigned_o(out_dut[27:27]),
    .decode_op_div_o(out_dut[26:26]),
    .decode_op_div_signed_o(out_dut[25:25]),
    .decode_op_div_unsigned_o(out_dut[24:24]),
    .decode_op_shift_o(out_dut[23:23]),
    .decode_op_ffl1_o(out_dut[22:22]),
    .decode_op_movhi_o(out_dut[21:21]),
    .decode_op_ext_o(out_dut[20:20]),
    .decode_op_msync_o(out_dut[19:19]),
    .decode_op_fpu_o(out_dut[18:11]),
    .decode_adder_do_sub_o(out_dut[10:10]),
    .decode_adder_do_carry_o(out_dut[9:9]),
    .decode_except_illegal_o(out_dut[8:8]),
    .decode_except_syscall_o(out_dut[7:7]),
    .decode_except_trap_o(out_dut[6:6]),
    .decode_opc_insn_o(out_dut[5:0])
  );
  mor1kx_decode__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .decode_insn_i(i_1),
    .decode_opc_alu_o(out_ref[131:128]),
    .decode_opc_alu_secondary_o(out_ref[127:124]),
    .decode_imm16_o(out_ref[123:108]),
    .decode_immediate_o(out_ref[107:76]),
    .decode_immediate_sel_o(out_ref[75:75]),
    .decode_immjbr_upper_o(out_ref[74:65]),
    .decode_rfd_adr_o(out_ref[64:60]),
    .decode_rfa_adr_o(out_ref[59:55]),
    .decode_rfb_adr_o(out_ref[54:50]),
    .decode_rf_wb_o(out_ref[49:49]),
    .decode_op_jbr_o(out_ref[48:48]),
    .decode_op_jr_o(out_ref[47:47]),
    .decode_op_jal_o(out_ref[46:46]),
    .decode_op_bf_o(out_ref[45:45]),
    .decode_op_bnf_o(out_ref[44:44]),
    .decode_op_brcond_o(out_ref[43:43]),
    .decode_op_branch_o(out_ref[42:42]),
    .decode_op_alu_o(out_ref[41:41]),
    .decode_op_lsu_load_o(out_ref[40:40]),
    .decode_op_lsu_store_o(out_ref[39:39]),
    .decode_op_lsu_atomic_o(out_ref[38:38]),
    .decode_lsu_length_o(out_ref[37:36]),
    .decode_lsu_zext_o(out_ref[35:35]),
    .decode_op_mfspr_o(out_ref[34:34]),
    .decode_op_mtspr_o(out_ref[33:33]),
    .decode_op_rfe_o(out_ref[32:32]),
    .decode_op_setflag_o(out_ref[31:31]),
    .decode_op_add_o(out_ref[30:30]),
    .decode_op_mul_o(out_ref[29:29]),
    .decode_op_mul_signed_o(out_ref[28:28]),
    .decode_op_mul_unsigned_o(out_ref[27:27]),
    .decode_op_div_o(out_ref[26:26]),
    .decode_op_div_signed_o(out_ref[25:25]),
    .decode_op_div_unsigned_o(out_ref[24:24]),
    .decode_op_shift_o(out_ref[23:23]),
    .decode_op_ffl1_o(out_ref[22:22]),
    .decode_op_movhi_o(out_ref[21:21]),
    .decode_op_ext_o(out_ref[20:20]),
    .decode_op_msync_o(out_ref[19:19]),
    .decode_op_fpu_o(out_ref[18:11]),
    .decode_adder_do_sub_o(out_ref[10:10]),
    .decode_adder_do_carry_o(out_ref[9:9]),
    .decode_except_illegal_o(out_ref[8:8]),
    .decode_except_syscall_o(out_ref[7:7]),
    .decode_except_trap_o(out_ref[6:6]),
    .decode_opc_insn_o(out_ref[5:0])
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
    seed = 1289318018;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b1 : 1'b0;
      i_1 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
