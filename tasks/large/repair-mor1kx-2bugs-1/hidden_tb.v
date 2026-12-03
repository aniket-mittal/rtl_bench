// Hidden tests: 5000 cycles of seeded random inputs (seed 2737160981); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 324;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [31:0] i_7;
  reg [0:0] i_8;
  reg [31:0] i_9;
  reg [15:0] i_10;
  reg [0:0] i_11;
  reg [31:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [31:0] i_15;
  reg [31:0] i_16;
  reg [31:0] i_17;
  reg [0:0] i_18;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx dut (
    .clk(clk),
    .rst(i_0),
    .iwbm_err_i(i_1),
    .iwbm_ack_i(i_2),
    .iwbm_dat_i(i_3),
    .iwbm_rty_i(i_4),
    .dwbm_err_i(i_5),
    .dwbm_ack_i(i_6),
    .dwbm_dat_i(i_7),
    .dwbm_rty_i(i_8),
    .irq_i(i_9),
    .du_addr_i(i_10),
    .du_stb_i(i_11),
    .du_dat_i(i_12),
    .du_we_i(i_13),
    .du_stall_i(i_14),
    .multicore_coreid_i(i_15),
    .multicore_numcores_i(i_16),
    .snoop_adr_i(i_17),
    .snoop_en_i(i_18),
    .iwbm_adr_o(out_dut[323:292]),
    .iwbm_stb_o(out_dut[291:291]),
    .iwbm_cyc_o(out_dut[290:290]),
    .iwbm_sel_o(out_dut[289:286]),
    .iwbm_we_o(out_dut[285:285]),
    .iwbm_cti_o(out_dut[284:282]),
    .iwbm_bte_o(out_dut[281:280]),
    .iwbm_dat_o(out_dut[279:248]),
    .dwbm_adr_o(out_dut[247:216]),
    .dwbm_stb_o(out_dut[215:215]),
    .dwbm_cyc_o(out_dut[214:214]),
    .dwbm_sel_o(out_dut[213:210]),
    .dwbm_we_o(out_dut[209:209]),
    .dwbm_cti_o(out_dut[208:206]),
    .dwbm_bte_o(out_dut[205:204]),
    .dwbm_dat_o(out_dut[203:172]),
    .du_dat_o(out_dut[171:140]),
    .du_ack_o(out_dut[139:139]),
    .du_stall_o(out_dut[138:138]),
    .traceport_exec_valid_o(out_dut[137:137]),
    .traceport_exec_pc_o(out_dut[136:105]),
    .traceport_exec_jb_o(out_dut[104:104]),
    .traceport_exec_jal_o(out_dut[103:103]),
    .traceport_exec_jr_o(out_dut[102:102]),
    .traceport_exec_jbtarget_o(out_dut[101:70]),
    .traceport_exec_insn_o(out_dut[69:38]),
    .traceport_exec_wbdata_o(out_dut[37:6]),
    .traceport_exec_wbreg_o(out_dut[5:1]),
    .traceport_exec_wben_o(out_dut[0:0])
  );
  mor1kx__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .iwbm_err_i(i_1),
    .iwbm_ack_i(i_2),
    .iwbm_dat_i(i_3),
    .iwbm_rty_i(i_4),
    .dwbm_err_i(i_5),
    .dwbm_ack_i(i_6),
    .dwbm_dat_i(i_7),
    .dwbm_rty_i(i_8),
    .irq_i(i_9),
    .du_addr_i(i_10),
    .du_stb_i(i_11),
    .du_dat_i(i_12),
    .du_we_i(i_13),
    .du_stall_i(i_14),
    .multicore_coreid_i(i_15),
    .multicore_numcores_i(i_16),
    .snoop_adr_i(i_17),
    .snoop_en_i(i_18),
    .iwbm_adr_o(out_ref[323:292]),
    .iwbm_stb_o(out_ref[291:291]),
    .iwbm_cyc_o(out_ref[290:290]),
    .iwbm_sel_o(out_ref[289:286]),
    .iwbm_we_o(out_ref[285:285]),
    .iwbm_cti_o(out_ref[284:282]),
    .iwbm_bte_o(out_ref[281:280]),
    .iwbm_dat_o(out_ref[279:248]),
    .dwbm_adr_o(out_ref[247:216]),
    .dwbm_stb_o(out_ref[215:215]),
    .dwbm_cyc_o(out_ref[214:214]),
    .dwbm_sel_o(out_ref[213:210]),
    .dwbm_we_o(out_ref[209:209]),
    .dwbm_cti_o(out_ref[208:206]),
    .dwbm_bte_o(out_ref[205:204]),
    .dwbm_dat_o(out_ref[203:172]),
    .du_dat_o(out_ref[171:140]),
    .du_ack_o(out_ref[139:139]),
    .du_stall_o(out_ref[138:138]),
    .traceport_exec_valid_o(out_ref[137:137]),
    .traceport_exec_pc_o(out_ref[136:105]),
    .traceport_exec_jb_o(out_ref[104:104]),
    .traceport_exec_jal_o(out_ref[103:103]),
    .traceport_exec_jr_o(out_ref[102:102]),
    .traceport_exec_jbtarget_o(out_ref[101:70]),
    .traceport_exec_insn_o(out_ref[69:38]),
    .traceport_exec_wbdata_o(out_ref[37:6]),
    .traceport_exec_wbreg_o(out_ref[5:1]),
    .traceport_exec_wben_o(out_ref[0:0])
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
    seed = 2737160981;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
