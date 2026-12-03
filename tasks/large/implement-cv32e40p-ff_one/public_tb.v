// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 32;
  localparam OW = 6;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_ff_one dut (
    .in_i(in_vec[31:0]),
    .first_one_o(out_vec[5:1]),
    .no_ones_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 32'h04ad337a;
    stim[1] = 32'hdff7e788;
    stim[2] = 32'h9515d05c;
    stim[3] = 32'h586cf898;
    stim[4] = 32'hb9730a78;
    stim[5] = 32'h2d078540;
    stim[6] = 32'h0eff263e;
    stim[7] = 32'h99977b9e;
    stim[8] = 32'hf0601df9;
    stim[9] = 32'h20fe0eb6;
    stim[10] = 32'h9eb6ff01;
    stim[11] = 32'h416a5ac3;
    stim[12] = 32'ha927c063;
    stim[13] = 32'hb29839a2;
    stim[14] = 32'h0fb6fe0e;
    stim[15] = 32'he4f260fc;
    stim[16] = 32'h3ced36fd;
    stim[17] = 32'he296b438;
    stim[18] = 32'h5b1dcc19;
    stim[19] = 32'h96a718e9;
    stim[20] = 32'h832fef67;
    stim[21] = 32'h6c27c15e;
    stim[22] = 32'h3f8a2afe;
    stim[23] = 32'h545804a6;
    stim[24] = 32'h21df3375;
    stim[25] = 32'h68ba0210;
    stim[26] = 32'h0fc39a21;
    stim[27] = 32'h3a53991c;
    stim[28] = 32'h897b8a72;
    stim[29] = 32'h7ca8a488;
    stim[30] = 32'h7c4ca2e5;
    stim[31] = 32'h2634c647;
    stim[32] = 32'h29398ec9;
    stim[33] = 32'ha4d05f38;
    stim[34] = 32'hc7425957;
    stim[35] = 32'h80f7b2d3;
    stim[36] = 32'h5abb4349;
    stim[37] = 32'h590d445d;
    stim[38] = 32'h43ca2422;
    stim[39] = 32'ha2f0f62b;
    stim[40] = 32'h056e2b75;
    stim[41] = 32'hfbfcd4e2;
    stim[42] = 32'h8d76e2f2;
    stim[43] = 32'h26ab530e;
    stim[44] = 32'h35371fa9;
    stim[45] = 32'h8c694df8;
    stim[46] = 32'h1d3d3c98;
    stim[47] = 32'h40843493;
    stim[48] = 32'hae8371f3;
    stim[49] = 32'ha85da40b;
    stim[50] = 32'hbd359fc0;
    stim[51] = 32'h0121031a;
    stim[52] = 32'hbf34cacd;
    stim[53] = 32'haf4a3f4d;
    stim[54] = 32'ha29d7266;
    stim[55] = 32'hcca4cd88;
    stim[56] = 32'hd47a4e33;
    stim[57] = 32'habc78069;
    stim[58] = 32'h31dc41fe;
    stim[59] = 32'hff6471ea;
    stim[60] = 32'h426bfdce;
    stim[61] = 32'h54661567;
    stim[62] = 32'h26e27956;
    stim[63] = 32'h2f03a0d2;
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
      expv[0] = 6'h02;
      expv[1] = 6'h06;
      expv[2] = 6'h04;
      expv[3] = 6'h06;
      expv[4] = 6'h06;
      expv[5] = 6'h0c;
      expv[6] = 6'h02;
      expv[7] = 6'h02;
      expv[8] = 6'h00;
      expv[9] = 6'h02;
      expv[10] = 6'h00;
      expv[11] = 6'h00;
      expv[12] = 6'h00;
      expv[13] = 6'h02;
      expv[14] = 6'h02;
      expv[15] = 6'h04;
      expv[16] = 6'h00;
      expv[17] = 6'h06;
      expv[18] = 6'h00;
      expv[19] = 6'h00;
      expv[20] = 6'h00;
      expv[21] = 6'h02;
      expv[22] = 6'h02;
      expv[23] = 6'h02;
      expv[24] = 6'h00;
      expv[25] = 6'h08;
      expv[26] = 6'h00;
      expv[27] = 6'h04;
      expv[28] = 6'h02;
      expv[29] = 6'h06;
      expv[30] = 6'h00;
      expv[31] = 6'h00;
      expv[32] = 6'h00;
      expv[33] = 6'h06;
      expv[34] = 6'h00;
      expv[35] = 6'h00;
      expv[36] = 6'h00;
      expv[37] = 6'h00;
      expv[38] = 6'h02;
      expv[39] = 6'h00;
      expv[40] = 6'h00;
      expv[41] = 6'h02;
      expv[42] = 6'h02;
      expv[43] = 6'h02;
      expv[44] = 6'h00;
      expv[45] = 6'h06;
      expv[46] = 6'h06;
      expv[47] = 6'h00;
      expv[48] = 6'h00;
      expv[49] = 6'h00;
      expv[50] = 6'h0c;
      expv[51] = 6'h02;
      expv[52] = 6'h00;
      expv[53] = 6'h00;
      expv[54] = 6'h02;
      expv[55] = 6'h06;
      expv[56] = 6'h00;
      expv[57] = 6'h00;
      expv[58] = 6'h02;
      expv[59] = 6'h02;
      expv[60] = 6'h02;
      expv[61] = 6'h00;
      expv[62] = 6'h02;
      expv[63] = 6'h02;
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
