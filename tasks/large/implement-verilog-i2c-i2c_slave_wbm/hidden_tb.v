// Hidden tests: 5000 cycles of seeded random inputs (seed 3587461713); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 78;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [6:0] i_7;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  i2c_slave_wbm dut (
    .clk(clk),
    .rst(i_0),
    .i2c_scl_i(i_1),
    .i2c_sda_i(i_2),
    .wb_dat_i(i_3),
    .wb_ack_i(i_4),
    .wb_err_i(i_5),
    .enable(i_6),
    .device_address(i_7),
    .i2c_scl_o(out_dut[77:77]),
    .i2c_scl_t(out_dut[76:76]),
    .i2c_sda_o(out_dut[75:75]),
    .i2c_sda_t(out_dut[74:74]),
    .wb_adr_o(out_dut[73:42]),
    .wb_dat_o(out_dut[41:10]),
    .wb_we_o(out_dut[9:9]),
    .wb_sel_o(out_dut[8:5]),
    .wb_stb_o(out_dut[4:4]),
    .wb_cyc_o(out_dut[3:3]),
    .busy(out_dut[2:2]),
    .bus_addressed(out_dut[1:1]),
    .bus_active(out_dut[0:0])
  );
  i2c_slave_wbm__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .i2c_scl_i(i_1),
    .i2c_sda_i(i_2),
    .wb_dat_i(i_3),
    .wb_ack_i(i_4),
    .wb_err_i(i_5),
    .enable(i_6),
    .device_address(i_7),
    .i2c_scl_o(out_ref[77:77]),
    .i2c_scl_t(out_ref[76:76]),
    .i2c_sda_o(out_ref[75:75]),
    .i2c_sda_t(out_ref[74:74]),
    .wb_adr_o(out_ref[73:42]),
    .wb_dat_o(out_ref[41:10]),
    .wb_we_o(out_ref[9:9]),
    .wb_sel_o(out_ref[8:5]),
    .wb_stb_o(out_ref[4:4]),
    .wb_cyc_o(out_ref[3:3]),
    .busy(out_ref[2:2]),
    .bus_addressed(out_ref[1:1]),
    .bus_active(out_ref[0:0])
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
    seed = 3587461713;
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
