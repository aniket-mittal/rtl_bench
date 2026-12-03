// Hidden tests: 5000 cycles of seeded random inputs (seed 3330988396); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 169;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [1:0] i_5;
  reg [1:0] i_6;
  reg [31:0] i_7;
  reg [31:0] i_8;
  reg [33:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [67:0] i_13;
  reg [0:0] i_14;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_multdiv_fast dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .mult_en_i(i_1),
    .div_en_i(i_2),
    .mult_sel_i(i_3),
    .div_sel_i(i_4),
    .operator_i(i_5),
    .signed_mode_i(i_6),
    .op_a_i(i_7),
    .op_b_i(i_8),
    .alu_adder_ext_i(i_9),
    .alu_adder_i(i_10),
    .equal_to_zero_i(i_11),
    .data_ind_timing_i(i_12),
    .imd_val_q_i(i_13),
    .multdiv_ready_id_i(i_14),
    .alu_operand_a_o(out_dut[168:136]),
    .alu_operand_b_o(out_dut[135:103]),
    .imd_val_d_o(out_dut[102:35]),
    .imd_val_we_o(out_dut[34:33]),
    .multdiv_result_o(out_dut[32:1]),
    .valid_o(out_dut[0:0])
  );
  ibex_multdiv_fast__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .mult_en_i(i_1),
    .div_en_i(i_2),
    .mult_sel_i(i_3),
    .div_sel_i(i_4),
    .operator_i(i_5),
    .signed_mode_i(i_6),
    .op_a_i(i_7),
    .op_b_i(i_8),
    .alu_adder_ext_i(i_9),
    .alu_adder_i(i_10),
    .equal_to_zero_i(i_11),
    .data_ind_timing_i(i_12),
    .imd_val_q_i(i_13),
    .multdiv_ready_id_i(i_14),
    .alu_operand_a_o(out_ref[168:136]),
    .alu_operand_b_o(out_ref[135:103]),
    .imd_val_d_o(out_ref[102:35]),
    .imd_val_we_o(out_ref[34:33]),
    .multdiv_result_o(out_ref[32:1]),
    .valid_o(out_ref[0:0])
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
    seed = 3330988396;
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
      i_9 = {$random(seed), $random(seed)};
      i_10 = {$random(seed)};
      i_11 = {$random(seed)};
      i_12 = {$random(seed)};
      i_13 = {$random(seed), $random(seed), $random(seed)};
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
