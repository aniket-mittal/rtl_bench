// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 9;
  localparam OW = 6;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_mem_if dut (
    .i_clk(clk),
    .i_bytecnt(in_vec[8:7]),
    .i_lsb(in_vec[6:5]),
    .i_signed(in_vec[4:4]),
    .i_word(in_vec[3:3]),
    .i_half(in_vec[2:2]),
    .i_mdu_op(in_vec[1:1]),
    .i_bufreg2_q(in_vec[0:0]),
    .o_misalign(out_vec[5:5]),
    .o_rd(out_vec[4:4]),
    .o_wb_sel(out_vec[3:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 9'h161;
    stim[1] = 9'h133;
    stim[2] = 9'h0d2;
    stim[3] = 9'h1dc;
    stim[4] = 9'h14d;
    stim[5] = 9'h08e;
    stim[6] = 9'h12e;
    stim[7] = 9'h06e;
    stim[8] = 9'h0ea;
    stim[9] = 9'h053;
    stim[10] = 9'h095;
    stim[11] = 9'h1ea;
    stim[12] = 9'h1fa;
    stim[13] = 9'h0f1;
    stim[14] = 9'h1ec;
    stim[15] = 9'h0bd;
    stim[16] = 9'h0d0;
    stim[17] = 9'h166;
    stim[18] = 9'h1fd;
    stim[19] = 9'h0d6;
    stim[20] = 9'h189;
    stim[21] = 9'h1b5;
    stim[22] = 9'h0df;
    stim[23] = 9'h1db;
    stim[24] = 9'h136;
    stim[25] = 9'h195;
    stim[26] = 9'h1be;
    stim[27] = 9'h08d;
    stim[28] = 9'h178;
    stim[29] = 9'h0ad;
    stim[30] = 9'h060;
    stim[31] = 9'h137;
    stim[32] = 9'h10e;
    stim[33] = 9'h179;
    stim[34] = 9'h0df;
    stim[35] = 9'h1f4;
    stim[36] = 9'h0b6;
    stim[37] = 9'h19e;
    stim[38] = 9'h066;
    stim[39] = 9'h03c;
    stim[40] = 9'h0e5;
    stim[41] = 9'h0c3;
    stim[42] = 9'h05e;
    stim[43] = 9'h122;
    stim[44] = 9'h076;
    stim[45] = 9'h0bc;
    stim[46] = 9'h1cd;
    stim[47] = 9'h091;
    stim[48] = 9'h0fa;
    stim[49] = 9'h008;
    stim[50] = 9'h093;
    stim[51] = 9'h053;
    stim[52] = 9'h002;
    stim[53] = 9'h086;
    stim[54] = 9'h16e;
    stim[55] = 9'h1b9;
    stim[56] = 9'h1c8;
    stim[57] = 9'h073;
    stim[58] = 9'h189;
    stim[59] = 9'h153;
    stim[60] = 9'h0a4;
    stim[61] = 9'h0dc;
    stim[62] = 9'h01f;
    stim[63] = 9'h18e;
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
      expv[0] = 6'h08;
      expv[1] = 6'h12;
      expv[2] = 6'h04;
      expv[3] = 6'h2e;
      expv[4] = 6'h3e;
      expv[5] = 6'h0f;
      expv[6] = 6'h2e;
      expv[7] = 6'h2e;
      expv[8] = 6'h2e;
      expv[9] = 6'h14;
      expv[10] = 6'h13;
      expv[11] = 6'h2e;
      expv[12] = 6'h2e;
      expv[13] = 6'h08;
      expv[14] = 6'h2e;
      expv[15] = 6'h3e;
      expv[16] = 6'h14;
      expv[17] = 6'h28;
      expv[18] = 6'h3e;
      expv[19] = 6'h0c;
      expv[20] = 6'h1f;
      expv[21] = 6'h32;
      expv[22] = 6'h3e;
      expv[23] = 6'h3e;
      expv[24] = 6'h22;
      expv[25] = 6'h03;
      expv[26] = 6'h2e;
      expv[27] = 6'h1f;
      expv[28] = 6'h2e;
      expv[29] = 6'h3e;
      expv[30] = 6'h08;
      expv[31] = 6'h32;
      expv[32] = 6'h0f;
      expv[33] = 6'h3e;
      expv[34] = 6'h3e;
      expv[35] = 6'h38;
      expv[36] = 6'h22;
      expv[37] = 6'h0f;
      expv[38] = 6'h28;
      expv[39] = 6'h2e;
      expv[40] = 6'h38;
      expv[41] = 6'h14;
      expv[42] = 6'h2e;
      expv[43] = 6'h02;
      expv[44] = 6'h28;
      expv[45] = 6'h2e;
      expv[46] = 6'h3e;
      expv[47] = 6'h11;
      expv[48] = 6'h2e;
      expv[49] = 6'h0f;
      expv[50] = 6'h11;
      expv[51] = 6'h14;
      expv[52] = 6'h01;
      expv[53] = 6'h03;
      expv[54] = 6'h2e;
      expv[55] = 6'h3e;
      expv[56] = 6'h2e;
      expv[57] = 6'h18;
      expv[58] = 6'h1f;
      expv[59] = 6'h14;
      expv[60] = 6'h22;
      expv[61] = 6'h2e;
      expv[62] = 6'h1f;
      expv[63] = 6'h0f;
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
