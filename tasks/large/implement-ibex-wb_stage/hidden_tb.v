// Hidden tests: 5000 cycles of seeded random inputs (seed 2158533697); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 112;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [1:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [4:0] i_6;
  reg [31:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_wb_stage dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .en_wb_i(i_1),
    .instr_type_wb_i(i_2),
    .pc_id_i(i_3),
    .instr_is_compressed_id_i(i_4),
    .instr_perf_count_id_i(i_5),
    .rf_waddr_id_i(i_6),
    .rf_wdata_id_i(i_7),
    .rf_we_id_i(i_8),
    .dummy_instr_id_i(i_9),
    .rf_wdata_lsu_i(i_10),
    .rf_we_lsu_i(i_11),
    .lsu_resp_valid_i(i_12),
    .lsu_resp_err_i(i_13),
    .ready_wb_o(out_dut[111:111]),
    .rf_write_wb_o(out_dut[110:110]),
    .outstanding_load_wb_o(out_dut[109:109]),
    .outstanding_store_wb_o(out_dut[108:108]),
    .pc_wb_o(out_dut[107:76]),
    .perf_instr_ret_wb_o(out_dut[75:75]),
    .perf_instr_ret_compressed_wb_o(out_dut[74:74]),
    .perf_instr_ret_wb_spec_o(out_dut[73:73]),
    .perf_instr_ret_compressed_wb_spec_o(out_dut[72:72]),
    .rf_wdata_fwd_wb_o(out_dut[71:40]),
    .rf_waddr_wb_o(out_dut[39:35]),
    .rf_wdata_wb_o(out_dut[34:3]),
    .rf_we_wb_o(out_dut[2:2]),
    .dummy_instr_wb_o(out_dut[1:1]),
    .instr_done_wb_o(out_dut[0:0])
  );
  ibex_wb_stage__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .en_wb_i(i_1),
    .instr_type_wb_i(i_2),
    .pc_id_i(i_3),
    .instr_is_compressed_id_i(i_4),
    .instr_perf_count_id_i(i_5),
    .rf_waddr_id_i(i_6),
    .rf_wdata_id_i(i_7),
    .rf_we_id_i(i_8),
    .dummy_instr_id_i(i_9),
    .rf_wdata_lsu_i(i_10),
    .rf_we_lsu_i(i_11),
    .lsu_resp_valid_i(i_12),
    .lsu_resp_err_i(i_13),
    .ready_wb_o(out_ref[111:111]),
    .rf_write_wb_o(out_ref[110:110]),
    .outstanding_load_wb_o(out_ref[109:109]),
    .outstanding_store_wb_o(out_ref[108:108]),
    .pc_wb_o(out_ref[107:76]),
    .perf_instr_ret_wb_o(out_ref[75:75]),
    .perf_instr_ret_compressed_wb_o(out_ref[74:74]),
    .perf_instr_ret_wb_spec_o(out_ref[73:73]),
    .perf_instr_ret_compressed_wb_spec_o(out_ref[72:72]),
    .rf_wdata_fwd_wb_o(out_ref[71:40]),
    .rf_waddr_wb_o(out_ref[39:35]),
    .rf_wdata_wb_o(out_ref[34:3]),
    .rf_we_wb_o(out_ref[2:2]),
    .dummy_instr_wb_o(out_ref[1:1]),
    .instr_done_wb_o(out_ref[0:0])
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
    seed = 2158533697;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
