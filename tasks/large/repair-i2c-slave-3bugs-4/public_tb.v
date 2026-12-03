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
    stim[0] = 52'h81314ba82cc6a;
    stim[1] = 52'hb8c8801ebe83d;
    stim[2] = 52'h63aa0812a4e13;
    stim[3] = 52'h328f3326be727;
    stim[4] = 52'h1544d10e989a4;
    stim[5] = 52'h3ace490589a88;
    stim[6] = 52'h2399625ea499f;
    stim[7] = 52'h6c24989d669fd;
    stim[8] = 52'h2cb6c9d49c1a7;
    stim[9] = 52'h67fc134487eb2;
    stim[10] = 52'h43e0367fae909;
    stim[11] = 52'h12a90160d3580;
    stim[12] = 52'h4596253dc043e;
    stim[13] = 52'h30002fc1990aa;
    stim[14] = 52'h73d3f75a4abc6;
    stim[15] = 52'h2f95f0064f95a;
    stim[16] = 52'h4b67ae4a0a06b;
    stim[17] = 52'h3fa849cab3121;
    stim[18] = 52'h66c04f1828724;
    stim[19] = 52'h4c978d693e662;
    stim[20] = 52'h564861acc25a8;
    stim[21] = 52'h4ad5571733226;
    stim[22] = 52'h1ef81e1d33640;
    stim[23] = 52'h6c259dddbac0f;
    stim[24] = 52'h7684a49e4dda1;
    stim[25] = 52'h2ed54cee2cffa;
    stim[26] = 52'h51459cf3ad3fd;
    stim[27] = 52'h1e45fa166a968;
    stim[28] = 52'h20eb9e8da8664;
    stim[29] = 52'h3b55ea0cb4b22;
    stim[30] = 52'h1b3954c199471;
    stim[31] = 52'h09fe4a3503ee6;
    stim[32] = 52'h4727a0d568375;
    stim[33] = 52'h36e0030cf5aa1;
    stim[34] = 52'h747b688ff2368;
    stim[35] = 52'h3205538dde1e0;
    stim[36] = 52'h01568a5b352a6;
    stim[37] = 52'h749bf3cde1261;
    stim[38] = 52'h09824d755ea5e;
    stim[39] = 52'h13a3ec66c0941;
    stim[40] = 52'h09adb6a25c000;
    stim[41] = 52'h5b9cd8fe39abd;
    stim[42] = 52'h7dbc829d92604;
    stim[43] = 52'h62e9ab24cefbd;
    stim[44] = 52'h2f71727e3331d;
    stim[45] = 52'h6f6123b99dec1;
    stim[46] = 52'h6dfa93f908dc7;
    stim[47] = 52'h4f8053aefd3c3;
    stim[48] = 52'h0731cd5a960e9;
    stim[49] = 52'h7ac87a505194e;
    stim[50] = 52'h5690719c9d602;
    stim[51] = 52'h3cbad54b447ba;
    stim[52] = 52'h343780130eca2;
    stim[53] = 52'h35b264549b0a6;
    stim[54] = 52'h1b5828e8478ef;
    stim[55] = 52'h6aca4d68da359;
    stim[56] = 52'h49b057c07d3fc;
    stim[57] = 52'h65fde9c5a0ccb;
    stim[58] = 52'hb947acc557db9;
    stim[59] = 52'h3c62ac6c1885d;
    stim[60] = 52'h55d3b415f2a51;
    stim[61] = 52'h5a9b74d4fa9a8;
    stim[62] = 52'h0ae5a1efeeb35;
    stim[63] = 52'h00c729513762b;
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
      expv[10] = 86'h3c00010000000000000040;
      expv[11] = 86'h3c00010000000000000040;
      expv[12] = 86'h3c00010000000000000040;
      expv[13] = 86'h3c00010000000000000040;
      expv[14] = 86'h3c00010000000000000040;
      expv[15] = 86'h3c00010000000000000040;
      expv[16] = 86'h3c00010000000000000040;
      expv[17] = 86'h3c00010000000000000040;
      expv[18] = 86'h3c00010000000000000040;
      expv[19] = 86'h3c00010000000000000040;
      expv[20] = 86'h3c00010000000000000040;
      expv[21] = 86'h3c00010000000000000040;
      expv[22] = 86'h3c00010000000000000040;
      expv[23] = 86'h3c00010000000000000040;
      expv[24] = 86'h3c00010000000000000040;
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
      expv[59] = 86'h3c00010000000000000040;
      expv[60] = 86'h3c00010000000000000040;
      expv[61] = 86'h3c00010000000000000040;
      expv[62] = 86'h3c00010000000000000040;
      expv[63] = 86'h3c00010000000000000040;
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
