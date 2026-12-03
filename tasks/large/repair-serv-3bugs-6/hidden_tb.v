// Hidden tests: 5000 cycles of seeded random inputs (seed 1074319362); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 171;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [0:0] i_3;
  reg [31:0] i_4;
  reg [0:0] i_5;
  reg [31:0] i_6;
  reg [0:0] i_7;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_rf_top dut (
    .clk(clk),
    .i_rst(i_0),
    .i_timer_irq(i_1),
    .i_ibus_rdt(i_2),
    .i_ibus_ack(i_3),
    .i_dbus_rdt(i_4),
    .i_dbus_ack(i_5),
    .i_ext_rd(i_6),
    .i_ext_ready(i_7),
    .o_ibus_adr(out_dut[170:139]),
    .o_ibus_cyc(out_dut[138:138]),
    .o_dbus_adr(out_dut[137:106]),
    .o_dbus_dat(out_dut[105:74]),
    .o_dbus_sel(out_dut[73:70]),
    .o_dbus_we(out_dut[69:69]),
    .o_dbus_cyc(out_dut[68:68]),
    .o_ext_rs1(out_dut[67:36]),
    .o_ext_rs2(out_dut[35:4]),
    .o_ext_funct3(out_dut[3:1]),
    .o_mdu_valid(out_dut[0:0])
  );
  serv_rf_top__ref ref_i (
    .clk(clk),
    .i_rst(i_0),
    .i_timer_irq(i_1),
    .i_ibus_rdt(i_2),
    .i_ibus_ack(i_3),
    .i_dbus_rdt(i_4),
    .i_dbus_ack(i_5),
    .i_ext_rd(i_6),
    .i_ext_ready(i_7),
    .o_ibus_adr(out_ref[170:139]),
    .o_ibus_cyc(out_ref[138:138]),
    .o_dbus_adr(out_ref[137:106]),
    .o_dbus_dat(out_ref[105:74]),
    .o_dbus_sel(out_ref[73:70]),
    .o_dbus_we(out_ref[69:69]),
    .o_dbus_cyc(out_ref[68:68]),
    .o_ext_rs1(out_ref[67:36]),
    .o_ext_rs2(out_ref[35:4]),
    .o_ext_funct3(out_ref[3:1]),
    .o_mdu_valid(out_ref[0:0])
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
    seed = 1074319362;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
