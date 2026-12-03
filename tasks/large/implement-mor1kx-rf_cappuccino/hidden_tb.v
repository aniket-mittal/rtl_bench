// Hidden tests: 5000 cycles of seeded random inputs (seed 1483223104); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 161;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [4:0] i_5;
  reg [4:0] i_6;
  reg [4:0] i_7;
  reg [4:0] i_8;
  reg [4:0] i_9;
  reg [4:0] i_10;
  reg [4:0] i_11;
  reg [15:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [31:0] i_15;
  reg [0:0] i_16;
  reg [0:0] i_17;
  reg [0:0] i_18;
  reg [31:0] i_19;
  reg [31:0] i_20;
  reg [0:0] i_21;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_rf_cappuccino dut (
    .clk(clk),
    .rst(i_0),
    .padv_decode_i(i_1),
    .padv_ctrl_i(i_2),
    .decode_valid_i(i_3),
    .fetch_rf_adr_valid_i(i_4),
    .fetch_rfa_adr_i(i_5),
    .fetch_rfb_adr_i(i_6),
    .decode_rfa_adr_i(i_7),
    .decode_rfb_adr_i(i_8),
    .execute_rfd_adr_i(i_9),
    .ctrl_rfd_adr_i(i_10),
    .wb_rfd_adr_i(i_11),
    .spr_bus_addr_i(i_12),
    .spr_bus_stb_i(i_13),
    .spr_bus_we_i(i_14),
    .spr_bus_dat_i(i_15),
    .execute_rf_wb_i(i_16),
    .ctrl_rf_wb_i(i_17),
    .wb_rf_wb_i(i_18),
    .result_i(i_19),
    .ctrl_alu_result_i(i_20),
    .pipeline_flush_i(i_21),
    .spr_gpr_ack_o(out_dut[160:160]),
    .spr_gpr_dat_o(out_dut[159:128]),
    .decode_rfa_o(out_dut[127:96]),
    .decode_rfb_o(out_dut[95:64]),
    .execute_rfa_o(out_dut[63:32]),
    .execute_rfb_o(out_dut[31:0])
  );
  mor1kx_rf_cappuccino__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_decode_i(i_1),
    .padv_ctrl_i(i_2),
    .decode_valid_i(i_3),
    .fetch_rf_adr_valid_i(i_4),
    .fetch_rfa_adr_i(i_5),
    .fetch_rfb_adr_i(i_6),
    .decode_rfa_adr_i(i_7),
    .decode_rfb_adr_i(i_8),
    .execute_rfd_adr_i(i_9),
    .ctrl_rfd_adr_i(i_10),
    .wb_rfd_adr_i(i_11),
    .spr_bus_addr_i(i_12),
    .spr_bus_stb_i(i_13),
    .spr_bus_we_i(i_14),
    .spr_bus_dat_i(i_15),
    .execute_rf_wb_i(i_16),
    .ctrl_rf_wb_i(i_17),
    .wb_rf_wb_i(i_18),
    .result_i(i_19),
    .ctrl_alu_result_i(i_20),
    .pipeline_flush_i(i_21),
    .spr_gpr_ack_o(out_ref[160:160]),
    .spr_gpr_dat_o(out_ref[159:128]),
    .decode_rfa_o(out_ref[127:96]),
    .decode_rfb_o(out_ref[95:64]),
    .execute_rfa_o(out_ref[63:32]),
    .execute_rfb_o(out_ref[31:0])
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
    seed = 1483223104;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b1 : 1'b0;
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
      i_18 = {$random(seed)};
      i_19 = {$random(seed)};
      i_20 = {$random(seed)};
      i_21 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
