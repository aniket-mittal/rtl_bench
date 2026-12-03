// Hidden tests: 5000 cycles of seeded random inputs (seed 3781448696); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 233;
  reg clk;
  reg [0:0] i_0;
  reg [6:0] i_1;
  reg [31:0] i_2;
  reg [31:0] i_3;
  reg [31:0] i_4;
  reg [0:0] i_5;
  reg [4:0] i_6;
  reg [4:0] i_7;
  reg [1:0] i_8;
  reg [1:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [1:0] i_12;
  reg [2:0] i_13;
  reg [31:0] i_14;
  reg [31:0] i_15;
  reg [31:0] i_16;
  reg [0:0] i_17;
  reg [0:0] i_18;
  reg [1:0] i_19;
  reg [4:0] i_20;
  reg [31:0] i_21;
  reg [31:0] i_22;
  reg [31:0] i_23;
  reg [1:0] i_24;
  reg [0:0] i_25;
  reg [1:0] i_26;
  reg [0:0] i_27;
  reg [0:0] i_28;
  reg [0:0] i_29;
  reg [0:0] i_30;
  reg [0:0] i_31;
  reg [1:0] i_32;
  reg [0:0] i_33;
  reg [5:0] i_34;
  reg [1:0] i_35;
  reg [95:0] i_36;
  reg [5:0] i_37;
  reg [4:0] i_38;
  reg [17:0] i_39;
  reg [2:0] i_40;
  reg [11:0] i_41;
  reg [1:0] i_42;
  reg [0:0] i_43;
  reg [0:0] i_44;
  reg [31:0] i_45;
  reg [0:0] i_46;
  reg [31:0] i_47;
  reg [0:0] i_48;
  reg [5:0] i_49;
  reg [0:0] i_50;
  reg [0:0] i_51;
  reg [5:0] i_52;
  reg [0:0] i_53;
  reg [31:0] i_54;
  reg [0:0] i_55;
  reg [0:0] i_56;
  reg [0:0] i_57;
  reg [0:0] i_58;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cv32e40p_ex_stage dut (
    .clk(clk),
    .rst_n(i_0),
    .alu_operator_i(i_1),
    .alu_operand_a_i(i_2),
    .alu_operand_b_i(i_3),
    .alu_operand_c_i(i_4),
    .alu_en_i(i_5),
    .bmask_a_i(i_6),
    .bmask_b_i(i_7),
    .imm_vec_ext_i(i_8),
    .alu_vec_mode_i(i_9),
    .alu_is_clpx_i(i_10),
    .alu_is_subrot_i(i_11),
    .alu_clpx_shift_i(i_12),
    .mult_operator_i(i_13),
    .mult_operand_a_i(i_14),
    .mult_operand_b_i(i_15),
    .mult_operand_c_i(i_16),
    .mult_en_i(i_17),
    .mult_sel_subword_i(i_18),
    .mult_signed_mode_i(i_19),
    .mult_imm_i(i_20),
    .mult_dot_op_a_i(i_21),
    .mult_dot_op_b_i(i_22),
    .mult_dot_op_c_i(i_23),
    .mult_dot_signed_i(i_24),
    .mult_is_clpx_i(i_25),
    .mult_clpx_shift_i(i_26),
    .mult_clpx_img_i(i_27),
    .data_req_i(i_28),
    .data_rvalid_i(i_29),
    .data_misaligned_ex_i(i_30),
    .data_misaligned_i(i_31),
    .ctrl_transfer_insn_in_dec_i(i_32),
    .apu_en_i(i_33),
    .apu_op_i(i_34),
    .apu_lat_i(i_35),
    .apu_operands_i(i_36),
    .apu_waddr_i(i_37),
    .apu_flags_i(i_38),
    .apu_read_regs_i(i_39),
    .apu_read_regs_valid_i(i_40),
    .apu_write_regs_i(i_41),
    .apu_write_regs_valid_i(i_42),
    .apu_gnt_i(i_43),
    .apu_rvalid_i(i_44),
    .apu_result_i(i_45),
    .lsu_en_i(i_46),
    .lsu_rdata_i(i_47),
    .branch_in_ex_i(i_48),
    .regfile_alu_waddr_i(i_49),
    .regfile_alu_we_i(i_50),
    .regfile_we_i(i_51),
    .regfile_waddr_i(i_52),
    .csr_access_i(i_53),
    .csr_rdata_i(i_54),
    .is_decoding_i(i_55),
    .lsu_ready_ex_i(i_56),
    .lsu_err_i(i_57),
    .wb_ready_i(i_58),
    .mult_multicycle_o(out_dut[232:232]),
    .fpu_fflags_we_o(out_dut[231:231]),
    .fpu_fflags_o(out_dut[230:226]),
    .apu_read_dep_o(out_dut[225:225]),
    .apu_read_dep_for_jalr_o(out_dut[224:224]),
    .apu_write_dep_o(out_dut[223:223]),
    .apu_perf_type_o(out_dut[222:222]),
    .apu_perf_cont_o(out_dut[221:221]),
    .apu_perf_wb_o(out_dut[220:220]),
    .apu_busy_o(out_dut[219:219]),
    .apu_ready_wb_o(out_dut[218:218]),
    .apu_req_o(out_dut[217:217]),
    .apu_operands_o(out_dut[216:121]),
    .apu_op_o(out_dut[120:115]),
    .regfile_waddr_wb_o(out_dut[114:109]),
    .regfile_we_wb_o(out_dut[108:108]),
    .regfile_we_wb_power_o(out_dut[107:107]),
    .regfile_wdata_wb_o(out_dut[106:75]),
    .regfile_alu_waddr_fw_o(out_dut[74:69]),
    .regfile_alu_we_fw_o(out_dut[68:68]),
    .regfile_alu_we_fw_power_o(out_dut[67:67]),
    .regfile_alu_wdata_fw_o(out_dut[66:35]),
    .jump_target_o(out_dut[34:3]),
    .branch_decision_o(out_dut[2:2]),
    .ex_ready_o(out_dut[1:1]),
    .ex_valid_o(out_dut[0:0])
  );
  cv32e40p_ex_stage__ref ref_i (
    .clk(clk),
    .rst_n(i_0),
    .alu_operator_i(i_1),
    .alu_operand_a_i(i_2),
    .alu_operand_b_i(i_3),
    .alu_operand_c_i(i_4),
    .alu_en_i(i_5),
    .bmask_a_i(i_6),
    .bmask_b_i(i_7),
    .imm_vec_ext_i(i_8),
    .alu_vec_mode_i(i_9),
    .alu_is_clpx_i(i_10),
    .alu_is_subrot_i(i_11),
    .alu_clpx_shift_i(i_12),
    .mult_operator_i(i_13),
    .mult_operand_a_i(i_14),
    .mult_operand_b_i(i_15),
    .mult_operand_c_i(i_16),
    .mult_en_i(i_17),
    .mult_sel_subword_i(i_18),
    .mult_signed_mode_i(i_19),
    .mult_imm_i(i_20),
    .mult_dot_op_a_i(i_21),
    .mult_dot_op_b_i(i_22),
    .mult_dot_op_c_i(i_23),
    .mult_dot_signed_i(i_24),
    .mult_is_clpx_i(i_25),
    .mult_clpx_shift_i(i_26),
    .mult_clpx_img_i(i_27),
    .data_req_i(i_28),
    .data_rvalid_i(i_29),
    .data_misaligned_ex_i(i_30),
    .data_misaligned_i(i_31),
    .ctrl_transfer_insn_in_dec_i(i_32),
    .apu_en_i(i_33),
    .apu_op_i(i_34),
    .apu_lat_i(i_35),
    .apu_operands_i(i_36),
    .apu_waddr_i(i_37),
    .apu_flags_i(i_38),
    .apu_read_regs_i(i_39),
    .apu_read_regs_valid_i(i_40),
    .apu_write_regs_i(i_41),
    .apu_write_regs_valid_i(i_42),
    .apu_gnt_i(i_43),
    .apu_rvalid_i(i_44),
    .apu_result_i(i_45),
    .lsu_en_i(i_46),
    .lsu_rdata_i(i_47),
    .branch_in_ex_i(i_48),
    .regfile_alu_waddr_i(i_49),
    .regfile_alu_we_i(i_50),
    .regfile_we_i(i_51),
    .regfile_waddr_i(i_52),
    .csr_access_i(i_53),
    .csr_rdata_i(i_54),
    .is_decoding_i(i_55),
    .lsu_ready_ex_i(i_56),
    .lsu_err_i(i_57),
    .wb_ready_i(i_58),
    .mult_multicycle_o(out_ref[232:232]),
    .fpu_fflags_we_o(out_ref[231:231]),
    .fpu_fflags_o(out_ref[230:226]),
    .apu_read_dep_o(out_ref[225:225]),
    .apu_read_dep_for_jalr_o(out_ref[224:224]),
    .apu_write_dep_o(out_ref[223:223]),
    .apu_perf_type_o(out_ref[222:222]),
    .apu_perf_cont_o(out_ref[221:221]),
    .apu_perf_wb_o(out_ref[220:220]),
    .apu_busy_o(out_ref[219:219]),
    .apu_ready_wb_o(out_ref[218:218]),
    .apu_req_o(out_ref[217:217]),
    .apu_operands_o(out_ref[216:121]),
    .apu_op_o(out_ref[120:115]),
    .regfile_waddr_wb_o(out_ref[114:109]),
    .regfile_we_wb_o(out_ref[108:108]),
    .regfile_we_wb_power_o(out_ref[107:107]),
    .regfile_wdata_wb_o(out_ref[106:75]),
    .regfile_alu_waddr_fw_o(out_ref[74:69]),
    .regfile_alu_we_fw_o(out_ref[68:68]),
    .regfile_alu_we_fw_power_o(out_ref[67:67]),
    .regfile_alu_wdata_fw_o(out_ref[66:35]),
    .jump_target_o(out_ref[34:3]),
    .branch_decision_o(out_ref[2:2]),
    .ex_ready_o(out_ref[1:1]),
    .ex_valid_o(out_ref[0:0])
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
    seed = 3781448696;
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
      i_28 = {$random(seed)};
      i_29 = {$random(seed)};
      i_30 = {$random(seed)};
      i_31 = {$random(seed)};
      i_32 = {$random(seed)};
      i_33 = {$random(seed)};
      i_34 = {$random(seed)};
      i_35 = {$random(seed)};
      i_36 = {$random(seed), $random(seed), $random(seed)};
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
