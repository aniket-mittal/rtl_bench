// Hidden tests: 5000 cycles of seeded random inputs (seed 1606597116); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 34;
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
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_ctrl dut (
    .clk(clk),
    .i_rst(i_0),
    .i_pc_en(i_1),
    .i_cnt12to31(i_2),
    .i_cnt0(i_3),
    .i_cnt1(i_4),
    .i_cnt2(i_5),
    .i_jump(i_6),
    .i_jal_or_jalr(i_7),
    .i_utype(i_8),
    .i_pc_rel(i_9),
    .i_trap(i_10),
    .i_iscomp(i_11),
    .i_imm(i_12),
    .i_buf(i_13),
    .i_csr_pc(i_14),
    .o_rd(out_dut[33:33]),
    .o_bad_pc(out_dut[32:32]),
    .o_ibus_adr(out_dut[31:0])
  );
  serv_ctrl__ref ref_i (
    .clk(clk),
    .i_rst(i_0),
    .i_pc_en(i_1),
    .i_cnt12to31(i_2),
    .i_cnt0(i_3),
    .i_cnt1(i_4),
    .i_cnt2(i_5),
    .i_jump(i_6),
    .i_jal_or_jalr(i_7),
    .i_utype(i_8),
    .i_pc_rel(i_9),
    .i_trap(i_10),
    .i_iscomp(i_11),
    .i_imm(i_12),
    .i_buf(i_13),
    .i_csr_pc(i_14),
    .o_rd(out_ref[33:33]),
    .o_bad_pc(out_ref[32:32]),
    .o_ibus_adr(out_ref[31:0])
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
    seed = 1606597116;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
