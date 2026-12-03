// Hidden tests: 5000 cycles of seeded random inputs (seed 1701695430); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 86;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [1:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [31:0] i_8;
  reg [1:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [6:0] i_12;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  i2c_slave_axil_master dut (
    .clk(clk),
    .rst(i_0),
    .i2c_scl_i(i_1),
    .i2c_sda_i(i_2),
    .m_axil_awready(i_3),
    .m_axil_wready(i_4),
    .m_axil_bresp(i_5),
    .m_axil_bvalid(i_6),
    .m_axil_arready(i_7),
    .m_axil_rdata(i_8),
    .m_axil_rresp(i_9),
    .m_axil_rvalid(i_10),
    .enable(i_11),
    .device_address(i_12),
    .i2c_scl_o(out_dut[85:85]),
    .i2c_scl_t(out_dut[84:84]),
    .i2c_sda_o(out_dut[83:83]),
    .i2c_sda_t(out_dut[82:82]),
    .m_axil_awaddr(out_dut[81:66]),
    .m_axil_awprot(out_dut[65:63]),
    .m_axil_awvalid(out_dut[62:62]),
    .m_axil_wdata(out_dut[61:30]),
    .m_axil_wstrb(out_dut[29:26]),
    .m_axil_wvalid(out_dut[25:25]),
    .m_axil_bready(out_dut[24:24]),
    .m_axil_araddr(out_dut[23:8]),
    .m_axil_arprot(out_dut[7:5]),
    .m_axil_arvalid(out_dut[4:4]),
    .m_axil_rready(out_dut[3:3]),
    .busy(out_dut[2:2]),
    .bus_addressed(out_dut[1:1]),
    .bus_active(out_dut[0:0])
  );
  i2c_slave_axil_master__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .i2c_scl_i(i_1),
    .i2c_sda_i(i_2),
    .m_axil_awready(i_3),
    .m_axil_wready(i_4),
    .m_axil_bresp(i_5),
    .m_axil_bvalid(i_6),
    .m_axil_arready(i_7),
    .m_axil_rdata(i_8),
    .m_axil_rresp(i_9),
    .m_axil_rvalid(i_10),
    .enable(i_11),
    .device_address(i_12),
    .i2c_scl_o(out_ref[85:85]),
    .i2c_scl_t(out_ref[84:84]),
    .i2c_sda_o(out_ref[83:83]),
    .i2c_sda_t(out_ref[82:82]),
    .m_axil_awaddr(out_ref[81:66]),
    .m_axil_awprot(out_ref[65:63]),
    .m_axil_awvalid(out_ref[62:62]),
    .m_axil_wdata(out_ref[61:30]),
    .m_axil_wstrb(out_ref[29:26]),
    .m_axil_wvalid(out_ref[25:25]),
    .m_axil_bready(out_ref[24:24]),
    .m_axil_araddr(out_ref[23:8]),
    .m_axil_arprot(out_ref[7:5]),
    .m_axil_arvalid(out_ref[4:4]),
    .m_axil_rready(out_ref[3:3]),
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
    seed = 1701695430;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
