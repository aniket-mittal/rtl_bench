// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 15;
  localparam OW = 10;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_rounding dut (
    .abs_value_i(in_vec[14:7]),
    .sign_i(in_vec[6:6]),
    .round_sticky_bits_i(in_vec[5:4]),
    .rnd_mode_i(in_vec[3:1]),
    .effective_subtraction_i(in_vec[0:0]),
    .abs_rounded_o(out_vec[9:2]),
    .sign_o(out_vec[1:1]),
    .exact_zero_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 15'h57b1;
    stim[1] = 15'h7fad;
    stim[2] = 15'h0e33;
    stim[3] = 15'h68c9;
    stim[4] = 15'h3003;
    stim[5] = 15'h3980;
    stim[6] = 15'h1a14;
    stim[7] = 15'h6318;
    stim[8] = 15'h3450;
    stim[9] = 15'h12ba;
    stim[10] = 15'h54ea;
    stim[11] = 15'h2e51;
    stim[12] = 15'h49e5;
    stim[13] = 15'h3321;
    stim[14] = 15'h2b25;
    stim[15] = 15'h46f0;
    stim[16] = 15'h4afc;
    stim[17] = 15'h58cc;
    stim[18] = 15'h2491;
    stim[19] = 15'h2e99;
    stim[20] = 15'h214f;
    stim[21] = 15'h2700;
    stim[22] = 15'h331e;
    stim[23] = 15'h1b1f;
    stim[24] = 15'h31cb;
    stim[25] = 15'h0a89;
    stim[26] = 15'h09ae;
    stim[27] = 15'h7b78;
    stim[28] = 15'h6977;
    stim[29] = 15'h26be;
    stim[30] = 15'h0773;
    stim[31] = 15'h0585;
    stim[32] = 15'h2ff2;
    stim[33] = 15'h1774;
    stim[34] = 15'h62ff;
    stim[35] = 15'h22de;
    stim[36] = 15'h7387;
    stim[37] = 15'h0258;
    stim[38] = 15'h4827;
    stim[39] = 15'h2db4;
    stim[40] = 15'h768c;
    stim[41] = 15'h2f0d;
    stim[42] = 15'h7d01;
    stim[43] = 15'h4163;
    stim[44] = 15'h3ce2;
    stim[45] = 15'h6cf2;
    stim[46] = 15'h2d2c;
    stim[47] = 15'h7665;
    stim[48] = 15'h570f;
    stim[49] = 15'h43b5;
    stim[50] = 15'h4cc7;
    stim[51] = 15'h4522;
    stim[52] = 15'h2e1f;
    stim[53] = 15'h2c2a;
    stim[54] = 15'h2323;
    stim[55] = 15'h4b0a;
    stim[56] = 15'h288d;
    stim[57] = 15'h5a88;
    stim[58] = 15'h217e;
    stim[59] = 15'h5830;
    stim[60] = 15'h6943;
    stim[61] = 15'h1eff;
    stim[62] = 15'h2e7b;
    stim[63] = 15'h1ad0;
    for (c = 0; c < N; c = c + 1) begin
      in_vec = stim[c];
      #1 sample;
      #1;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 10'h2c0;
      expv[1] = 10'h000;
      expv[2] = 10'h070;
      expv[3] = 10'h346;
      expv[4] = 10'h180;
      expv[5] = 10'h1cc;
      expv[6] = 10'h0d0;
      expv[7] = 10'h318;
      expv[8] = 10'h1a2;
      expv[9] = 10'h094;
      expv[10] = 10'h2a6;
      expv[11] = 10'h172;
      expv[12] = 10'h252;
      expv[13] = 10'h198;
      expv[14] = 10'h158;
      expv[15] = 10'h23a;
      expv[16] = 10'h25a;
      expv[17] = 10'h2ca;
      expv[18] = 10'h124;
      expv[19] = 10'h174;
      expv[20] = 10'h10e;
      expv[21] = 10'h138;
      expv[22] = 10'h19c;
      expv[23] = 10'h0dc;
      expv[24] = 10'h18e;
      expv[25] = 10'h054;
      expv[26] = 10'h050;
      expv[27] = 10'h3de;
      expv[28] = 10'h34a;
      expv[29] = 10'h138;
      expv[30] = 10'h03a;
      expv[31] = 10'h02c;
      expv[32] = 10'h17e;
      expv[33] = 10'h0be;
      expv[34] = 10'h31a;
      expv[35] = 10'h11a;
      expv[36] = 10'h39c;
      expv[37] = 10'h012;
      expv[38] = 10'h244;
      expv[39] = 10'h16c;
      expv[40] = 10'h3b8;
      expv[41] = 10'h17c;
      expv[42] = 10'h3e8;
      expv[43] = 10'h20a;
      expv[44] = 10'h1e6;
      expv[45] = 10'h366;
      expv[46] = 10'h16c;
      expv[47] = 10'h3b6;
      expv[48] = 10'h2bc;
      expv[49] = 10'h21c;
      expv[50] = 10'h266;
      expv[51] = 10'h228;
      expv[52] = 10'h174;
      expv[53] = 10'h164;
      expv[54] = 10'h118;
      expv[55] = 10'h258;
      expv[56] = 10'h148;
      expv[57] = 10'h2d4;
      expv[58] = 10'h10e;
      expv[59] = 10'h2c4;
      expv[60] = 10'h34a;
      expv[61] = 10'h0fa;
      expv[62] = 10'h176;
      expv[63] = 10'h0d6;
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
