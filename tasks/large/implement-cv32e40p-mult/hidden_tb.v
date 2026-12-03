// Hidden tests: 5000 cycles of seeded random inputs (seed 841881716); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 35;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [2:0] i_2;
  reg [0:0] i_3;
  reg [1:0] i_4;
  reg [31:0] i_5;
  reg [31:0] i_6;
  reg [31:0] i_7;
  reg [4:0] i_8;
  reg [1:0] i_9;
  reg [31:0] i_10;
  reg [31:0] i_11;
  reg [31:0] i_12;
  reg [0:0] i_13;
  reg [1:0] i_14;
  reg [0:0] i_15;
  reg [0:0] i_16;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cv32e40p_mult dut (
    .clk(clk),
    .rst_n(i_0),
    .enable_i(i_1),
    .operator_i(i_2),
    .short_subword_i(i_3),
    .short_signed_i(i_4),
    .op_a_i(i_5),
    .op_b_i(i_6),
    .op_c_i(i_7),
    .imm_i(i_8),
    .dot_signed_i(i_9),
    .dot_op_a_i(i_10),
    .dot_op_b_i(i_11),
    .dot_op_c_i(i_12),
    .is_clpx_i(i_13),
    .clpx_shift_i(i_14),
    .clpx_img_i(i_15),
    .ex_ready_i(i_16),
    .result_o(out_dut[34:3]),
    .multicycle_o(out_dut[2:2]),
    .mulh_active_o(out_dut[1:1]),
    .ready_o(out_dut[0:0])
  );
  cv32e40p_mult__ref ref_i (
    .clk(clk),
    .rst_n(i_0),
    .enable_i(i_1),
    .operator_i(i_2),
    .short_subword_i(i_3),
    .short_signed_i(i_4),
    .op_a_i(i_5),
    .op_b_i(i_6),
    .op_c_i(i_7),
    .imm_i(i_8),
    .dot_signed_i(i_9),
    .dot_op_a_i(i_10),
    .dot_op_b_i(i_11),
    .dot_op_c_i(i_12),
    .is_clpx_i(i_13),
    .clpx_shift_i(i_14),
    .clpx_img_i(i_15),
    .ex_ready_i(i_16),
    .result_o(out_ref[34:3]),
    .multicycle_o(out_ref[2:2]),
    .mulh_active_o(out_ref[1:1]),
    .ready_o(out_ref[0:0])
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
    seed = 841881716;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
