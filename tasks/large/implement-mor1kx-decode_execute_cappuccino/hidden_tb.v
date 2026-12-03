// Hidden tests: 5000 cycles of seeded random inputs (seed 403006857); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 259;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [31:0] i_3;
  reg [31:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [3:0] i_7;
  reg [3:0] i_8;
  reg [15:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [9:0] i_14;
  reg [4:0] i_15;
  reg [4:0] i_16;
  reg [4:0] i_17;
  reg [4:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  reg [0:0] i_24;
  reg [0:0] i_25;
  reg [0:0] i_26;
  reg [0:0] i_27;
  reg [0:0] i_28;
  reg [0:0] i_29;
  reg [0:0] i_30;
  reg [0:0] i_31;
  reg [0:0] i_32;
  reg [0:0] i_33;
  reg [0:0] i_34;
  reg [1:0] i_35;
  reg [0:0] i_36;
  reg [0:0] i_37;
  reg [0:0] i_38;
  reg [0:0] i_39;
  reg [0:0] i_40;
  reg [0:0] i_41;
  reg [0:0] i_42;
  reg [0:0] i_43;
  reg [0:0] i_44;
  reg [0:0] i_45;
  reg [0:0] i_46;
  reg [0:0] i_47;
  reg [0:0] i_48;
  reg [0:0] i_49;
  reg [0:0] i_50;
  reg [0:0] i_51;
  reg [7:0] i_52;
  reg [5:0] i_53;
  reg [0:0] i_54;
  reg [0:0] i_55;
  reg [0:0] i_56;
  reg [0:0] i_57;
  reg [0:0] i_58;
  reg [0:0] i_59;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_decode_execute_cappuccino dut (
    .clk(clk),
    .rst(i_0),
    .padv_i(i_1),
    .pc_decode_i(i_2),
    .decode_rfb_i(i_3),
    .execute_rfb_i(i_4),
    .predicted_flag_i(i_5),
    .pipeline_flush_i(i_6),
    .decode_opc_alu_i(i_7),
    .decode_opc_alu_secondary_i(i_8),
    .decode_imm16_i(i_9),
    .decode_immediate_i(i_10),
    .decode_immediate_sel_i(i_11),
    .decode_adder_do_sub_i(i_12),
    .decode_adder_do_carry_i(i_13),
    .decode_immjbr_upper_i(i_14),
    .decode_rfd_adr_i(i_15),
    .decode_rfa_adr_i(i_16),
    .decode_rfb_adr_i(i_17),
    .ctrl_rfd_adr_i(i_18),
    .ctrl_op_lsu_load_i(i_19),
    .ctrl_op_mfspr_i(i_20),
    .ctrl_op_mul_i(i_21),
    .decode_rf_wb_i(i_22),
    .decode_op_alu_i(i_23),
    .decode_op_setflag_i(i_24),
    .decode_op_jbr_i(i_25),
    .decode_op_jr_i(i_26),
    .decode_op_jal_i(i_27),
    .decode_op_bf_i(i_28),
    .decode_op_bnf_i(i_29),
    .decode_op_brcond_i(i_30),
    .decode_op_branch_i(i_31),
    .decode_op_lsu_load_i(i_32),
    .decode_op_lsu_store_i(i_33),
    .decode_op_lsu_atomic_i(i_34),
    .decode_lsu_length_i(i_35),
    .decode_lsu_zext_i(i_36),
    .decode_op_mfspr_i(i_37),
    .decode_op_mtspr_i(i_38),
    .decode_op_rfe_i(i_39),
    .decode_op_add_i(i_40),
    .decode_op_mul_i(i_41),
    .decode_op_mul_signed_i(i_42),
    .decode_op_mul_unsigned_i(i_43),
    .decode_op_div_i(i_44),
    .decode_op_div_signed_i(i_45),
    .decode_op_div_unsigned_i(i_46),
    .decode_op_shift_i(i_47),
    .decode_op_ffl1_i(i_48),
    .decode_op_movhi_i(i_49),
    .decode_op_ext_i(i_50),
    .decode_op_msync_i(i_51),
    .decode_op_fpu_i(i_52),
    .decode_opc_insn_i(i_53),
    .decode_except_ibus_err_i(i_54),
    .decode_except_itlb_miss_i(i_55),
    .decode_except_ipagefault_i(i_56),
    .decode_except_illegal_i(i_57),
    .decode_except_syscall_i(i_58),
    .decode_except_trap_i(i_59),
    .execute_predicted_flag_o(out_dut[258:258]),
    .execute_mispredict_target_o(out_dut[257:226]),
    .execute_opc_alu_o(out_dut[225:222]),
    .execute_opc_alu_secondary_o(out_dut[221:218]),
    .execute_imm16_o(out_dut[217:202]),
    .execute_immediate_o(out_dut[201:170]),
    .execute_immediate_sel_o(out_dut[169:169]),
    .execute_adder_do_sub_o(out_dut[168:168]),
    .execute_adder_do_carry_o(out_dut[167:167]),
    .execute_immjbr_upper_o(out_dut[166:157]),
    .execute_rfd_adr_o(out_dut[156:152]),
    .execute_rf_wb_o(out_dut[151:151]),
    .execute_op_alu_o(out_dut[150:150]),
    .execute_op_setflag_o(out_dut[149:149]),
    .execute_op_jbr_o(out_dut[148:148]),
    .execute_op_jr_o(out_dut[147:147]),
    .execute_op_jal_o(out_dut[146:146]),
    .execute_op_brcond_o(out_dut[145:145]),
    .execute_op_branch_o(out_dut[144:144]),
    .execute_op_lsu_load_o(out_dut[143:143]),
    .execute_op_lsu_store_o(out_dut[142:142]),
    .execute_op_lsu_atomic_o(out_dut[141:141]),
    .execute_lsu_length_o(out_dut[140:139]),
    .execute_lsu_zext_o(out_dut[138:138]),
    .execute_op_mfspr_o(out_dut[137:137]),
    .execute_op_mtspr_o(out_dut[136:136]),
    .execute_op_rfe_o(out_dut[135:135]),
    .execute_op_add_o(out_dut[134:134]),
    .execute_op_mul_o(out_dut[133:133]),
    .execute_op_mul_signed_o(out_dut[132:132]),
    .execute_op_mul_unsigned_o(out_dut[131:131]),
    .execute_op_div_o(out_dut[130:130]),
    .execute_op_div_signed_o(out_dut[129:129]),
    .execute_op_div_unsigned_o(out_dut[128:128]),
    .execute_op_shift_o(out_dut[127:127]),
    .execute_op_ffl1_o(out_dut[126:126]),
    .execute_op_movhi_o(out_dut[125:125]),
    .execute_op_ext_o(out_dut[124:124]),
    .execute_op_bf_o(out_dut[123:123]),
    .execute_op_bnf_o(out_dut[122:122]),
    .execute_op_msync_o(out_dut[121:121]),
    .execute_op_fpu_o(out_dut[120:113]),
    .execute_jal_result_o(out_dut[112:81]),
    .execute_opc_insn_o(out_dut[80:75]),
    .decode_branch_o(out_dut[74:74]),
    .decode_branch_target_o(out_dut[73:42]),
    .execute_except_ibus_err_o(out_dut[41:41]),
    .execute_except_itlb_miss_o(out_dut[40:40]),
    .execute_except_ipagefault_o(out_dut[39:39]),
    .execute_except_illegal_o(out_dut[38:38]),
    .execute_except_ibus_align_o(out_dut[37:37]),
    .execute_except_syscall_o(out_dut[36:36]),
    .execute_except_trap_o(out_dut[35:35]),
    .pc_execute_o(out_dut[34:3]),
    .decode_valid_o(out_dut[2:2]),
    .decode_bubble_o(out_dut[1:1]),
    .execute_bubble_o(out_dut[0:0])
  );
  mor1kx_decode_execute_cappuccino__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_i(i_1),
    .pc_decode_i(i_2),
    .decode_rfb_i(i_3),
    .execute_rfb_i(i_4),
    .predicted_flag_i(i_5),
    .pipeline_flush_i(i_6),
    .decode_opc_alu_i(i_7),
    .decode_opc_alu_secondary_i(i_8),
    .decode_imm16_i(i_9),
    .decode_immediate_i(i_10),
    .decode_immediate_sel_i(i_11),
    .decode_adder_do_sub_i(i_12),
    .decode_adder_do_carry_i(i_13),
    .decode_immjbr_upper_i(i_14),
    .decode_rfd_adr_i(i_15),
    .decode_rfa_adr_i(i_16),
    .decode_rfb_adr_i(i_17),
    .ctrl_rfd_adr_i(i_18),
    .ctrl_op_lsu_load_i(i_19),
    .ctrl_op_mfspr_i(i_20),
    .ctrl_op_mul_i(i_21),
    .decode_rf_wb_i(i_22),
    .decode_op_alu_i(i_23),
    .decode_op_setflag_i(i_24),
    .decode_op_jbr_i(i_25),
    .decode_op_jr_i(i_26),
    .decode_op_jal_i(i_27),
    .decode_op_bf_i(i_28),
    .decode_op_bnf_i(i_29),
    .decode_op_brcond_i(i_30),
    .decode_op_branch_i(i_31),
    .decode_op_lsu_load_i(i_32),
    .decode_op_lsu_store_i(i_33),
    .decode_op_lsu_atomic_i(i_34),
    .decode_lsu_length_i(i_35),
    .decode_lsu_zext_i(i_36),
    .decode_op_mfspr_i(i_37),
    .decode_op_mtspr_i(i_38),
    .decode_op_rfe_i(i_39),
    .decode_op_add_i(i_40),
    .decode_op_mul_i(i_41),
    .decode_op_mul_signed_i(i_42),
    .decode_op_mul_unsigned_i(i_43),
    .decode_op_div_i(i_44),
    .decode_op_div_signed_i(i_45),
    .decode_op_div_unsigned_i(i_46),
    .decode_op_shift_i(i_47),
    .decode_op_ffl1_i(i_48),
    .decode_op_movhi_i(i_49),
    .decode_op_ext_i(i_50),
    .decode_op_msync_i(i_51),
    .decode_op_fpu_i(i_52),
    .decode_opc_insn_i(i_53),
    .decode_except_ibus_err_i(i_54),
    .decode_except_itlb_miss_i(i_55),
    .decode_except_ipagefault_i(i_56),
    .decode_except_illegal_i(i_57),
    .decode_except_syscall_i(i_58),
    .decode_except_trap_i(i_59),
    .execute_predicted_flag_o(out_ref[258:258]),
    .execute_mispredict_target_o(out_ref[257:226]),
    .execute_opc_alu_o(out_ref[225:222]),
    .execute_opc_alu_secondary_o(out_ref[221:218]),
    .execute_imm16_o(out_ref[217:202]),
    .execute_immediate_o(out_ref[201:170]),
    .execute_immediate_sel_o(out_ref[169:169]),
    .execute_adder_do_sub_o(out_ref[168:168]),
    .execute_adder_do_carry_o(out_ref[167:167]),
    .execute_immjbr_upper_o(out_ref[166:157]),
    .execute_rfd_adr_o(out_ref[156:152]),
    .execute_rf_wb_o(out_ref[151:151]),
    .execute_op_alu_o(out_ref[150:150]),
    .execute_op_setflag_o(out_ref[149:149]),
    .execute_op_jbr_o(out_ref[148:148]),
    .execute_op_jr_o(out_ref[147:147]),
    .execute_op_jal_o(out_ref[146:146]),
    .execute_op_brcond_o(out_ref[145:145]),
    .execute_op_branch_o(out_ref[144:144]),
    .execute_op_lsu_load_o(out_ref[143:143]),
    .execute_op_lsu_store_o(out_ref[142:142]),
    .execute_op_lsu_atomic_o(out_ref[141:141]),
    .execute_lsu_length_o(out_ref[140:139]),
    .execute_lsu_zext_o(out_ref[138:138]),
    .execute_op_mfspr_o(out_ref[137:137]),
    .execute_op_mtspr_o(out_ref[136:136]),
    .execute_op_rfe_o(out_ref[135:135]),
    .execute_op_add_o(out_ref[134:134]),
    .execute_op_mul_o(out_ref[133:133]),
    .execute_op_mul_signed_o(out_ref[132:132]),
    .execute_op_mul_unsigned_o(out_ref[131:131]),
    .execute_op_div_o(out_ref[130:130]),
    .execute_op_div_signed_o(out_ref[129:129]),
    .execute_op_div_unsigned_o(out_ref[128:128]),
    .execute_op_shift_o(out_ref[127:127]),
    .execute_op_ffl1_o(out_ref[126:126]),
    .execute_op_movhi_o(out_ref[125:125]),
    .execute_op_ext_o(out_ref[124:124]),
    .execute_op_bf_o(out_ref[123:123]),
    .execute_op_bnf_o(out_ref[122:122]),
    .execute_op_msync_o(out_ref[121:121]),
    .execute_op_fpu_o(out_ref[120:113]),
    .execute_jal_result_o(out_ref[112:81]),
    .execute_opc_insn_o(out_ref[80:75]),
    .decode_branch_o(out_ref[74:74]),
    .decode_branch_target_o(out_ref[73:42]),
    .execute_except_ibus_err_o(out_ref[41:41]),
    .execute_except_itlb_miss_o(out_ref[40:40]),
    .execute_except_ipagefault_o(out_ref[39:39]),
    .execute_except_illegal_o(out_ref[38:38]),
    .execute_except_ibus_align_o(out_ref[37:37]),
    .execute_except_syscall_o(out_ref[36:36]),
    .execute_except_trap_o(out_ref[35:35]),
    .pc_execute_o(out_ref[34:3]),
    .decode_valid_o(out_ref[2:2]),
    .decode_bubble_o(out_ref[1:1]),
    .execute_bubble_o(out_ref[0:0])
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
    seed = 403006857;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b1 : 1'b0;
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
      i_28 = {$random(seed)};
      i_29 = {$random(seed)};
      i_30 = {$random(seed)};
      i_31 = {$random(seed)};
      i_32 = {$random(seed)};
      i_33 = {$random(seed)};
      i_34 = {$random(seed)};
      i_35 = {$random(seed)};
      i_36 = {$random(seed)};
      i_37 = {$random(seed)};
      i_38 = {$random(seed)};
      i_39 = {$random(seed)};
      i_40 = {$random(seed)};
      i_41 = {$random(seed)};
      i_42 = {$random(seed)};
      i_43 = {$random(seed)};
      i_44 = {$random(seed)};
      i_45 = {$random(seed)};
      i_46 = {$random(seed)};
      i_47 = {$random(seed)};
      i_48 = {$random(seed)};
      i_49 = {$random(seed)};
      i_50 = {$random(seed)};
      i_51 = {$random(seed)};
      i_52 = {$random(seed)};
      i_53 = {$random(seed)};
      i_54 = {$random(seed)};
      i_55 = {$random(seed)};
      i_56 = {$random(seed)};
      i_57 = {$random(seed)};
      i_58 = {$random(seed)};
      i_59 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
