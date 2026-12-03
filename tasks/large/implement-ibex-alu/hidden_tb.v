// Hidden tests: 5000 cycles of seeded random inputs (seed 1709940481); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 166;
  reg clk;
  reg [6:0] i_0;
  reg [31:0] i_1;
  reg [31:0] i_2;
  reg [0:0] i_3;
  reg [32:0] i_4;
  reg [32:0] i_5;
  reg [0:0] i_6;
  reg [63:0] i_7;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_alu dut (
    .operator_i(i_0),
    .operand_a_i(i_1),
    .operand_b_i(i_2),
    .instr_first_cycle_i(i_3),
    .multdiv_operand_a_i(i_4),
    .multdiv_operand_b_i(i_5),
    .multdiv_sel_i(i_6),
    .imd_val_q_i(i_7),
    .imd_val_d_o(out_dut[165:102]),
    .imd_val_we_o(out_dut[101:100]),
    .adder_result_o(out_dut[99:68]),
    .adder_result_ext_o(out_dut[67:34]),
    .result_o(out_dut[33:2]),
    .comparison_result_o(out_dut[1:1]),
    .is_equal_result_o(out_dut[0:0])
  );
  ibex_alu__ref ref_i (
    .operator_i(i_0),
    .operand_a_i(i_1),
    .operand_b_i(i_2),
    .instr_first_cycle_i(i_3),
    .multdiv_operand_a_i(i_4),
    .multdiv_operand_b_i(i_5),
    .multdiv_sel_i(i_6),
    .imd_val_q_i(i_7),
    .imd_val_d_o(out_ref[165:102]),
    .imd_val_we_o(out_ref[101:100]),
    .adder_result_o(out_ref[99:68]),
    .adder_result_ext_o(out_ref[67:34]),
    .result_o(out_ref[33:2]),
    .comparison_result_o(out_ref[1:1]),
    .is_equal_result_o(out_ref[0:0])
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
    seed = 1709940481;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = {$random(seed)};
      i_1 = {$random(seed)};
      i_2 = {$random(seed)};
      i_3 = {$random(seed)};
      i_4 = {$random(seed), $random(seed)};
      i_5 = {$random(seed), $random(seed)};
      i_6 = {$random(seed)};
      i_7 = {$random(seed), $random(seed)};
      #1 check;
      #1;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
