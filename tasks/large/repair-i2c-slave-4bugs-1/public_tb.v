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
    stim[0] = 52'haf8aaf095dd29;
    stim[1] = 52'hc94a162a40f37;
    stim[2] = 52'h4cae1370aa608;
    stim[3] = 52'h3d4c17f0cb0ae;
    stim[4] = 52'h1dad3bef08d65;
    stim[5] = 52'h1c147c43c8db2;
    stim[6] = 52'h8186e04acc69f;
    stim[7] = 52'h1bbd0500d8fc9;
    stim[8] = 52'h60867afe9039e;
    stim[9] = 52'h7a57cf54700dc;
    stim[10] = 52'h58586d78d18b0;
    stim[11] = 52'h243865ea9aaab;
    stim[12] = 52'h613a6eed90b29;
    stim[13] = 52'h38566548da2b9;
    stim[14] = 52'h150a9492d6abc;
    stim[15] = 52'h5c7b6e8998d18;
    stim[16] = 52'h55714b30285f5;
    stim[17] = 52'h4d1e337fbd749;
    stim[18] = 52'h4fbd2d3972e5e;
    stim[19] = 52'h2109a8944668e;
    stim[20] = 52'h1f2e09a9102c0;
    stim[21] = 52'he552833e1e53d;
    stim[22] = 52'h42d9790d80c7f;
    stim[23] = 52'h379149923e88e;
    stim[24] = 52'h7d4cd99633f99;
    stim[25] = 52'h461baeb417cfb;
    stim[26] = 52'h2bcca9d5e4464;
    stim[27] = 52'h48fb5aa8e6b2c;
    stim[28] = 52'h100034098f75f;
    stim[29] = 52'h441bc276b63e0;
    stim[30] = 52'h60e1331bb60f7;
    stim[31] = 52'h0d399b8c573b3;
    stim[32] = 52'h47fdb2bc2c811;
    stim[33] = 52'h6f46f91782810;
    stim[34] = 52'h2ade94f33e605;
    stim[35] = 52'h6e4315e5806bc;
    stim[36] = 52'h111941a1274ca;
    stim[37] = 52'h66bd868bdc242;
    stim[38] = 52'h0ef8f36db94b7;
    stim[39] = 52'h3a2bcb0ddf88c;
    stim[40] = 52'h12600f818c978;
    stim[41] = 52'h4a1bf21476e71;
    stim[42] = 52'h6d65d86775fb9;
    stim[43] = 52'h232133533da82;
    stim[44] = 52'h20d75db99f15c;
    stim[45] = 52'h01be18d39e104;
    stim[46] = 52'h35d8c9f52a93b;
    stim[47] = 52'h7e921834f4900;
    stim[48] = 52'h6de58f6921e6d;
    stim[49] = 52'h3267677fe1e50;
    stim[50] = 52'h3f921c66f0301;
    stim[51] = 52'h657efafaec43a;
    stim[52] = 52'h47d5d5d828b23;
    stim[53] = 52'h2d41aede8516e;
    stim[54] = 52'h457fc478c8e87;
    stim[55] = 52'h5f3d4863b6dfa;
    stim[56] = 52'h41e31ad82e07d;
    stim[57] = 52'h3b8b7e060e718;
    stim[58] = 52'h208285f4db5c8;
    stim[59] = 52'h6b1d3e4902448;
    stim[60] = 52'h137c9ca3edbc4;
    stim[61] = 52'h643d4bfc9b57d;
    stim[62] = 52'h71016017c2d68;
    stim[63] = 52'h3404589b40cc9;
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
      expv[25] = 86'h3c00010000000000000040;
      expv[26] = 86'h3c00010000000000000040;
      expv[27] = 86'h3c00010000000000000040;
      expv[28] = 86'h3c00010000000000000040;
      expv[29] = 86'h3c00010000000000000040;
      expv[30] = 86'h3c00010000000000000040;
      expv[31] = 86'h3c00010000000000000040;
      expv[32] = 86'h3c00010000000000000040;
      expv[33] = 86'h3c00010000000000000040;
      expv[34] = 86'h3c00010000000000000040;
      expv[35] = 86'h3c00010000000000000040;
      expv[36] = 86'h3c00010000000000000040;
      expv[37] = 86'h3c00010000000000000040;
      expv[38] = 86'h3c00010000000000000040;
      expv[39] = 86'h3c00010000000000000040;
      expv[40] = 86'h3c00010000000000000040;
      expv[41] = 86'h3c00010000000000000040;
      expv[42] = 86'h3c00010000000000000040;
      expv[43] = 86'h3c00010000000000000040;
      expv[44] = 86'h3c00010000000000000040;
      expv[45] = 86'h3c00010000000000000040;
      expv[46] = 86'h3c00010000000000000040;
      expv[47] = 86'h3c00010000000000000040;
      expv[48] = 86'h3c00010000000000000040;
      expv[49] = 86'h3c00010000000000000040;
      expv[50] = 86'h3c00010000000000000040;
      expv[51] = 86'h3c00010000000000000040;
      expv[52] = 86'h3c00010000000000000040;
      expv[53] = 86'h3c00010000000000000040;
      expv[54] = 86'h3c00010000000000000040;
      expv[55] = 86'h3c00010000000000000040;
      expv[56] = 86'h3c00010000000000000040;
      expv[57] = 86'h3c00010000000000000040;
      expv[58] = 86'h3c00010000000000000040;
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
