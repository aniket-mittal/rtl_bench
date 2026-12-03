// Hidden tests: 5000 cycles of seeded random inputs (seed 2277146647); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 39;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [31:0] i_5;
  reg [31:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cc_id_queue dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .clr_i(i_1),
    .inp_id_i(i_2),
    .inp_data_i(i_3),
    .inp_req_i(i_4),
    .exists_data_i(i_5),
    .exists_mask_i(i_6),
    .exists_req_i(i_7),
    .oup_id_i(i_8),
    .oup_pop_i(i_9),
    .oup_req_i(i_10),
    .inp_gnt_o(out_dut[38:38]),
    .exists_o(out_dut[37:37]),
    .exists_gnt_o(out_dut[36:36]),
    .oup_data_o(out_dut[35:4]),
    .oup_data_valid_o(out_dut[3:3]),
    .oup_gnt_o(out_dut[2:2]),
    .full_o(out_dut[1:1]),
    .empty_o(out_dut[0:0])
  );
  cc_id_queue__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .clr_i(i_1),
    .inp_id_i(i_2),
    .inp_data_i(i_3),
    .inp_req_i(i_4),
    .exists_data_i(i_5),
    .exists_mask_i(i_6),
    .exists_req_i(i_7),
    .oup_id_i(i_8),
    .oup_pop_i(i_9),
    .oup_req_i(i_10),
    .inp_gnt_o(out_ref[38:38]),
    .exists_o(out_ref[37:37]),
    .exists_gnt_o(out_ref[36:36]),
    .oup_data_o(out_ref[35:4]),
    .oup_data_valid_o(out_ref[3:3]),
    .oup_gnt_o(out_ref[2:2]),
    .full_o(out_ref[1:1]),
    .empty_o(out_ref[0:0])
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
    seed = 2277146647;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
