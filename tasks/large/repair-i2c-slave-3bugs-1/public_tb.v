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
    stim[0] = 52'hf267eff224a26;
    stim[1] = 52'h90f6d059f9c11;
    stim[2] = 52'h7a3bbcff17fb7;
    stim[3] = 52'h441b2cbcf6924;
    stim[4] = 52'h7bee06c9cfb6f;
    stim[5] = 52'h74928665da5a9;
    stim[6] = 52'h3c362da5ec82a;
    stim[7] = 52'h4bae86bfbd97a;
    stim[8] = 52'h14660aef004e9;
    stim[9] = 52'h5493a9883b201;
    stim[10] = 52'h2dc43532cca6b;
    stim[11] = 52'h034bfd12c3e56;
    stim[12] = 52'h1dffdcfce3044;
    stim[13] = 52'h00e466eddbcb3;
    stim[14] = 52'h523fac5ad288a;
    stim[15] = 52'h2db5df35ddc62;
    stim[16] = 52'h42f807175c4ac;
    stim[17] = 52'h0ab4371992e6e;
    stim[18] = 52'h68854dc2b2ceb;
    stim[19] = 52'h74de8e4a737b0;
    stim[20] = 52'h34e104b49b246;
    stim[21] = 52'h15bb347e78a83;
    stim[22] = 52'h1031a7958033e;
    stim[23] = 52'h182f8f1cd9d75;
    stim[24] = 52'h0f96877a47503;
    stim[25] = 52'h341d0c2005304;
    stim[26] = 52'h19bf32bf63ca0;
    stim[27] = 52'h5961e5586d11e;
    stim[28] = 52'h1aefd39fabda1;
    stim[29] = 52'h057dd78f4e948;
    stim[30] = 52'h75ccc220b1555;
    stim[31] = 52'h6f23e52471e5a;
    stim[32] = 52'h44205f7224791;
    stim[33] = 52'h4c9f1e8899086;
    stim[34] = 52'h2ca9872be0542;
    stim[35] = 52'h19f45b7c7827d;
    stim[36] = 52'h54a3692687960;
    stim[37] = 52'h174e48694e680;
    stim[38] = 52'h9186178fcc59b;
    stim[39] = 52'h1b5c93c213ba0;
    stim[40] = 52'h1a3b96bb70c90;
    stim[41] = 52'h3b790a0c74495;
    stim[42] = 52'h276b976b24c02;
    stim[43] = 52'h74a7350f00ff0;
    stim[44] = 52'h314c8caecccdc;
    stim[45] = 52'h53f8acf3b31c4;
    stim[46] = 52'h0d4a69a11b8f8;
    stim[47] = 52'h455c78561fb9f;
    stim[48] = 52'h53bdec2ae2fa4;
    stim[49] = 52'h7b3a275b95b71;
    stim[50] = 52'h561dae8df954b;
    stim[51] = 52'h06825b4da9625;
    stim[52] = 52'h0ad147d7bcb8f;
    stim[53] = 52'h7b9be1e69a1b2;
    stim[54] = 52'h6c5f6a3bba191;
    stim[55] = 52'h7d63837d66b61;
    stim[56] = 52'h2a7d356347865;
    stim[57] = 52'h152964fc096e1;
    stim[58] = 52'h92b23942acc58;
    stim[59] = 52'h01833c7fa6b90;
    stim[60] = 52'h223155ea08b0d;
    stim[61] = 52'h17e37998c8399;
    stim[62] = 52'h5cd2b4add7ed4;
    stim[63] = 52'h03694c577fdb9;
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
