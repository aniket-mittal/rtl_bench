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
    stim[0] = 52'hf87b580d5f2ec;
    stim[1] = 52'hbae2e6d18d677;
    stim[2] = 52'h35696a6a9cc57;
    stim[3] = 52'h5f89e32adc56d;
    stim[4] = 52'h41aba190810ee;
    stim[5] = 52'h7d9f5d981323a;
    stim[6] = 52'h777173a0cedcc;
    stim[7] = 52'h6df3c93dd5750;
    stim[8] = 52'h0238a4e4c608e;
    stim[9] = 52'h2af651aced730;
    stim[10] = 52'h1f9753148a18e;
    stim[11] = 52'h5bec65e224ed1;
    stim[12] = 52'h7cb4872c450ce;
    stim[13] = 52'h0fc7128cd99c5;
    stim[14] = 52'h1ca20c2be9e20;
    stim[15] = 52'h2114d6856da6a;
    stim[16] = 52'h3c84568aedfc6;
    stim[17] = 52'h184a525cbde1a;
    stim[18] = 52'h14ed865f0914e;
    stim[19] = 52'h5c2f82acbaf74;
    stim[20] = 52'h17d5368d0fbfb;
    stim[21] = 52'h2afdc6b61e91f;
    stim[22] = 52'h250b5932ba4dc;
    stim[23] = 52'h45819e8626b36;
    stim[24] = 52'h680807010caf9;
    stim[25] = 52'h22799e408e4b3;
    stim[26] = 52'h026cf62342dd9;
    stim[27] = 52'h735e618fb7b14;
    stim[28] = 52'h6c32c70fb2e7d;
    stim[29] = 52'h490f0efdd2eb3;
    stim[30] = 52'h4f12bdb4e4b68;
    stim[31] = 52'h09a51b9042f9f;
    stim[32] = 52'h6463c9c3e5ba7;
    stim[33] = 52'h518d2d7c68f42;
    stim[34] = 52'h1cab46ef07f61;
    stim[35] = 52'h7a875b368c204;
    stim[36] = 52'h09b40db58fdd9;
    stim[37] = 52'h05e59918ba52a;
    stim[38] = 52'h0e8e0b84acc6c;
    stim[39] = 52'h672ae81e4bbc6;
    stim[40] = 52'h51958894bfc81;
    stim[41] = 52'h570751bccc955;
    stim[42] = 52'h7c0384d93f41b;
    stim[43] = 52'h09e31f0e50534;
    stim[44] = 52'h03da320bda952;
    stim[45] = 52'h4e5783f6464d7;
    stim[46] = 52'h2ff5f4337dbe8;
    stim[47] = 52'h794fa6f2e05a2;
    stim[48] = 52'h0209a84f55c66;
    stim[49] = 52'h421e269e6a6e1;
    stim[50] = 52'h117c6f6712057;
    stim[51] = 52'h0ed7f9d2041b4;
    stim[52] = 52'h69f09213fb4bd;
    stim[53] = 52'h4642438f3bd62;
    stim[54] = 52'h3b1ee3983a074;
    stim[55] = 52'h34f644ef41527;
    stim[56] = 52'h2c31ca26a23d5;
    stim[57] = 52'h55f1611feeac8;
    stim[58] = 52'h6fb73b283e2a7;
    stim[59] = 52'h055307c4396f1;
    stim[60] = 52'h437c4024b6f94;
    stim[61] = 52'h63409ce86d6a2;
    stim[62] = 52'h73774850075ae;
    stim[63] = 52'h5175db2f9fc92;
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
