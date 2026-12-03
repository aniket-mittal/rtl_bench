// Hidden tests: 5000 cycles of seeded random inputs (seed 428122578); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 25;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [7:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [0:0] i_8;
  reg [6:0] i_9;
  reg [6:0] i_10;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  i2c_slave dut (
    .clk(clk),
    .rst(i_0),
    .release_bus(i_1),
    .s_axis_data_tdata(i_2),
    .s_axis_data_tvalid(i_3),
    .s_axis_data_tlast(i_4),
    .m_axis_data_tready(i_5),
    .scl_i(i_6),
    .sda_i(i_7),
    .enable(i_8),
    .device_address(i_9),
    .device_address_mask(i_10),
    .s_axis_data_tready(out_dut[24:24]),
    .m_axis_data_tdata(out_dut[23:16]),
    .m_axis_data_tvalid(out_dut[15:15]),
    .m_axis_data_tlast(out_dut[14:14]),
    .scl_o(out_dut[13:13]),
    .scl_t(out_dut[12:12]),
    .sda_o(out_dut[11:11]),
    .sda_t(out_dut[10:10]),
    .busy(out_dut[9:9]),
    .bus_address(out_dut[8:2]),
    .bus_addressed(out_dut[1:1]),
    .bus_active(out_dut[0:0])
  );
  i2c_slave__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .release_bus(i_1),
    .s_axis_data_tdata(i_2),
    .s_axis_data_tvalid(i_3),
    .s_axis_data_tlast(i_4),
    .m_axis_data_tready(i_5),
    .scl_i(i_6),
    .sda_i(i_7),
    .enable(i_8),
    .device_address(i_9),
    .device_address_mask(i_10),
    .s_axis_data_tready(out_ref[24:24]),
    .m_axis_data_tdata(out_ref[23:16]),
    .m_axis_data_tvalid(out_ref[15:15]),
    .m_axis_data_tlast(out_ref[14:14]),
    .scl_o(out_ref[13:13]),
    .scl_t(out_ref[12:12]),
    .sda_o(out_ref[11:11]),
    .sda_t(out_ref[10:10]),
    .busy(out_ref[9:9]),
    .bus_address(out_ref[8:2]),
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
    seed = 428122578;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
