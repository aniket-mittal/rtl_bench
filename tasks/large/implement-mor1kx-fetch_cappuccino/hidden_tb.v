// Hidden tests: 5000 cycles of seeded random inputs (seed 2993400903); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 181;
  reg clk;
  reg [0:0] i_0;
  reg [15:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [31:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [31:0] i_14;
  reg [0:0] i_15;
  reg [31:0] i_16;
  reg [0:0] i_17;
  reg [31:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [31:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_fetch_cappuccino dut (
    .clk(clk),
    .rst(i_0),
    .spr_bus_addr_i(i_1),
    .spr_bus_we_i(i_2),
    .spr_bus_stb_i(i_3),
    .spr_bus_dat_i(i_4),
    .ic_enable(i_5),
    .immu_enable_i(i_6),
    .supervisor_mode_i(i_7),
    .ibus_err_i(i_8),
    .ibus_ack_i(i_9),
    .ibus_dat_i(i_10),
    .padv_i(i_11),
    .padv_ctrl_i(i_12),
    .decode_branch_i(i_13),
    .decode_branch_target_i(i_14),
    .ctrl_branch_exception_i(i_15),
    .ctrl_branch_except_pc_i(i_16),
    .du_restart_i(i_17),
    .du_restart_pc_i(i_18),
    .decode_op_brcond_i(i_19),
    .branch_mispredict_i(i_20),
    .execute_mispredict_target_i(i_21),
    .pipeline_flush_i(i_22),
    .doing_rfe_i(i_23),
    .spr_bus_dat_ic_o(out_dut[180:149]),
    .spr_bus_ack_ic_o(out_dut[148:148]),
    .spr_bus_dat_immu_o(out_dut[147:116]),
    .spr_bus_ack_immu_o(out_dut[115:115]),
    .ic_hit_o(out_dut[114:114]),
    .ibus_req_o(out_dut[113:113]),
    .ibus_adr_o(out_dut[112:81]),
    .ibus_burst_o(out_dut[80:80]),
    .pc_decode_o(out_dut[79:48]),
    .decode_insn_o(out_dut[47:16]),
    .fetch_valid_o(out_dut[15:15]),
    .fetch_rfa_adr_o(out_dut[14:10]),
    .fetch_rfb_adr_o(out_dut[9:5]),
    .fetch_rf_adr_valid_o(out_dut[4:4]),
    .decode_except_ibus_err_o(out_dut[3:3]),
    .decode_except_itlb_miss_o(out_dut[2:2]),
    .decode_except_ipagefault_o(out_dut[1:1]),
    .fetch_exception_taken_o(out_dut[0:0])
  );
  mor1kx_fetch_cappuccino__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .spr_bus_addr_i(i_1),
    .spr_bus_we_i(i_2),
    .spr_bus_stb_i(i_3),
    .spr_bus_dat_i(i_4),
    .ic_enable(i_5),
    .immu_enable_i(i_6),
    .supervisor_mode_i(i_7),
    .ibus_err_i(i_8),
    .ibus_ack_i(i_9),
    .ibus_dat_i(i_10),
    .padv_i(i_11),
    .padv_ctrl_i(i_12),
    .decode_branch_i(i_13),
    .decode_branch_target_i(i_14),
    .ctrl_branch_exception_i(i_15),
    .ctrl_branch_except_pc_i(i_16),
    .du_restart_i(i_17),
    .du_restart_pc_i(i_18),
    .decode_op_brcond_i(i_19),
    .branch_mispredict_i(i_20),
    .execute_mispredict_target_i(i_21),
    .pipeline_flush_i(i_22),
    .doing_rfe_i(i_23),
    .spr_bus_dat_ic_o(out_ref[180:149]),
    .spr_bus_ack_ic_o(out_ref[148:148]),
    .spr_bus_dat_immu_o(out_ref[147:116]),
    .spr_bus_ack_immu_o(out_ref[115:115]),
    .ic_hit_o(out_ref[114:114]),
    .ibus_req_o(out_ref[113:113]),
    .ibus_adr_o(out_ref[112:81]),
    .ibus_burst_o(out_ref[80:80]),
    .pc_decode_o(out_ref[79:48]),
    .decode_insn_o(out_ref[47:16]),
    .fetch_valid_o(out_ref[15:15]),
    .fetch_rfa_adr_o(out_ref[14:10]),
    .fetch_rfb_adr_o(out_ref[9:5]),
    .fetch_rf_adr_valid_o(out_ref[4:4]),
    .decode_except_ibus_err_o(out_ref[3:3]),
    .decode_except_itlb_miss_o(out_ref[2:2]),
    .decode_except_ipagefault_o(out_ref[1:1]),
    .fetch_exception_taken_o(out_ref[0:0])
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
    seed = 2993400903;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
