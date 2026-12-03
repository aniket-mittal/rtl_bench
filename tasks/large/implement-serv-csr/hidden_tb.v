// Hidden tests: 5000 cycles of seeded random inputs (seed 3162992830); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 3;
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
  reg [1:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_csr dut (
    .i_clk(clk),
    .i_rst(i_0),
    .i_trig_irq(i_1),
    .i_en(i_2),
    .i_cnt0to3(i_3),
    .i_cnt3(i_4),
    .i_cnt7(i_5),
    .i_cnt11(i_6),
    .i_cnt12(i_7),
    .i_cnt_done(i_8),
    .i_mem_op(i_9),
    .i_mtip(i_10),
    .i_trap(i_11),
    .i_e_op(i_12),
    .i_ebreak(i_13),
    .i_mem_cmd(i_14),
    .i_mstatus_en(i_15),
    .i_mie_en(i_16),
    .i_mcause_en(i_17),
    .i_csr_source(i_18),
    .i_mret(i_19),
    .i_csr_d_sel(i_20),
    .i_rf_csr_out(i_21),
    .i_csr_imm(i_22),
    .i_rs1(i_23),
    .o_new_irq(out_dut[2:2]),
    .o_csr_in(out_dut[1:1]),
    .o_q(out_dut[0:0])
  );
  serv_csr__ref ref_i (
    .i_clk(clk),
    .i_rst(i_0),
    .i_trig_irq(i_1),
    .i_en(i_2),
    .i_cnt0to3(i_3),
    .i_cnt3(i_4),
    .i_cnt7(i_5),
    .i_cnt11(i_6),
    .i_cnt12(i_7),
    .i_cnt_done(i_8),
    .i_mem_op(i_9),
    .i_mtip(i_10),
    .i_trap(i_11),
    .i_e_op(i_12),
    .i_ebreak(i_13),
    .i_mem_cmd(i_14),
    .i_mstatus_en(i_15),
    .i_mie_en(i_16),
    .i_mcause_en(i_17),
    .i_csr_source(i_18),
    .i_mret(i_19),
    .i_csr_d_sel(i_20),
    .i_rf_csr_out(i_21),
    .i_csr_imm(i_22),
    .i_rs1(i_23),
    .o_new_irq(out_ref[2:2]),
    .o_csr_in(out_ref[1:1]),
    .o_q(out_ref[0:0])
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
    seed = 3162992830;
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
