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
    stim[0] = 52'hd6176883214ff;
    stim[1] = 52'hcf90ea0e6d125;
    stim[2] = 52'h6f66dfddbcb52;
    stim[3] = 52'h50f66454a383f;
    stim[4] = 52'h32b004bb12bf1;
    stim[5] = 52'h22f2d2de78b9a;
    stim[6] = 52'h1e75d753e04f4;
    stim[7] = 52'h4946f15071718;
    stim[8] = 52'h0c6091c8cf867;
    stim[9] = 52'h3f9619f460d9c;
    stim[10] = 52'h5742b007f1bdb;
    stim[11] = 52'h2e9bfee81477d;
    stim[12] = 52'h4f86f77918356;
    stim[13] = 52'h153c4ce3edea3;
    stim[14] = 52'h695d0ec80aec8;
    stim[15] = 52'h0d299e221771c;
    stim[16] = 52'h761ab43befaca;
    stim[17] = 52'h51585115b18cd;
    stim[18] = 52'h336b59c874a16;
    stim[19] = 52'h2eb27e3c6a348;
    stim[20] = 52'h5b374db8eb72e;
    stim[21] = 52'h48dd15b43e248;
    stim[22] = 52'h308b8d11cec47;
    stim[23] = 52'h7c3ed9326cf66;
    stim[24] = 52'h45a8fd3e209f7;
    stim[25] = 52'h4bc34b6dc3aca;
    stim[26] = 52'h4577d26ea9b81;
    stim[27] = 52'h4cafdedea8049;
    stim[28] = 52'h5b985db6b5f5c;
    stim[29] = 52'h3339ef2893cc6;
    stim[30] = 52'h2b7f45866f288;
    stim[31] = 52'h7aa60aa8e18fc;
    stim[32] = 52'h74c49752fca9d;
    stim[33] = 52'h710128b5308ca;
    stim[34] = 52'h56db5a6866883;
    stim[35] = 52'h78d99c100854c;
    stim[36] = 52'h2e59533308c11;
    stim[37] = 52'h1fd6fec8568b7;
    stim[38] = 52'h531c73925e795;
    stim[39] = 52'h10db00423394d;
    stim[40] = 52'h136823b30ae98;
    stim[41] = 52'h2426161e767f1;
    stim[42] = 52'h1c9e8b4078dd2;
    stim[43] = 52'h7384550253d84;
    stim[44] = 52'h5e2ca20dcd056;
    stim[45] = 52'h7a9d7ce9d3791;
    stim[46] = 52'h25802867c67f3;
    stim[47] = 52'h6cd61a20ff308;
    stim[48] = 52'h03f34bfac409d;
    stim[49] = 52'h25d0e291700f7;
    stim[50] = 52'h547480b2da9f3;
    stim[51] = 52'h7ec61cb90790d;
    stim[52] = 52'h31d375149f823;
    stim[53] = 52'h20e4eb4e6cf68;
    stim[54] = 52'h25973f679a64c;
    stim[55] = 52'h59acd278c40db;
    stim[56] = 52'h0f041e56894be;
    stim[57] = 52'h4cf14dbc8ed40;
    stim[58] = 52'h7139c3f9c011f;
    stim[59] = 52'h4efea6f4575df;
    stim[60] = 52'h6dbd99f039271;
    stim[61] = 52'h2de0da0e7fd4d;
    stim[62] = 52'h5008e6c6aa2b0;
    stim[63] = 52'h1eb6687c39f6f;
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
      expv[30] = 86'h3c00010000000000000041;
      expv[31] = 86'h3c00010000000000000041;
      expv[32] = 86'h3c00010000000000000041;
      expv[33] = 86'h3c00010000000000000041;
      expv[34] = 86'h3c00010000000000000041;
      expv[35] = 86'h3c00010000000000000040;
      expv[36] = 86'h3c00010000000000000040;
      expv[37] = 86'h3c00010000000000000040;
      expv[38] = 86'h3c00010000000000000040;
      expv[39] = 86'h3c00010000000000000040;
      expv[40] = 86'h3c00010000000000000040;
      expv[41] = 86'h3c00010000000000000040;
      expv[42] = 86'h3c00010000000000000040;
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
