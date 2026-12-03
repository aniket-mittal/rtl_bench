// Hidden tests: 5000 cycles of seeded random inputs (seed 3838220024); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 178;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [31:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [0:0] i_15;
  reg [0:0] i_16;
  reg [0:0] i_17;
  reg [15:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [31:0] i_21;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_fetch_prontoespresso dut (
    .clk(clk),
    .rst(i_0),
    .ibus_err_i(i_1),
    .ibus_ack_i(i_2),
    .ibus_dat_i(i_3),
    .ic_enable(i_4),
    .padv_i(i_5),
    .branch_occur_i(i_6),
    .branch_dest_i(i_7),
    .ctrl_insn_done_i(i_8),
    .du_restart_i(i_9),
    .du_restart_pc_i(i_10),
    .fetch_take_exception_branch_i(i_11),
    .execute_waiting_i(i_12),
    .du_stall_i(i_13),
    .stepping_i(i_14),
    .flag_i(i_15),
    .flag_clear_i(i_16),
    .flag_set_i(i_17),
    .spr_bus_addr_i(i_18),
    .spr_bus_we_i(i_19),
    .spr_bus_stb_i(i_20),
    .spr_bus_dat_i(i_21),
    .ibus_adr_o(out_dut[177:146]),
    .ibus_req_o(out_dut[145:145]),
    .ibus_burst_o(out_dut[144:144]),
    .decode_insn_o(out_dut[143:112]),
    .fetched_pc_o(out_dut[111:80]),
    .fetch_ready_o(out_dut[79:79]),
    .fetch_rfa_adr_o(out_dut[78:74]),
    .fetch_rfb_adr_o(out_dut[73:69]),
    .fetch_rf_re_o(out_dut[68:68]),
    .pc_fetch_next_o(out_dut[67:36]),
    .decode_except_ibus_err_o(out_dut[35:35]),
    .fetch_sleep_o(out_dut[34:34]),
    .fetch_quick_branch_o(out_dut[33:33]),
    .spr_bus_dat_ic_o(out_dut[32:1]),
    .spr_bus_ack_ic_o(out_dut[0:0])
  );
  mor1kx_fetch_prontoespresso__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .ibus_err_i(i_1),
    .ibus_ack_i(i_2),
    .ibus_dat_i(i_3),
    .ic_enable(i_4),
    .padv_i(i_5),
    .branch_occur_i(i_6),
    .branch_dest_i(i_7),
    .ctrl_insn_done_i(i_8),
    .du_restart_i(i_9),
    .du_restart_pc_i(i_10),
    .fetch_take_exception_branch_i(i_11),
    .execute_waiting_i(i_12),
    .du_stall_i(i_13),
    .stepping_i(i_14),
    .flag_i(i_15),
    .flag_clear_i(i_16),
    .flag_set_i(i_17),
    .spr_bus_addr_i(i_18),
    .spr_bus_we_i(i_19),
    .spr_bus_stb_i(i_20),
    .spr_bus_dat_i(i_21),
    .ibus_adr_o(out_ref[177:146]),
    .ibus_req_o(out_ref[145:145]),
    .ibus_burst_o(out_ref[144:144]),
    .decode_insn_o(out_ref[143:112]),
    .fetched_pc_o(out_ref[111:80]),
    .fetch_ready_o(out_ref[79:79]),
    .fetch_rfa_adr_o(out_ref[78:74]),
    .fetch_rfb_adr_o(out_ref[73:69]),
    .fetch_rf_re_o(out_ref[68:68]),
    .pc_fetch_next_o(out_ref[67:36]),
    .decode_except_ibus_err_o(out_ref[35:35]),
    .fetch_sleep_o(out_ref[34:34]),
    .fetch_quick_branch_o(out_ref[33:33]),
    .spr_bus_dat_ic_o(out_ref[32:1]),
    .spr_bus_ack_ic_o(out_ref[0:0])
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
    seed = 3838220024;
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
