// Hidden tests: 5000 cycles of seeded random inputs (seed 698675110); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 111;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [0:0] i_3;
  reg [3:0] i_4;
  reg [31:0] i_5;
  reg [5:0] i_6;
  reg [0:0] i_7;
  reg [31:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cv32e40p_obi_interface dut (
    .clk(clk),
    .rst_n(i_0),
    .trans_valid_i(i_1),
    .trans_addr_i(i_2),
    .trans_we_i(i_3),
    .trans_be_i(i_4),
    .trans_wdata_i(i_5),
    .trans_atop_i(i_6),
    .obi_gnt_i(i_7),
    .obi_rdata_i(i_8),
    .obi_rvalid_i(i_9),
    .obi_err_i(i_10),
    .trans_ready_o(out_dut[110:110]),
    .resp_valid_o(out_dut[109:109]),
    .resp_rdata_o(out_dut[108:77]),
    .resp_err_o(out_dut[76:76]),
    .obi_req_o(out_dut[75:75]),
    .obi_addr_o(out_dut[74:43]),
    .obi_we_o(out_dut[42:42]),
    .obi_be_o(out_dut[41:38]),
    .obi_wdata_o(out_dut[37:6]),
    .obi_atop_o(out_dut[5:0])
  );
  cv32e40p_obi_interface__ref ref_i (
    .clk(clk),
    .rst_n(i_0),
    .trans_valid_i(i_1),
    .trans_addr_i(i_2),
    .trans_we_i(i_3),
    .trans_be_i(i_4),
    .trans_wdata_i(i_5),
    .trans_atop_i(i_6),
    .obi_gnt_i(i_7),
    .obi_rdata_i(i_8),
    .obi_rvalid_i(i_9),
    .obi_err_i(i_10),
    .trans_ready_o(out_ref[110:110]),
    .resp_valid_o(out_ref[109:109]),
    .resp_rdata_o(out_ref[108:77]),
    .resp_err_o(out_ref[76:76]),
    .obi_req_o(out_ref[75:75]),
    .obi_addr_o(out_ref[74:43]),
    .obi_we_o(out_ref[42:42]),
    .obi_be_o(out_ref[41:38]),
    .obi_wdata_o(out_ref[37:6]),
    .obi_atop_o(out_ref[5:0])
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
    seed = 698675110;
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
