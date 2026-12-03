// Hidden tests: 5000 cycles of seeded random inputs (seed 2087347152); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 114;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [31:0] i_5;
  reg [0:0] i_6;
  reg [1:0] i_7;
  reg [31:0] i_8;
  reg [1:0] i_9;
  reg [0:0] i_10;
  reg [1:0] i_11;
  reg [0:0] i_12;
  reg [31:0] i_13;
  reg [31:0] i_14;
  reg [0:0] i_15;
  reg [0:0] i_16;
  reg [5:0] i_17;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  cv32e40p_load_store_unit dut (
    .clk(clk),
    .rst_n(i_0),
    .data_gnt_i(i_1),
    .data_rvalid_i(i_2),
    .data_err_i(i_3),
    .data_err_pmp_i(i_4),
    .data_rdata_i(i_5),
    .data_we_ex_i(i_6),
    .data_type_ex_i(i_7),
    .data_wdata_ex_i(i_8),
    .data_reg_offset_ex_i(i_9),
    .data_load_event_ex_i(i_10),
    .data_sign_ext_ex_i(i_11),
    .data_req_ex_i(i_12),
    .operand_a_ex_i(i_13),
    .operand_b_ex_i(i_14),
    .addr_useincr_ex_i(i_15),
    .data_misaligned_ex_i(i_16),
    .data_atop_ex_i(i_17),
    .data_req_o(out_dut[113:113]),
    .data_addr_o(out_dut[112:81]),
    .data_we_o(out_dut[80:80]),
    .data_be_o(out_dut[79:76]),
    .data_wdata_o(out_dut[75:44]),
    .data_rdata_ex_o(out_dut[43:12]),
    .data_misaligned_o(out_dut[11:11]),
    .data_atop_o(out_dut[10:5]),
    .p_elw_start_o(out_dut[4:4]),
    .p_elw_finish_o(out_dut[3:3]),
    .lsu_ready_ex_o(out_dut[2:2]),
    .lsu_ready_wb_o(out_dut[1:1]),
    .busy_o(out_dut[0:0])
  );
  cv32e40p_load_store_unit__ref ref_i (
    .clk(clk),
    .rst_n(i_0),
    .data_gnt_i(i_1),
    .data_rvalid_i(i_2),
    .data_err_i(i_3),
    .data_err_pmp_i(i_4),
    .data_rdata_i(i_5),
    .data_we_ex_i(i_6),
    .data_type_ex_i(i_7),
    .data_wdata_ex_i(i_8),
    .data_reg_offset_ex_i(i_9),
    .data_load_event_ex_i(i_10),
    .data_sign_ext_ex_i(i_11),
    .data_req_ex_i(i_12),
    .operand_a_ex_i(i_13),
    .operand_b_ex_i(i_14),
    .addr_useincr_ex_i(i_15),
    .data_misaligned_ex_i(i_16),
    .data_atop_ex_i(i_17),
    .data_req_o(out_ref[113:113]),
    .data_addr_o(out_ref[112:81]),
    .data_we_o(out_ref[80:80]),
    .data_be_o(out_ref[79:76]),
    .data_wdata_o(out_ref[75:44]),
    .data_rdata_ex_o(out_ref[43:12]),
    .data_misaligned_o(out_ref[11:11]),
    .data_atop_o(out_ref[10:5]),
    .p_elw_start_o(out_ref[4:4]),
    .p_elw_finish_o(out_ref[3:3]),
    .lsu_ready_ex_o(out_ref[2:2]),
    .lsu_ready_wb_o(out_ref[1:1]),
    .busy_o(out_ref[0:0])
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
    seed = 2087347152;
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
      i_17 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
