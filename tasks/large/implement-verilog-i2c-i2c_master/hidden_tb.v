// Hidden tests: 5000 cycles of seeded random inputs (seed 727647548); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 20;
  reg clk;
  reg [0:0] i_0;
  reg [6:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [7:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [15:0] i_14;
  reg [0:0] i_15;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  i2c_master dut (
    .clk(clk),
    .rst(i_0),
    .s_axis_cmd_address(i_1),
    .s_axis_cmd_start(i_2),
    .s_axis_cmd_read(i_3),
    .s_axis_cmd_write(i_4),
    .s_axis_cmd_write_multiple(i_5),
    .s_axis_cmd_stop(i_6),
    .s_axis_cmd_valid(i_7),
    .s_axis_data_tdata(i_8),
    .s_axis_data_tvalid(i_9),
    .s_axis_data_tlast(i_10),
    .m_axis_data_tready(i_11),
    .scl_i(i_12),
    .sda_i(i_13),
    .prescale(i_14),
    .stop_on_idle(i_15),
    .s_axis_cmd_ready(out_dut[19:19]),
    .s_axis_data_tready(out_dut[18:18]),
    .m_axis_data_tdata(out_dut[17:10]),
    .m_axis_data_tvalid(out_dut[9:9]),
    .m_axis_data_tlast(out_dut[8:8]),
    .scl_o(out_dut[7:7]),
    .scl_t(out_dut[6:6]),
    .sda_o(out_dut[5:5]),
    .sda_t(out_dut[4:4]),
    .busy(out_dut[3:3]),
    .bus_control(out_dut[2:2]),
    .bus_active(out_dut[1:1]),
    .missed_ack(out_dut[0:0])
  );
  i2c_master__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .s_axis_cmd_address(i_1),
    .s_axis_cmd_start(i_2),
    .s_axis_cmd_read(i_3),
    .s_axis_cmd_write(i_4),
    .s_axis_cmd_write_multiple(i_5),
    .s_axis_cmd_stop(i_6),
    .s_axis_cmd_valid(i_7),
    .s_axis_data_tdata(i_8),
    .s_axis_data_tvalid(i_9),
    .s_axis_data_tlast(i_10),
    .m_axis_data_tready(i_11),
    .scl_i(i_12),
    .sda_i(i_13),
    .prescale(i_14),
    .stop_on_idle(i_15),
    .s_axis_cmd_ready(out_ref[19:19]),
    .s_axis_data_tready(out_ref[18:18]),
    .m_axis_data_tdata(out_ref[17:10]),
    .m_axis_data_tvalid(out_ref[9:9]),
    .m_axis_data_tlast(out_ref[8:8]),
    .scl_o(out_ref[7:7]),
    .scl_t(out_ref[6:6]),
    .sda_o(out_ref[5:5]),
    .sda_t(out_ref[4:4]),
    .busy(out_ref[3:3]),
    .bus_control(out_ref[2:2]),
    .bus_active(out_ref[1:1]),
    .missed_ack(out_ref[0:0])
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
    seed = 727647548;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
