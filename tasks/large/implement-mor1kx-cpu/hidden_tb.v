// Hidden tests: 5000 cycles of seeded random inputs (seed 928822224); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 343;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [31:0] i_6;
  reg [31:0] i_7;
  reg [15:0] i_8;
  reg [0:0] i_9;
  reg [31:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [31:0] i_13;
  reg [0:0] i_14;
  reg [31:0] i_15;
  reg [0:0] i_16;
  reg [31:0] i_17;
  reg [0:0] i_18;
  reg [31:0] i_19;
  reg [0:0] i_20;
  reg [31:0] i_21;
  reg [0:0] i_22;
  reg [31:0] i_23;
  reg [0:0] i_24;
  reg [31:0] i_25;
  reg [31:0] i_26;
  reg [31:0] i_27;
  reg [0:0] i_28;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_cpu dut (
    .clk(clk),
    .rst(i_0),
    .ibus_err_i(i_1),
    .ibus_ack_i(i_2),
    .ibus_dat_i(i_3),
    .dbus_err_i(i_4),
    .dbus_ack_i(i_5),
    .dbus_dat_i(i_6),
    .irq_i(i_7),
    .du_addr_i(i_8),
    .du_stb_i(i_9),
    .du_dat_i(i_10),
    .du_we_i(i_11),
    .du_stall_i(i_12),
    .spr_bus_dat_dmmu_i(i_13),
    .spr_bus_ack_dmmu_i(i_14),
    .spr_bus_dat_immu_i(i_15),
    .spr_bus_ack_immu_i(i_16),
    .spr_bus_dat_mac_i(i_17),
    .spr_bus_ack_mac_i(i_18),
    .spr_bus_dat_pmu_i(i_19),
    .spr_bus_ack_pmu_i(i_20),
    .spr_bus_dat_pcu_i(i_21),
    .spr_bus_ack_pcu_i(i_22),
    .spr_bus_dat_fpu_i(i_23),
    .spr_bus_ack_fpu_i(i_24),
    .multicore_coreid_i(i_25),
    .multicore_numcores_i(i_26),
    .snoop_adr_i(i_27),
    .snoop_en_i(i_28),
    .ibus_adr_o(out_dut[342:311]),
    .ibus_req_o(out_dut[310:310]),
    .ibus_burst_o(out_dut[309:309]),
    .dbus_adr_o(out_dut[308:277]),
    .dbus_dat_o(out_dut[276:245]),
    .dbus_req_o(out_dut[244:244]),
    .dbus_bsel_o(out_dut[243:240]),
    .dbus_we_o(out_dut[239:239]),
    .dbus_burst_o(out_dut[238:238]),
    .du_dat_o(out_dut[237:206]),
    .du_ack_o(out_dut[205:205]),
    .du_stall_o(out_dut[204:204]),
    .traceport_exec_valid_o(out_dut[203:203]),
    .traceport_exec_pc_o(out_dut[202:171]),
    .traceport_exec_jb_o(out_dut[170:170]),
    .traceport_exec_jal_o(out_dut[169:169]),
    .traceport_exec_jr_o(out_dut[168:168]),
    .traceport_exec_jbtarget_o(out_dut[167:136]),
    .traceport_exec_insn_o(out_dut[135:104]),
    .traceport_exec_wbdata_o(out_dut[103:72]),
    .traceport_exec_wbreg_o(out_dut[71:67]),
    .traceport_exec_wben_o(out_dut[66:66]),
    .spr_bus_addr_o(out_dut[65:50]),
    .spr_bus_we_o(out_dut[49:49]),
    .spr_bus_stb_o(out_dut[48:48]),
    .spr_bus_dat_o(out_dut[47:16]),
    .spr_sr_o(out_dut[15:0])
  );
  mor1kx_cpu__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .ibus_err_i(i_1),
    .ibus_ack_i(i_2),
    .ibus_dat_i(i_3),
    .dbus_err_i(i_4),
    .dbus_ack_i(i_5),
    .dbus_dat_i(i_6),
    .irq_i(i_7),
    .du_addr_i(i_8),
    .du_stb_i(i_9),
    .du_dat_i(i_10),
    .du_we_i(i_11),
    .du_stall_i(i_12),
    .spr_bus_dat_dmmu_i(i_13),
    .spr_bus_ack_dmmu_i(i_14),
    .spr_bus_dat_immu_i(i_15),
    .spr_bus_ack_immu_i(i_16),
    .spr_bus_dat_mac_i(i_17),
    .spr_bus_ack_mac_i(i_18),
    .spr_bus_dat_pmu_i(i_19),
    .spr_bus_ack_pmu_i(i_20),
    .spr_bus_dat_pcu_i(i_21),
    .spr_bus_ack_pcu_i(i_22),
    .spr_bus_dat_fpu_i(i_23),
    .spr_bus_ack_fpu_i(i_24),
    .multicore_coreid_i(i_25),
    .multicore_numcores_i(i_26),
    .snoop_adr_i(i_27),
    .snoop_en_i(i_28),
    .ibus_adr_o(out_ref[342:311]),
    .ibus_req_o(out_ref[310:310]),
    .ibus_burst_o(out_ref[309:309]),
    .dbus_adr_o(out_ref[308:277]),
    .dbus_dat_o(out_ref[276:245]),
    .dbus_req_o(out_ref[244:244]),
    .dbus_bsel_o(out_ref[243:240]),
    .dbus_we_o(out_ref[239:239]),
    .dbus_burst_o(out_ref[238:238]),
    .du_dat_o(out_ref[237:206]),
    .du_ack_o(out_ref[205:205]),
    .du_stall_o(out_ref[204:204]),
    .traceport_exec_valid_o(out_ref[203:203]),
    .traceport_exec_pc_o(out_ref[202:171]),
    .traceport_exec_jb_o(out_ref[170:170]),
    .traceport_exec_jal_o(out_ref[169:169]),
    .traceport_exec_jr_o(out_ref[168:168]),
    .traceport_exec_jbtarget_o(out_ref[167:136]),
    .traceport_exec_insn_o(out_ref[135:104]),
    .traceport_exec_wbdata_o(out_ref[103:72]),
    .traceport_exec_wbreg_o(out_ref[71:67]),
    .traceport_exec_wben_o(out_ref[66:66]),
    .spr_bus_addr_o(out_ref[65:50]),
    .spr_bus_we_o(out_ref[49:49]),
    .spr_bus_stb_o(out_ref[48:48]),
    .spr_bus_dat_o(out_ref[47:16]),
    .spr_sr_o(out_ref[15:0])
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
    seed = 928822224;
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
