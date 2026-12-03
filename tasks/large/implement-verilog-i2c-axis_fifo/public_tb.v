// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 34;
  localparam OW = 38;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  axis_fifo dut (
    .clk(clk),
    .rst(in_vec[33:33]),
    .s_axis_tdata(in_vec[32:21]),
    .s_axis_tkeep(in_vec[20:20]),
    .s_axis_tvalid(in_vec[19:19]),
    .s_axis_tlast(in_vec[18:18]),
    .s_axis_tid(in_vec[17:10]),
    .s_axis_tdest(in_vec[9:2]),
    .s_axis_tuser(in_vec[1:1]),
    .m_axis_tready(in_vec[0:0]),
    .s_axis_tready(out_vec[37:37]),
    .m_axis_tdata(out_vec[36:25]),
    .m_axis_tkeep(out_vec[24:24]),
    .m_axis_tvalid(out_vec[23:23]),
    .m_axis_tlast(out_vec[22:22]),
    .m_axis_tid(out_vec[21:14]),
    .m_axis_tdest(out_vec[13:6]),
    .m_axis_tuser(out_vec[5:5]),
    .status_overflow(out_vec[4:4]),
    .status_bad_frame(out_vec[3:3]),
    .status_good_frame(out_vec[2:2]),
    .status_full(out_vec[1:1]),
    .status_empty(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 34'h364797f37;
    stim[1] = 34'h2cea8fb65;
    stim[2] = 34'h1f2dab1cc;
    stim[3] = 34'h12ab266b5;
    stim[4] = 34'h06a0b5189;
    stim[5] = 34'h0e28088d0;
    stim[6] = 34'h137d50ad1;
    stim[7] = 34'h3d9f791d0;
    stim[8] = 34'h1e055f23e;
    stim[9] = 34'h01351b2c5;
    stim[10] = 34'h1840afc73;
    stim[11] = 34'h0c85cf5ff;
    stim[12] = 34'h1ed56db2d;
    stim[13] = 34'h1e17b39c0;
    stim[14] = 34'h115f9f67c;
    stim[15] = 34'h082df1dcf;
    stim[16] = 34'h10c2c204d;
    stim[17] = 34'h052012af9;
    stim[18] = 34'h095aa4778;
    stim[19] = 34'h115b55cca;
    stim[20] = 34'h1b46f5c3b;
    stim[21] = 34'h1996ab88b;
    stim[22] = 34'h12fa58037;
    stim[23] = 34'h1f5d85474;
    stim[24] = 34'h1171d3a71;
    stim[25] = 34'h0a8038e1a;
    stim[26] = 34'h00e2171b7;
    stim[27] = 34'h13eb99c42;
    stim[28] = 34'h1e5396a95;
    stim[29] = 34'h1c549d7c2;
    stim[30] = 34'h04357bfde;
    stim[31] = 34'h107737f52;
    stim[32] = 34'h1efa4649e;
    stim[33] = 34'h1f0b75b02;
    stim[34] = 34'h1deac856b;
    stim[35] = 34'h014fff461;
    stim[36] = 34'h131b07285;
    stim[37] = 34'h1757fe1d4;
    stim[38] = 34'h089458a8b;
    stim[39] = 34'h04ca902b2;
    stim[40] = 34'h19be2ea92;
    stim[41] = 34'h0bab70493;
    stim[42] = 34'h018a2cb95;
    stim[43] = 34'h158802309;
    stim[44] = 34'h1bddf7680;
    stim[45] = 34'h10f9caf31;
    stim[46] = 34'h03ae72589;
    stim[47] = 34'h05d38e3d7;
    stim[48] = 34'h1ed78f48a;
    stim[49] = 34'h1c6c03a59;
    stim[50] = 34'h18d841cd9;
    stim[51] = 34'h153251ca8;
    stim[52] = 34'h0c5686247;
    stim[53] = 34'h0a8912e71;
    stim[54] = 34'h047c22d83;
    stim[55] = 34'h155d65d66;
    stim[56] = 34'h1abf675be;
    stim[57] = 34'h0611495f5;
    stim[58] = 34'h0e3bbf58e;
    stim[59] = 34'h164b2d373;
    stim[60] = 34'h1b3dc3ae1;
    stim[61] = 34'h02b8b7aa9;
    stim[62] = 34'h01b0d1cda;
    stim[63] = 34'h025d4c40a;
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
      expv[0] = 38'hxxxx400001;
      expv[1] = 38'hxxxx400001;
      expv[2] = 38'hxxxx400001;
      expv[3] = 38'h3647400000;
      expv[4] = 38'h2ceb400001;
      expv[5] = 38'h3f2dc00000;
      expv[6] = 38'h3f2dc00001;
      expv[7] = 38'h26a1c00001;
      expv[8] = 38'h26a1400001;
      expv[9] = 38'hxxxx400001;
      expv[10] = 38'h3f2d400001;
      expv[11] = 38'h3f2d400000;
      expv[12] = 38'h3f2d400000;
      expv[13] = 38'h3841c00001;
      expv[14] = 38'h3841c00000;
      expv[15] = 38'h3841c00000;
      expv[16] = 38'h2c85c00000;
      expv[17] = 38'h3e17c00000;
      expv[18] = 38'h315fc00000;
      expv[19] = 38'h315fc00000;
      expv[20] = 38'h315fc00000;
      expv[21] = 38'h282dc00000;
      expv[22] = 38'h30c3c00000;
      expv[23] = 38'h295bc00000;
      expv[24] = 38'h295bc00000;
      expv[25] = 38'h3b47c00000;
      expv[26] = 38'h3b47c00000;
      expv[27] = 38'h3997c00000;
      expv[28] = 38'h3997c00000;
      expv[29] = 38'h3f5dc00000;
      expv[30] = 38'h3f5dc00000;
      expv[31] = 38'h3f5dc00000;
      expv[32] = 38'h3f5dc00000;
      expv[33] = 38'h3f5dc00000;
      expv[34] = 38'h3f5dc00000;
      expv[35] = 38'h3171c00000;
      expv[36] = 38'h33ebc00000;
      expv[37] = 38'h3e53c00000;
      expv[38] = 38'h3e53c00000;
      expv[39] = 38'h3c55c00000;
      expv[40] = 38'h3c55c00000;
      expv[41] = 38'h3c55c00000;
      expv[42] = 38'h3debc00000;
      expv[43] = 38'h214fc00000;
      expv[44] = 38'h3757c00001;
      expv[45] = 38'h3757c00000;
      expv[46] = 38'h24cbc00000;
      expv[47] = 38'h3bddc00001;
      expv[48] = 38'h30f9c00000;
      expv[49] = 38'h30f9c00000;
      expv[50] = 38'h25d3c00001;
      expv[51] = 38'h3ed7c00001;
      expv[52] = 38'h3ed7c00001;
      expv[53] = 38'hxxxx400000;
      expv[54] = 38'hxxxx400001;
      expv[55] = 38'h2c57c00001;
      expv[56] = 38'h2c57c00001;
      expv[57] = 38'h2c57c00001;
      expv[58] = 38'hxxxx400001;
      expv[59] = 38'hxxxx400000;
      expv[60] = 38'hxxxx400001;
      expv[61] = 38'h2e3bc00000;
      expv[62] = 38'hxxxx400000;
      expv[63] = 38'h3b3dc00000;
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
