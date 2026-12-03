// Hidden tests: 5000 cycles of seeded random inputs (seed 3155873452); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 56;
  reg clk;
  reg [0:0] i_0;
  reg [63:0] i_1;
  reg [1:0] i_2;
  reg [2:0] i_3;
  reg [3:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  fpnew_noncomp_C2090 dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .operands_i(i_1),
    .is_boxed_i(i_2),
    .rnd_mode_i(i_3),
    .op_i(i_4),
    .op_mod_i(i_5),
    .tag_i(i_6),
    .mask_i(i_7),
    .aux_i(i_8),
    .in_valid_i(i_9),
    .flush_i(i_10),
    .out_ready_i(i_11),
    .reg_ena_i(i_12),
    .in_ready_o(out_dut[55:55]),
    .result_o(out_dut[54:23]),
    .status_o(out_dut[22:18]),
    .extension_bit_o(out_dut[17:17]),
    .class_mask_o(out_dut[16:7]),
    .is_class_o(out_dut[6:6]),
    .tag_o(out_dut[5:5]),
    .mask_o(out_dut[4:4]),
    .aux_o(out_dut[3:3]),
    .out_valid_o(out_dut[2:2]),
    .busy_o(out_dut[1:1]),
    .early_out_valid_o(out_dut[0:0])
  );
  fpnew_noncomp_C2090__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .operands_i(i_1),
    .is_boxed_i(i_2),
    .rnd_mode_i(i_3),
    .op_i(i_4),
    .op_mod_i(i_5),
    .tag_i(i_6),
    .mask_i(i_7),
    .aux_i(i_8),
    .in_valid_i(i_9),
    .flush_i(i_10),
    .out_ready_i(i_11),
    .reg_ena_i(i_12),
    .in_ready_o(out_ref[55:55]),
    .result_o(out_ref[54:23]),
    .status_o(out_ref[22:18]),
    .extension_bit_o(out_ref[17:17]),
    .class_mask_o(out_ref[16:7]),
    .is_class_o(out_ref[6:6]),
    .tag_o(out_ref[5:5]),
    .mask_o(out_ref[4:4]),
    .aux_o(out_ref[3:3]),
    .out_valid_o(out_ref[2:2]),
    .busy_o(out_ref[1:1]),
    .early_out_valid_o(out_ref[0:0])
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
    seed = 3155873452;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b0 : 1'b1;
      i_1 = {$random(seed), $random(seed)};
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
