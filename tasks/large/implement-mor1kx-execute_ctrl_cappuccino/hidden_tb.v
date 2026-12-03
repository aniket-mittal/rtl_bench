// Hidden tests: 5000 cycles of seeded random inputs (seed 1572668221); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 183;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [0:0] i_15;
  reg [0:0] i_16;
  reg [0:0] i_17;
  reg [0:0] i_18;
  reg [1:0] i_19;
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
  reg [31:0] i_30;
  reg [31:0] i_31;
  reg [31:0] i_32;
  reg [31:0] i_33;
  reg [0:0] i_34;
  reg [0:0] i_35;
  reg [0:0] i_36;
  reg [0:0] i_37;
  reg [0:0] i_38;
  reg [0:0] i_39;
  reg [11:0] i_40;
  reg [0:0] i_41;
  reg [31:0] i_42;
  reg [0:0] i_43;
  reg [4:0] i_44;
  reg [0:0] i_45;
  reg [0:0] i_46;
  reg [0:0] i_47;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_execute_ctrl_cappuccino dut (
    .clk(clk),
    .rst(i_0),
    .padv_i(i_1),
    .padv_ctrl_i(i_2),
    .execute_except_ibus_err_i(i_3),
    .execute_except_itlb_miss_i(i_4),
    .execute_except_ipagefault_i(i_5),
    .execute_except_illegal_i(i_6),
    .execute_except_ibus_align_i(i_7),
    .execute_except_syscall_i(i_8),
    .lsu_except_dbus_i(i_9),
    .lsu_except_align_i(i_10),
    .lsu_except_dtlb_miss_i(i_11),
    .lsu_except_dpagefault_i(i_12),
    .execute_except_trap_i(i_13),
    .pipeline_flush_i(i_14),
    .op_mul_i(i_15),
    .op_lsu_load_i(i_16),
    .op_lsu_store_i(i_17),
    .op_lsu_atomic_i(i_18),
    .lsu_length_i(i_19),
    .lsu_zext_i(i_20),
    .op_msync_i(i_21),
    .op_mfspr_i(i_22),
    .op_mtspr_i(i_23),
    .alu_valid_i(i_24),
    .lsu_valid_i(i_25),
    .msync_stall_i(i_26),
    .op_jr_i(i_27),
    .op_jal_i(i_28),
    .op_rfe_i(i_29),
    .alu_result_i(i_30),
    .adder_result_i(i_31),
    .rfb_i(i_32),
    .execute_jal_result_i(i_33),
    .flag_set_i(i_34),
    .flag_clear_i(i_35),
    .carry_set_i(i_36),
    .carry_clear_i(i_37),
    .overflow_set_i(i_38),
    .overflow_clear_i(i_39),
    .fpcsr_i(i_40),
    .fpcsr_set_i(i_41),
    .pc_execute_i(i_42),
    .execute_rf_wb_i(i_43),
    .execute_rfd_adr_i(i_44),
    .execute_bubble_i(i_45),
    .ctrl_mfspr_ack_i(i_46),
    .ctrl_mtspr_ack_i(i_47),
    .ctrl_rf_wb_o(out_dut[182:182]),
    .wb_rf_wb_o(out_dut[181:181]),
    .ctrl_rfd_adr_o(out_dut[180:176]),
    .wb_rfd_adr_o(out_dut[175:171]),
    .ctrl_alu_result_o(out_dut[170:139]),
    .ctrl_lsu_adr_o(out_dut[138:107]),
    .ctrl_rfb_o(out_dut[106:75]),
    .ctrl_flag_set_o(out_dut[74:74]),
    .ctrl_flag_clear_o(out_dut[73:73]),
    .ctrl_carry_set_o(out_dut[72:72]),
    .ctrl_carry_clear_o(out_dut[71:71]),
    .ctrl_overflow_set_o(out_dut[70:70]),
    .ctrl_overflow_clear_o(out_dut[69:69]),
    .ctrl_fpcsr_o(out_dut[68:57]),
    .ctrl_fpcsr_set_o(out_dut[56:56]),
    .pc_ctrl_o(out_dut[55:24]),
    .ctrl_op_mul_o(out_dut[23:23]),
    .ctrl_op_lsu_load_o(out_dut[22:22]),
    .ctrl_op_lsu_store_o(out_dut[21:21]),
    .ctrl_op_lsu_atomic_o(out_dut[20:20]),
    .ctrl_lsu_length_o(out_dut[19:18]),
    .ctrl_lsu_zext_o(out_dut[17:17]),
    .ctrl_op_msync_o(out_dut[16:16]),
    .ctrl_op_mfspr_o(out_dut[15:15]),
    .ctrl_op_mtspr_o(out_dut[14:14]),
    .ctrl_op_rfe_o(out_dut[13:13]),
    .ctrl_except_ibus_err_o(out_dut[12:12]),
    .ctrl_except_itlb_miss_o(out_dut[11:11]),
    .ctrl_except_ipagefault_o(out_dut[10:10]),
    .ctrl_except_ibus_align_o(out_dut[9:9]),
    .ctrl_except_illegal_o(out_dut[8:8]),
    .ctrl_except_syscall_o(out_dut[7:7]),
    .ctrl_except_dbus_o(out_dut[6:6]),
    .ctrl_except_dtlb_miss_o(out_dut[5:5]),
    .ctrl_except_dpagefault_o(out_dut[4:4]),
    .ctrl_except_align_o(out_dut[3:3]),
    .ctrl_except_trap_o(out_dut[2:2]),
    .execute_valid_o(out_dut[1:1]),
    .ctrl_valid_o(out_dut[0:0])
  );
  mor1kx_execute_ctrl_cappuccino__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_i(i_1),
    .padv_ctrl_i(i_2),
    .execute_except_ibus_err_i(i_3),
    .execute_except_itlb_miss_i(i_4),
    .execute_except_ipagefault_i(i_5),
    .execute_except_illegal_i(i_6),
    .execute_except_ibus_align_i(i_7),
    .execute_except_syscall_i(i_8),
    .lsu_except_dbus_i(i_9),
    .lsu_except_align_i(i_10),
    .lsu_except_dtlb_miss_i(i_11),
    .lsu_except_dpagefault_i(i_12),
    .execute_except_trap_i(i_13),
    .pipeline_flush_i(i_14),
    .op_mul_i(i_15),
    .op_lsu_load_i(i_16),
    .op_lsu_store_i(i_17),
    .op_lsu_atomic_i(i_18),
    .lsu_length_i(i_19),
    .lsu_zext_i(i_20),
    .op_msync_i(i_21),
    .op_mfspr_i(i_22),
    .op_mtspr_i(i_23),
    .alu_valid_i(i_24),
    .lsu_valid_i(i_25),
    .msync_stall_i(i_26),
    .op_jr_i(i_27),
    .op_jal_i(i_28),
    .op_rfe_i(i_29),
    .alu_result_i(i_30),
    .adder_result_i(i_31),
    .rfb_i(i_32),
    .execute_jal_result_i(i_33),
    .flag_set_i(i_34),
    .flag_clear_i(i_35),
    .carry_set_i(i_36),
    .carry_clear_i(i_37),
    .overflow_set_i(i_38),
    .overflow_clear_i(i_39),
    .fpcsr_i(i_40),
    .fpcsr_set_i(i_41),
    .pc_execute_i(i_42),
    .execute_rf_wb_i(i_43),
    .execute_rfd_adr_i(i_44),
    .execute_bubble_i(i_45),
    .ctrl_mfspr_ack_i(i_46),
    .ctrl_mtspr_ack_i(i_47),
    .ctrl_rf_wb_o(out_ref[182:182]),
    .wb_rf_wb_o(out_ref[181:181]),
    .ctrl_rfd_adr_o(out_ref[180:176]),
    .wb_rfd_adr_o(out_ref[175:171]),
    .ctrl_alu_result_o(out_ref[170:139]),
    .ctrl_lsu_adr_o(out_ref[138:107]),
    .ctrl_rfb_o(out_ref[106:75]),
    .ctrl_flag_set_o(out_ref[74:74]),
    .ctrl_flag_clear_o(out_ref[73:73]),
    .ctrl_carry_set_o(out_ref[72:72]),
    .ctrl_carry_clear_o(out_ref[71:71]),
    .ctrl_overflow_set_o(out_ref[70:70]),
    .ctrl_overflow_clear_o(out_ref[69:69]),
    .ctrl_fpcsr_o(out_ref[68:57]),
    .ctrl_fpcsr_set_o(out_ref[56:56]),
    .pc_ctrl_o(out_ref[55:24]),
    .ctrl_op_mul_o(out_ref[23:23]),
    .ctrl_op_lsu_load_o(out_ref[22:22]),
    .ctrl_op_lsu_store_o(out_ref[21:21]),
    .ctrl_op_lsu_atomic_o(out_ref[20:20]),
    .ctrl_lsu_length_o(out_ref[19:18]),
    .ctrl_lsu_zext_o(out_ref[17:17]),
    .ctrl_op_msync_o(out_ref[16:16]),
    .ctrl_op_mfspr_o(out_ref[15:15]),
    .ctrl_op_mtspr_o(out_ref[14:14]),
    .ctrl_op_rfe_o(out_ref[13:13]),
    .ctrl_except_ibus_err_o(out_ref[12:12]),
    .ctrl_except_itlb_miss_o(out_ref[11:11]),
    .ctrl_except_ipagefault_o(out_ref[10:10]),
    .ctrl_except_ibus_align_o(out_ref[9:9]),
    .ctrl_except_illegal_o(out_ref[8:8]),
    .ctrl_except_syscall_o(out_ref[7:7]),
    .ctrl_except_dbus_o(out_ref[6:6]),
    .ctrl_except_dtlb_miss_o(out_ref[5:5]),
    .ctrl_except_dpagefault_o(out_ref[4:4]),
    .ctrl_except_align_o(out_ref[3:3]),
    .ctrl_except_trap_o(out_ref[2:2]),
    .execute_valid_o(out_ref[1:1]),
    .ctrl_valid_o(out_ref[0:0])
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
    seed = 1572668221;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
