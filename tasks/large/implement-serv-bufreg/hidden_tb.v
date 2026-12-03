// Hidden tests: 5000 cycles of seeded random inputs (seed 3024748904); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 67;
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
  reg [2:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_bufreg dut (
    .i_clk(clk),
    .i_cnt0(i_0),
    .i_cnt1(i_1),
    .i_cnt_done(i_2),
    .i_en(i_3),
    .i_init(i_4),
    .i_mdu_op(i_5),
    .i_rs1_en(i_6),
    .i_imm_en(i_7),
    .i_clr_lsb(i_8),
    .i_shift_op(i_9),
    .i_right_shift_op(i_10),
    .i_shamt(i_11),
    .i_sh_signed(i_12),
    .i_rs1(i_13),
    .i_imm(i_14),
    .o_lsb(out_dut[66:65]),
    .o_q(out_dut[64:64]),
    .o_dbus_adr(out_dut[63:32]),
    .o_ext_rs1(out_dut[31:0])
  );
  serv_bufreg__ref ref_i (
    .i_clk(clk),
    .i_cnt0(i_0),
    .i_cnt1(i_1),
    .i_cnt_done(i_2),
    .i_en(i_3),
    .i_init(i_4),
    .i_mdu_op(i_5),
    .i_rs1_en(i_6),
    .i_imm_en(i_7),
    .i_clr_lsb(i_8),
    .i_shift_op(i_9),
    .i_right_shift_op(i_10),
    .i_shamt(i_11),
    .i_sh_signed(i_12),
    .i_rs1(i_13),
    .i_imm(i_14),
    .o_lsb(out_ref[66:65]),
    .o_q(out_ref[64:64]),
    .o_dbus_adr(out_ref[63:32]),
    .o_ext_rs1(out_ref[31:0])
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
    seed = 3024748904;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = {$random(seed)};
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
