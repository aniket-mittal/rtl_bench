// Hidden tests: 5000 cycles of seeded random inputs (seed 707182970); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 17;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [3:0] i_2;
  reg [0:0] i_3;
  reg [3:0] i_4;
  reg [0:0] i_5;
  reg [24:0] i_6;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_immdec dut (
    .i_clk(clk),
    .i_cnt_en(i_0),
    .i_cnt_done(i_1),
    .i_immdec_en(i_2),
    .i_csr_imm_en(i_3),
    .i_ctrl(i_4),
    .i_wb_en(i_5),
    .i_wb_rdt(i_6),
    .o_rd_addr(out_dut[16:12]),
    .o_rs1_addr(out_dut[11:7]),
    .o_rs2_addr(out_dut[6:2]),
    .o_csr_imm(out_dut[1:1]),
    .o_imm(out_dut[0:0])
  );
  serv_immdec__ref ref_i (
    .i_clk(clk),
    .i_cnt_en(i_0),
    .i_cnt_done(i_1),
    .i_immdec_en(i_2),
    .i_csr_imm_en(i_3),
    .i_ctrl(i_4),
    .i_wb_en(i_5),
    .i_wb_rdt(i_6),
    .o_rd_addr(out_ref[16:12]),
    .o_rs1_addr(out_ref[11:7]),
    .o_rs2_addr(out_ref[6:2]),
    .o_csr_imm(out_ref[1:1]),
    .o_imm(out_ref[0:0])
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
    seed = 707182970;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
