// Hidden tests: 5000 cycles of seeded random inputs (seed 631241438); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 211;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [31:0] i_4;
  reg [31:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [1:0] i_13;
  reg [0:0] i_14;
  reg [31:0] i_15;
  reg [15:0] i_16;
  reg [0:0] i_17;
  reg [0:0] i_18;
  reg [31:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  reg [0:0] i_24;
  reg [31:0] i_25;
  reg [0:0] i_26;
  reg [31:0] i_27;
  reg [0:0] i_28;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_lsu_cappuccino dut (
    .clk(clk),
    .rst(i_0),
    .padv_execute_i(i_1),
    .padv_ctrl_i(i_2),
    .exec_lsu_adr_i(i_3),
    .ctrl_lsu_adr_i(i_4),
    .ctrl_rfb_i(i_5),
    .exec_op_lsu_load_i(i_6),
    .exec_op_lsu_store_i(i_7),
    .exec_op_lsu_atomic_i(i_8),
    .ctrl_op_lsu_load_i(i_9),
    .ctrl_op_lsu_store_i(i_10),
    .ctrl_op_lsu_atomic_i(i_11),
    .ctrl_op_msync_i(i_12),
    .ctrl_lsu_length_i(i_13),
    .ctrl_lsu_zext_i(i_14),
    .ctrl_epcr_i(i_15),
    .spr_bus_addr_i(i_16),
    .spr_bus_we_i(i_17),
    .spr_bus_stb_i(i_18),
    .spr_bus_dat_i(i_19),
    .dc_enable_i(i_20),
    .dmmu_enable_i(i_21),
    .supervisor_mode_i(i_22),
    .dbus_err_i(i_23),
    .dbus_ack_i(i_24),
    .dbus_dat_i(i_25),
    .pipeline_flush_i(i_26),
    .snoop_adr_i(i_27),
    .snoop_en_i(i_28),
    .store_buffer_epcr_o(out_dut[210:179]),
    .lsu_result_o(out_dut[178:147]),
    .lsu_valid_o(out_dut[146:146]),
    .lsu_except_dbus_o(out_dut[145:145]),
    .lsu_except_align_o(out_dut[144:144]),
    .lsu_except_dtlb_miss_o(out_dut[143:143]),
    .lsu_except_dpagefault_o(out_dut[142:142]),
    .store_buffer_err_o(out_dut[141:141]),
    .atomic_flag_set_o(out_dut[140:140]),
    .atomic_flag_clear_o(out_dut[139:139]),
    .msync_stall_o(out_dut[138:138]),
    .spr_bus_dat_dc_o(out_dut[137:106]),
    .spr_bus_ack_dc_o(out_dut[105:105]),
    .spr_bus_dat_dmmu_o(out_dut[104:73]),
    .spr_bus_ack_dmmu_o(out_dut[72:72]),
    .dc_hit_o(out_dut[71:71]),
    .dbus_adr_o(out_dut[70:39]),
    .dbus_req_o(out_dut[38:38]),
    .dbus_dat_o(out_dut[37:6]),
    .dbus_bsel_o(out_dut[5:2]),
    .dbus_we_o(out_dut[1:1]),
    .dbus_burst_o(out_dut[0:0])
  );
  mor1kx_lsu_cappuccino__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_execute_i(i_1),
    .padv_ctrl_i(i_2),
    .exec_lsu_adr_i(i_3),
    .ctrl_lsu_adr_i(i_4),
    .ctrl_rfb_i(i_5),
    .exec_op_lsu_load_i(i_6),
    .exec_op_lsu_store_i(i_7),
    .exec_op_lsu_atomic_i(i_8),
    .ctrl_op_lsu_load_i(i_9),
    .ctrl_op_lsu_store_i(i_10),
    .ctrl_op_lsu_atomic_i(i_11),
    .ctrl_op_msync_i(i_12),
    .ctrl_lsu_length_i(i_13),
    .ctrl_lsu_zext_i(i_14),
    .ctrl_epcr_i(i_15),
    .spr_bus_addr_i(i_16),
    .spr_bus_we_i(i_17),
    .spr_bus_stb_i(i_18),
    .spr_bus_dat_i(i_19),
    .dc_enable_i(i_20),
    .dmmu_enable_i(i_21),
    .supervisor_mode_i(i_22),
    .dbus_err_i(i_23),
    .dbus_ack_i(i_24),
    .dbus_dat_i(i_25),
    .pipeline_flush_i(i_26),
    .snoop_adr_i(i_27),
    .snoop_en_i(i_28),
    .store_buffer_epcr_o(out_ref[210:179]),
    .lsu_result_o(out_ref[178:147]),
    .lsu_valid_o(out_ref[146:146]),
    .lsu_except_dbus_o(out_ref[145:145]),
    .lsu_except_align_o(out_ref[144:144]),
    .lsu_except_dtlb_miss_o(out_ref[143:143]),
    .lsu_except_dpagefault_o(out_ref[142:142]),
    .store_buffer_err_o(out_ref[141:141]),
    .atomic_flag_set_o(out_ref[140:140]),
    .atomic_flag_clear_o(out_ref[139:139]),
    .msync_stall_o(out_ref[138:138]),
    .spr_bus_dat_dc_o(out_ref[137:106]),
    .spr_bus_ack_dc_o(out_ref[105:105]),
    .spr_bus_dat_dmmu_o(out_ref[104:73]),
    .spr_bus_ack_dmmu_o(out_ref[72:72]),
    .dc_hit_o(out_ref[71:71]),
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
    seed = 631241438;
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
      i_22 = {$random(seed)};
      i_23 = {$random(seed)};
      i_24 = {$random(seed)};
      i_25 = {$random(seed)};
      i_26 = {$random(seed)};
      i_27 = {$random(seed)};
      i_28 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
