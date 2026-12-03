// Hidden tests: 5000 cycles of seeded random inputs (seed 243942491); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 278;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [31:0] i_6;
  reg [0:0] i_7;
  reg [31:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [31:0] i_11;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  picorv32_axi dut (
    .clk(clk),
    .resetn(i_0),
    .mem_axi_awready(i_1),
    .mem_axi_wready(i_2),
    .mem_axi_bvalid(i_3),
    .mem_axi_arready(i_4),
    .mem_axi_rvalid(i_5),
    .mem_axi_rdata(i_6),
    .pcpi_wr(i_7),
    .pcpi_rd(i_8),
    .pcpi_wait(i_9),
    .pcpi_ready(i_10),
    .irq(i_11),
    .trap(out_dut[277:277]),
    .mem_axi_awvalid(out_dut[276:276]),
    .mem_axi_awaddr(out_dut[275:244]),
    .mem_axi_awprot(out_dut[243:241]),
    .mem_axi_wvalid(out_dut[240:240]),
    .mem_axi_wdata(out_dut[239:208]),
    .mem_axi_wstrb(out_dut[207:204]),
    .mem_axi_bready(out_dut[203:203]),
    .mem_axi_arvalid(out_dut[202:202]),
    .mem_axi_araddr(out_dut[201:170]),
    .mem_axi_arprot(out_dut[169:167]),
    .mem_axi_rready(out_dut[166:166]),
    .pcpi_valid(out_dut[165:165]),
    .pcpi_insn(out_dut[164:133]),
    .pcpi_rs1(out_dut[132:101]),
    .pcpi_rs2(out_dut[100:69]),
    .eoi(out_dut[68:37]),
    .trace_valid(out_dut[36:36]),
    .trace_data(out_dut[35:0])
  );
  picorv32_axi__ref ref_i (
    .clk(clk),
    .resetn(i_0),
    .mem_axi_awready(i_1),
    .mem_axi_wready(i_2),
    .mem_axi_bvalid(i_3),
    .mem_axi_arready(i_4),
    .mem_axi_rvalid(i_5),
    .mem_axi_rdata(i_6),
    .pcpi_wr(i_7),
    .pcpi_rd(i_8),
    .pcpi_wait(i_9),
    .pcpi_ready(i_10),
    .irq(i_11),
    .trap(out_ref[277:277]),
    .mem_axi_awvalid(out_ref[276:276]),
    .mem_axi_awaddr(out_ref[275:244]),
    .mem_axi_awprot(out_ref[243:241]),
    .mem_axi_wvalid(out_ref[240:240]),
    .mem_axi_wdata(out_ref[239:208]),
    .mem_axi_wstrb(out_ref[207:204]),
    .mem_axi_bready(out_ref[203:203]),
    .mem_axi_arvalid(out_ref[202:202]),
    .mem_axi_araddr(out_ref[201:170]),
    .mem_axi_arprot(out_ref[169:167]),
    .mem_axi_rready(out_ref[166:166]),
    .pcpi_valid(out_ref[165:165]),
    .pcpi_insn(out_ref[164:133]),
    .pcpi_rs1(out_ref[132:101]),
    .pcpi_rs2(out_ref[100:69]),
    .eoi(out_ref[68:37]),
    .trace_valid(out_ref[36:36]),
    .trace_data(out_ref[35:0])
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
    seed = 243942491;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b0 : 1'b1;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
