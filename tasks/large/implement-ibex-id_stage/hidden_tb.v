// Hidden tests: 5000 cycles of seeded random inputs (seed 356215132); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 492;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [31:0] i_3;
  reg [15:0] i_4;
  reg [0:0] i_5;
  reg [1:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [31:0] i_13;
  reg [0:0] i_14;
  reg [0:0] i_15;
  reg [1:0] i_16;
  reg [67:0] i_17;
  reg [1:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  reg [31:0] i_24;
  reg [0:0] i_25;
  reg [0:0] i_26;
  reg [17:0] i_27;
  reg [0:0] i_28;
  reg [0:0] i_29;
  reg [0:0] i_30;
  reg [0:0] i_31;
  reg [0:0] i_32;
  reg [0:0] i_33;
  reg [0:0] i_34;
  reg [0:0] i_35;
  reg [0:0] i_36;
  reg [0:0] i_37;
  reg [31:0] i_38;
  reg [31:0] i_39;
  reg [31:0] i_40;
  reg [31:0] i_41;
  reg [4:0] i_42;
  reg [31:0] i_43;
  reg [0:0] i_44;
  reg [0:0] i_45;
  reg [0:0] i_46;
  reg [0:0] i_47;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_id_stage dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .instr_valid_i(i_1),
    .instr_rdata_i(i_2),
    .instr_rdata_alu_i(i_3),
    .instr_rdata_c_i(i_4),
    .instr_is_compressed_i(i_5),
    .instr_gets_expanded_i(i_6),
    .instr_bp_taken_i(i_7),
    .instr_exec_i(i_8),
    .branch_decision_i(i_9),
    .illegal_c_insn_i(i_10),
    .instr_fetch_err_i(i_11),
    .instr_fetch_err_plus2_i(i_12),
    .pc_id_i(i_13),
    .ex_valid_i(i_14),
    .lsu_resp_valid_i(i_15),
    .imd_val_we_ex_i(i_16),
    .imd_val_d_ex_i(i_17),
    .priv_mode_i(i_18),
    .csr_mstatus_tw_i(i_19),
    .illegal_csr_insn_i(i_20),
    .data_ind_timing_i(i_21),
    .lsu_req_done_i(i_22),
    .lsu_addr_incr_req_i(i_23),
    .lsu_addr_last_i(i_24),
    .csr_mstatus_mie_i(i_25),
    .irq_pending_i(i_26),
    .irqs_i(i_27),
    .irq_nm_i(i_28),
    .lsu_load_err_i(i_29),
    .lsu_load_resp_intg_err_i(i_30),
    .lsu_store_err_i(i_31),
    .lsu_store_resp_intg_err_i(i_32),
    .debug_req_i(i_33),
    .debug_single_step_i(i_34),
    .debug_ebreakm_i(i_35),
    .debug_ebreaku_i(i_36),
    .trigger_match_i(i_37),
    .result_ex_i(i_38),
    .csr_rdata_i(i_39),
    .rf_rdata_a_i(i_40),
    .rf_rdata_b_i(i_41),
    .rf_waddr_wb_i(i_42),
    .rf_wdata_fwd_wb_i(i_43),
    .rf_write_wb_i(i_44),
    .ready_wb_i(i_45),
    .outstanding_load_wb_i(i_46),
    .outstanding_store_wb_i(i_47),
    .ctrl_busy_o(out_dut[491:491]),
    .illegal_insn_o(out_dut[490:490]),
    .instr_req_o(out_dut[489:489]),
    .instr_first_cycle_id_o(out_dut[488:488]),
    .instr_valid_clear_o(out_dut[487:487]),
    .id_in_ready_o(out_dut[486:486]),
    .icache_inval_o(out_dut[485:485]),
    .pc_set_o(out_dut[484:484]),
    .pc_mux_o(out_dut[483:481]),
    .nt_branch_mispredict_o(out_dut[480:480]),
    .nt_branch_addr_o(out_dut[479:448]),
    .exc_pc_mux_o(out_dut[447:446]),
    .exc_cause_o(out_dut[445:439]),
    .alu_operator_ex_o(out_dut[438:432]),
    .alu_operand_a_ex_o(out_dut[431:400]),
    .alu_operand_b_ex_o(out_dut[399:368]),
    .imd_val_q_ex_o(out_dut[367:300]),
    .bt_a_operand_o(out_dut[299:268]),
    .bt_b_operand_o(out_dut[267:236]),
    .mult_en_ex_o(out_dut[235:235]),
    .div_en_ex_o(out_dut[234:234]),
    .mult_sel_ex_o(out_dut[233:233]),
    .div_sel_ex_o(out_dut[232:232]),
    .multdiv_operator_ex_o(out_dut[231:230]),
    .multdiv_signed_mode_ex_o(out_dut[229:228]),
    .multdiv_operand_a_ex_o(out_dut[227:196]),
    .multdiv_operand_b_ex_o(out_dut[195:164]),
    .multdiv_ready_id_o(out_dut[163:163]),
    .csr_access_o(out_dut[162:162]),
    .csr_op_o(out_dut[161:160]),
    .csr_addr_o(out_dut[159:148]),
    .csr_op_en_o(out_dut[147:147]),
    .csr_save_if_o(out_dut[146:146]),
    .csr_save_id_o(out_dut[145:145]),
    .csr_save_wb_o(out_dut[144:144]),
    .csr_restore_mret_id_o(out_dut[143:143]),
    .csr_restore_dret_id_o(out_dut[142:142]),
    .csr_save_cause_o(out_dut[141:141]),
    .csr_mtval_o(out_dut[140:109]),
    .lsu_req_o(out_dut[108:108]),
    .lsu_we_o(out_dut[107:107]),
    .lsu_type_o(out_dut[106:105]),
    .lsu_sign_ext_o(out_dut[104:104]),
    .lsu_wdata_o(out_dut[103:72]),
    .nmi_mode_o(out_dut[71:71]),
    .expecting_load_resp_o(out_dut[70:70]),
    .expecting_store_resp_o(out_dut[69:69]),
    .debug_mode_o(out_dut[68:68]),
    .debug_mode_entering_o(out_dut[67:67]),
    .debug_cause_o(out_dut[66:64]),
    .debug_csr_save_o(out_dut[63:63]),
    .rf_raddr_a_o(out_dut[62:58]),
    .rf_raddr_b_o(out_dut[57:53]),
    .rf_ren_a_o(out_dut[52:52]),
    .rf_ren_b_o(out_dut[51:51]),
    .rf_waddr_id_o(out_dut[50:46]),
    .rf_wdata_id_o(out_dut[45:14]),
    .rf_we_id_o(out_dut[13:13]),
    .rf_rd_a_wb_match_o(out_dut[12:12]),
    .rf_rd_b_wb_match_o(out_dut[11:11]),
    .en_wb_o(out_dut[10:10]),
    .instr_type_wb_o(out_dut[9:8]),
    .instr_perf_count_id_o(out_dut[7:7]),
    .perf_jump_o(out_dut[6:6]),
    .perf_branch_o(out_dut[5:5]),
    .perf_tbranch_o(out_dut[4:4]),
    .perf_dside_wait_o(out_dut[3:3]),
    .perf_mul_wait_o(out_dut[2:2]),
    .perf_div_wait_o(out_dut[1:1]),
    .instr_id_done_o(out_dut[0:0])
  );
  ibex_id_stage__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .instr_valid_i(i_1),
    .instr_rdata_i(i_2),
    .instr_rdata_alu_i(i_3),
    .instr_rdata_c_i(i_4),
    .instr_is_compressed_i(i_5),
    .instr_gets_expanded_i(i_6),
    .instr_bp_taken_i(i_7),
    .instr_exec_i(i_8),
    .branch_decision_i(i_9),
    .illegal_c_insn_i(i_10),
    .instr_fetch_err_i(i_11),
    .instr_fetch_err_plus2_i(i_12),
    .pc_id_i(i_13),
    .ex_valid_i(i_14),
    .lsu_resp_valid_i(i_15),
    .imd_val_we_ex_i(i_16),
    .imd_val_d_ex_i(i_17),
    .priv_mode_i(i_18),
    .csr_mstatus_tw_i(i_19),
    .illegal_csr_insn_i(i_20),
    .data_ind_timing_i(i_21),
    .lsu_req_done_i(i_22),
    .lsu_addr_incr_req_i(i_23),
    .lsu_addr_last_i(i_24),
    .csr_mstatus_mie_i(i_25),
    .irq_pending_i(i_26),
    .irqs_i(i_27),
    .irq_nm_i(i_28),
    .lsu_load_err_i(i_29),
    .lsu_load_resp_intg_err_i(i_30),
    .lsu_store_err_i(i_31),
    .lsu_store_resp_intg_err_i(i_32),
    .debug_req_i(i_33),
    .debug_single_step_i(i_34),
    .debug_ebreakm_i(i_35),
    .debug_ebreaku_i(i_36),
    .trigger_match_i(i_37),
    .result_ex_i(i_38),
    .csr_rdata_i(i_39),
    .rf_rdata_a_i(i_40),
    .rf_rdata_b_i(i_41),
    .rf_waddr_wb_i(i_42),
    .rf_wdata_fwd_wb_i(i_43),
    .rf_write_wb_i(i_44),
    .ready_wb_i(i_45),
    .outstanding_load_wb_i(i_46),
    .outstanding_store_wb_i(i_47),
    .ctrl_busy_o(out_ref[491:491]),
    .illegal_insn_o(out_ref[490:490]),
    .instr_req_o(out_ref[489:489]),
    .instr_first_cycle_id_o(out_ref[488:488]),
    .instr_valid_clear_o(out_ref[487:487]),
    .id_in_ready_o(out_ref[486:486]),
    .icache_inval_o(out_ref[485:485]),
    .pc_set_o(out_ref[484:484]),
    .pc_mux_o(out_ref[483:481]),
    .nt_branch_mispredict_o(out_ref[480:480]),
    .nt_branch_addr_o(out_ref[479:448]),
    .exc_pc_mux_o(out_ref[447:446]),
    .exc_cause_o(out_ref[445:439]),
    .alu_operator_ex_o(out_ref[438:432]),
    .alu_operand_a_ex_o(out_ref[431:400]),
    .alu_operand_b_ex_o(out_ref[399:368]),
    .imd_val_q_ex_o(out_ref[367:300]),
    .bt_a_operand_o(out_ref[299:268]),
    .bt_b_operand_o(out_ref[267:236]),
    .mult_en_ex_o(out_ref[235:235]),
    .div_en_ex_o(out_ref[234:234]),
    .mult_sel_ex_o(out_ref[233:233]),
    .div_sel_ex_o(out_ref[232:232]),
    .multdiv_operator_ex_o(out_ref[231:230]),
    .multdiv_signed_mode_ex_o(out_ref[229:228]),
    .multdiv_operand_a_ex_o(out_ref[227:196]),
    .multdiv_operand_b_ex_o(out_ref[195:164]),
    .multdiv_ready_id_o(out_ref[163:163]),
    .csr_access_o(out_ref[162:162]),
    .csr_op_o(out_ref[161:160]),
    .csr_addr_o(out_ref[159:148]),
    .csr_op_en_o(out_ref[147:147]),
    .csr_save_if_o(out_ref[146:146]),
    .csr_save_id_o(out_ref[145:145]),
    .csr_save_wb_o(out_ref[144:144]),
    .csr_restore_mret_id_o(out_ref[143:143]),
    .csr_restore_dret_id_o(out_ref[142:142]),
    .csr_save_cause_o(out_ref[141:141]),
    .csr_mtval_o(out_ref[140:109]),
    .lsu_req_o(out_ref[108:108]),
    .lsu_we_o(out_ref[107:107]),
    .lsu_type_o(out_ref[106:105]),
    .lsu_sign_ext_o(out_ref[104:104]),
    .lsu_wdata_o(out_ref[103:72]),
    .nmi_mode_o(out_ref[71:71]),
    .expecting_load_resp_o(out_ref[70:70]),
    .expecting_store_resp_o(out_ref[69:69]),
    .debug_mode_o(out_ref[68:68]),
    .debug_mode_entering_o(out_ref[67:67]),
    .debug_cause_o(out_ref[66:64]),
    .debug_csr_save_o(out_ref[63:63]),
    .rf_raddr_a_o(out_ref[62:58]),
    .rf_raddr_b_o(out_ref[57:53]),
    .rf_ren_a_o(out_ref[52:52]),
    .rf_ren_b_o(out_ref[51:51]),
    .rf_waddr_id_o(out_ref[50:46]),
    .rf_wdata_id_o(out_ref[45:14]),
    .rf_we_id_o(out_ref[13:13]),
    .rf_rd_a_wb_match_o(out_ref[12:12]),
    .rf_rd_b_wb_match_o(out_ref[11:11]),
    .en_wb_o(out_ref[10:10]),
    .instr_type_wb_o(out_ref[9:8]),
    .instr_perf_count_id_o(out_ref[7:7]),
    .perf_jump_o(out_ref[6:6]),
    .perf_branch_o(out_ref[5:5]),
    .perf_tbranch_o(out_ref[4:4]),
    .perf_dside_wait_o(out_ref[3:3]),
    .perf_mul_wait_o(out_ref[2:2]),
    .perf_div_wait_o(out_ref[1:1]),
    .instr_id_done_o(out_ref[0:0])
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
    seed = 356215132;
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
      i_17 = {$random(seed), $random(seed), $random(seed)};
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
