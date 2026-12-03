// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 52;
  localparam OW = 86;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_slave_axil_master dut (
    .clk(clk),
    .rst(in_vec[51:51]),
    .i2c_scl_i(in_vec[50:50]),
    .i2c_sda_i(in_vec[49:49]),
    .m_axil_awready(in_vec[48:48]),
    .m_axil_wready(in_vec[47:47]),
    .m_axil_bresp(in_vec[46:45]),
    .m_axil_bvalid(in_vec[44:44]),
    .m_axil_arready(in_vec[43:43]),
    .m_axil_rdata(in_vec[42:11]),
    .m_axil_rresp(in_vec[10:9]),
    .m_axil_rvalid(in_vec[8:8]),
    .enable(in_vec[7:7]),
    .device_address(in_vec[6:0]),
    .i2c_scl_o(out_vec[85:85]),
    .i2c_scl_t(out_vec[84:84]),
    .i2c_sda_o(out_vec[83:83]),
    .i2c_sda_t(out_vec[82:82]),
    .m_axil_awaddr(out_vec[81:66]),
    .m_axil_awprot(out_vec[65:63]),
    .m_axil_awvalid(out_vec[62:62]),
    .m_axil_wdata(out_vec[61:30]),
    .m_axil_wstrb(out_vec[29:26]),
    .m_axil_wvalid(out_vec[25:25]),
    .m_axil_bready(out_vec[24:24]),
    .m_axil_araddr(out_vec[23:8]),
    .m_axil_arprot(out_vec[7:5]),
    .m_axil_arvalid(out_vec[4:4]),
    .m_axil_rready(out_vec[3:3]),
    .busy(out_vec[2:2]),
    .bus_addressed(out_vec[1:1]),
    .bus_active(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 52'he9f1089b04b90;
    stim[1] = 52'he3254224c7e6b;
    stim[2] = 52'h714fca8336aa1;
    stim[3] = 52'h7ccfeb06be2f2;
    stim[4] = 52'h029090ee2730e;
    stim[5] = 52'h15f5e49594b14;
    stim[6] = 52'h4be39339c154a;
    stim[7] = 52'h5561b144b8986;
    stim[8] = 52'h3f1c60b7d387f;
    stim[9] = 52'h4994ca0c6c623;
    stim[10] = 52'h0a1fa8ab9f083;
    stim[11] = 52'h6fc30490672ff;
    stim[12] = 52'h212f47b6eaac2;
    stim[13] = 52'h31a48deeb80fb;
    stim[14] = 52'h46474ea5d694e;
    stim[15] = 52'h4e3b24b3be2e8;
    stim[16] = 52'h21e3cdd02bfff;
    stim[17] = 52'h116b394f3c6e1;
    stim[18] = 52'h2ab08cb5fe11c;
    stim[19] = 52'h3de5664e725e3;
    stim[20] = 52'h2bbfa6593d24f;
    stim[21] = 52'h51bf63b63aedc;
    stim[22] = 52'h15dacf80baec5;
    stim[23] = 52'h3ff2ce62eaed4;
    stim[24] = 52'h72cdda68339fa;
    stim[25] = 52'h6f5d114ed3a4c;
    stim[26] = 52'h586745abb28cc;
    stim[27] = 52'h20d1f784af1cd;
    stim[28] = 52'h1204e8fe93a55;
    stim[29] = 52'h2b69bb1a07c45;
    stim[30] = 52'h0f2fab616a9ed;
    stim[31] = 52'h15989b7f4ba5c;
    stim[32] = 52'h483e9c5e4f500;
    stim[33] = 52'h6f836e6890f2a;
    stim[34] = 52'h00c778309b83e;
    stim[35] = 52'h57f2c3acfe9af;
    stim[36] = 52'h683cec562f554;
    stim[37] = 52'h71fe9f32b7c79;
    stim[38] = 52'h3b878dabfbf90;
    stim[39] = 52'h15d8a9fce9cfb;
    stim[40] = 52'h02104fdc18f12;
    stim[41] = 52'h246c5b2c083c6;
    stim[42] = 52'h078988ca6d07b;
    stim[43] = 52'h45f431547c6ac;
    stim[44] = 52'h6f34259a51680;
    stim[45] = 52'h027ee3dc307c2;
    stim[46] = 52'h036d864207d8f;
    stim[47] = 52'h79a27da736649;
    stim[48] = 52'h6be3880a5c2a5;
    stim[49] = 52'h07573193a3697;
    stim[50] = 52'h289b48a5c2dd9;
    stim[51] = 52'h47d765b059a03;
    stim[52] = 52'h1c3e2851c09f2;
    stim[53] = 52'h731f102655e6e;
    stim[54] = 52'h3f40006856c81;
    stim[55] = 52'h05b53e0d39198;
    stim[56] = 52'h61dc6ecc8fa3c;
    stim[57] = 52'h150aef602d8bb;
    stim[58] = 52'h42693a7d684ae;
    stim[59] = 52'h7ebc279198c02;
    stim[60] = 52'h68c871750219f;
    stim[61] = 52'h2cda4edfb3ac0;
    stim[62] = 52'h532edd0f16280;
    stim[63] = 52'hc2a23b2663965;
    for (c = 0; c < N; c = c + 1) begin
      #1 in_vec = stim[c];
      #3 sample;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 86'h3c00010000000000000040;
      expv[1] = 86'h3c00010000000000000040;
      expv[2] = 86'h3c00010000000000000040;
      expv[3] = 86'h3c00010000000000000040;
      expv[4] = 86'h3c00010000000000000040;
      expv[5] = 86'h3c00010000000000000040;
      expv[6] = 86'h3c00010000000000000040;
      expv[7] = 86'h3c00010000000000000040;
      expv[8] = 86'h3c00010000000000000040;
      expv[9] = 86'h3c00010000000000000040;
      expv[10] = 86'h3c00010000000000000041;
      expv[11] = 86'h3c00010000000000000041;
      expv[12] = 86'h3c00010000000000000041;
      expv[13] = 86'h3c00010000000000000041;
      expv[14] = 86'h3c00010000000000000041;
      expv[15] = 86'h3c00010000000000000041;
      expv[16] = 86'h3c00010000000000000041;
      expv[17] = 86'h3c00010000000000000041;
      expv[18] = 86'h3c00010000000000000041;
      expv[19] = 86'h3c00010000000000000041;
      expv[20] = 86'h3c00010000000000000041;
      expv[21] = 86'h3c00010000000000000041;
      expv[22] = 86'h3c00010000000000000041;
      expv[23] = 86'h3c00010000000000000041;
      expv[24] = 86'h3c00010000000000000041;
      expv[25] = 86'h3c00010000000000000041;
      expv[26] = 86'h3c00010000000000000041;
      expv[27] = 86'h3c00010000000000000041;
      expv[28] = 86'h3c00010000000000000041;
      expv[29] = 86'h3c00010000000000000041;
      expv[30] = 86'h3c00010000000000000041;
      expv[31] = 86'h3c00010000000000000041;
      expv[32] = 86'h3c00010000000000000041;
      expv[33] = 86'h3c00010000000000000041;
      expv[34] = 86'h3c00010000000000000041;
      expv[35] = 86'h3c00010000000000000041;
      expv[36] = 86'h3c00010000000000000041;
      expv[37] = 86'h3c00010000000000000041;
      expv[38] = 86'h3c00010000000000000041;
      expv[39] = 86'h3c00010000000000000041;
      expv[40] = 86'h3c00010000000000000041;
      expv[41] = 86'h3c00010000000000000041;
      expv[42] = 86'h3c00010000000000000041;
      expv[43] = 86'h3c00010000000000000041;
      expv[44] = 86'h3c00010000000000000041;
      expv[45] = 86'h3c00010000000000000041;
      expv[46] = 86'h3c00010000000000000041;
      expv[47] = 86'h3c00010000000000000041;
      expv[48] = 86'h3c00010000000000000041;
      expv[49] = 86'h3c00010000000000000041;
      expv[50] = 86'h3c00010000000000000041;
      expv[51] = 86'h3c00010000000000000041;
      expv[52] = 86'h3c00010000000000000041;
      expv[53] = 86'h3c00010000000000000041;
      expv[54] = 86'h3c00010000000000000041;
      expv[55] = 86'h3c00010000000000000041;
      expv[56] = 86'h3c00010000000000000041;
      expv[57] = 86'h3c00010000000000000041;
      expv[58] = 86'h3c00010000000000000041;
      expv[59] = 86'h3c00010000000000000041;
      expv[60] = 86'h3c00010000000000000041;
      expv[61] = 86'h3c00010000000000000041;
      expv[62] = 86'h3c00010000000000000041;
      expv[63] = 86'h3c00010000000000000041;
      mismatches = 0;
      shown = 0;
      for (c = 0; c < N; c = c + 1) begin
        bad = 0;
        for (b = 0; b < OW; b = b + 1)
          if (expv[c][b] !== 1'bx && act[c][b] !== expv[c][b]) bad = 1;
        if (bad) begin
          mismatches = mismatches + 1;
          if (shown < 10) begin
            $display("MISMATCH cycle %0d: inputs=%h expected=%h got=%h", c, stim[c], expv[c], act[c]);
            shown = shown + 1;
          end
        end
      end
      if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
      else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    end
    $finish;
  end
endmodule
