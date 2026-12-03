// Hidden tests: 5000 cycles of seeded random inputs (seed 399207047); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 24;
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
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_state dut (
    .i_clk(clk),
    .i_rst(i_0),
    .i_new_irq(i_1),
    .i_alu_cmp(i_2),
    .i_ctrl_misalign(i_3),
    .i_sh_done(i_4),
    .i_mem_misalign(i_5),
    .i_bne_or_bge(i_6),
    .i_cond_branch(i_7),
    .i_dbus_en(i_8),
    .i_two_stage_op(i_9),
    .i_branch_op(i_10),
    .i_shift_op(i_11),
    .i_sh_right(i_12),
    .i_alu_rd_sel1(i_13),
    .i_rd_alu_en(i_14),
    .i_e_op(i_15),
    .i_rd_op(i_16),
    .i_mdu_op(i_17),
    .i_mdu_ready(i_18),
    .i_dbus_ack(i_19),
    .i_ibus_ack(i_20),
    .i_rf_ready(i_21),
    .o_init(out_dut[23:23]),
    .o_cnt_en(out_dut[22:22]),
    .o_cnt0to3(out_dut[21:21]),
    .o_cnt12to31(out_dut[20:20]),
    .o_cnt0(out_dut[19:19]),
    .o_cnt1(out_dut[18:18]),
    .o_cnt2(out_dut[17:17]),
    .o_cnt3(out_dut[16:16]),
    .o_cnt7(out_dut[15:15]),
    .o_cnt11(out_dut[14:14]),
    .o_cnt12(out_dut[13:13]),
    .o_cnt_done(out_dut[12:12]),
    .o_bufreg_en(out_dut[11:11]),
    .o_ctrl_pc_en(out_dut[10:10]),
    .o_ctrl_jump(out_dut[9:9]),
    .o_ctrl_trap(out_dut[8:8]),
    .o_mem_bytecnt(out_dut[7:6]),
    .o_mdu_valid(out_dut[5:5]),
    .o_dbus_cyc(out_dut[4:4]),
    .o_ibus_cyc(out_dut[3:3]),
    .o_rf_rreq(out_dut[2:2]),
    .o_rf_wreq(out_dut[1:1]),
    .o_rf_rd_en(out_dut[0:0])
  );
  serv_state__ref ref_i (
    .i_clk(clk),
    .i_rst(i_0),
    .i_new_irq(i_1),
    .i_alu_cmp(i_2),
    .i_ctrl_misalign(i_3),
    .i_sh_done(i_4),
    .i_mem_misalign(i_5),
    .i_bne_or_bge(i_6),
    .i_cond_branch(i_7),
    .i_dbus_en(i_8),
    .i_two_stage_op(i_9),
    .i_branch_op(i_10),
    .i_shift_op(i_11),
    .i_sh_right(i_12),
    .i_alu_rd_sel1(i_13),
    .i_rd_alu_en(i_14),
    .i_e_op(i_15),
    .i_rd_op(i_16),
    .i_mdu_op(i_17),
    .i_mdu_ready(i_18),
    .i_dbus_ack(i_19),
    .i_ibus_ack(i_20),
    .i_rf_ready(i_21),
    .o_init(out_ref[23:23]),
    .o_cnt_en(out_ref[22:22]),
    .o_cnt0to3(out_ref[21:21]),
    .o_cnt12to31(out_ref[20:20]),
    .o_cnt0(out_ref[19:19]),
    .o_cnt1(out_ref[18:18]),
    .o_cnt2(out_ref[17:17]),
    .o_cnt3(out_ref[16:16]),
    .o_cnt7(out_ref[15:15]),
    .o_cnt11(out_ref[14:14]),
    .o_cnt12(out_ref[13:13]),
    .o_cnt_done(out_ref[12:12]),
    .o_bufreg_en(out_ref[11:11]),
    .o_ctrl_pc_en(out_ref[10:10]),
    .o_ctrl_jump(out_ref[9:9]),
    .o_ctrl_trap(out_ref[8:8]),
    .o_mem_bytecnt(out_ref[7:6]),
    .o_mdu_valid(out_ref[5:5]),
    .o_dbus_cyc(out_ref[4:4]),
    .o_ibus_cyc(out_ref[3:3]),
    .o_rf_rreq(out_ref[2:2]),
    .o_rf_wreq(out_ref[1:1]),
    .o_rf_rd_en(out_ref[0:0])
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
    seed = 399207047;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
