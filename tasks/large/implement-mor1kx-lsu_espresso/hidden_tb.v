// Hidden tests: 5000 cycles of seeded random inputs (seed 2950852141); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 106;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [1:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [31:0] i_14;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_lsu_espresso dut (
    .clk(clk),
    .rst(i_0),
    .padv_fetch_i(i_1),
    .lsu_adr_i(i_2),
    .rfb_i(i_3),
    .op_lsu_load_i(i_4),
    .op_lsu_store_i(i_5),
    .lsu_length_i(i_6),
    .lsu_zext_i(i_7),
    .exception_taken_i(i_8),
    .du_restart_i(i_9),
    .stepping_i(i_10),
    .next_fetch_done_i(i_11),
    .dbus_err_i(i_12),
    .dbus_ack_i(i_13),
    .dbus_dat_i(i_14),
    .lsu_result_o(out_dut[105:74]),
    .lsu_valid_o(out_dut[73:73]),
    .lsu_except_dbus_o(out_dut[72:72]),
    .lsu_except_align_o(out_dut[71:71]),
    .dbus_adr_o(out_dut[70:39]),
    .dbus_req_o(out_dut[38:38]),
    .dbus_dat_o(out_dut[37:6]),
    .dbus_bsel_o(out_dut[5:2]),
    .dbus_we_o(out_dut[1:1]),
    .dbus_burst_o(out_dut[0:0])
  );
  mor1kx_lsu_espresso__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_fetch_i(i_1),
    .lsu_adr_i(i_2),
    .rfb_i(i_3),
    .op_lsu_load_i(i_4),
    .op_lsu_store_i(i_5),
    .lsu_length_i(i_6),
    .lsu_zext_i(i_7),
    .exception_taken_i(i_8),
    .du_restart_i(i_9),
    .stepping_i(i_10),
    .next_fetch_done_i(i_11),
    .dbus_err_i(i_12),
    .dbus_ack_i(i_13),
    .dbus_dat_i(i_14),
    .lsu_result_o(out_ref[105:74]),
    .lsu_valid_o(out_ref[73:73]),
    .lsu_except_dbus_o(out_ref[72:72]),
    .lsu_except_align_o(out_ref[71:71]),
    .dbus_adr_o(out_ref[70:39]),
    .dbus_req_o(out_ref[38:38]),
    .dbus_dat_o(out_ref[37:6]),
    .dbus_bsel_o(out_ref[5:2]),
    .dbus_we_o(out_ref[1:1]),
    .dbus_burst_o(out_ref[0:0])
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
    seed = 2950852141;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
