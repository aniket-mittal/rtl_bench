// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 33;
  localparam OW = 8;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_classifier dut (
    .operands_i(in_vec[32:1]),
    .is_boxed_i(in_vec[0:0]),
    .info_o(out_vec[7:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 33'h00fbfd514;
    stim[1] = 33'h18bd838e9;
    stim[2] = 33'h092ec2b4f;
    stim[3] = 33'h12f85f469;
    stim[4] = 33'h0a9c5812e;
    stim[5] = 33'h069d8933d;
    stim[6] = 33'h013cb3537;
    stim[7] = 33'h06657d749;
    stim[8] = 33'h1dad9cd4b;
    stim[9] = 33'h0c1fe0dd4;
    stim[10] = 33'h0b607e5fc;
    stim[11] = 33'h0e1f9c82f;
    stim[12] = 33'h11d0f61c8;
    stim[13] = 33'h1979bd2d6;
    stim[14] = 33'h17ef20c0c;
    stim[15] = 33'h04bbedb42;
    stim[16] = 33'h027d5b15a;
    stim[17] = 33'h09cf33b68;
    stim[18] = 33'h0e24edd5d;
    stim[19] = 33'h0ea6ad79c;
    stim[20] = 33'h0665ee17c;
    stim[21] = 33'h068f665d4;
    stim[22] = 33'h0ab0d3d0a;
    stim[23] = 33'h132ab91e9;
    stim[24] = 33'h03955841b;
    stim[25] = 33'h1ac8e1057;
    stim[26] = 33'h0c1132783;
    stim[27] = 33'h12a5a3661;
    stim[28] = 33'h0ca0c16e0;
    stim[29] = 33'h1b325f017;
    stim[30] = 33'h0667a1aff;
    stim[31] = 33'h1709c76dc;
    stim[32] = 33'h04fdd275b;
    stim[33] = 33'h1c9c40f1b;
    stim[34] = 33'h0b736cdca;
    stim[35] = 33'h1404734d3;
    stim[36] = 33'h00bd693ed;
    stim[37] = 33'h1c608fbdd;
    stim[38] = 33'h0f7738c97;
    stim[39] = 33'h1e166fb71;
    stim[40] = 33'h12bb406d2;
    stim[41] = 33'h1b1a3237d;
    stim[42] = 33'h1081bf766;
    stim[43] = 33'h1c086100b;
    stim[44] = 33'h18b9b5681;
    stim[45] = 33'h1c69af7a6;
    stim[46] = 33'h1f4f6ab60;
    stim[47] = 33'h1bb020742;
    stim[48] = 33'h05b493567;
    stim[49] = 33'h121be55a4;
    stim[50] = 33'h1501e5f00;
    stim[51] = 33'h189a55c7f;
    stim[52] = 33'h05c09ad91;
    stim[53] = 33'h15ee5ee16;
    stim[54] = 33'h1f6a7a9b4;
    stim[55] = 33'h137e4fd1d;
    stim[56] = 33'h03d0724a6;
    stim[57] = 33'h1d410e8bf;
    stim[58] = 33'h1e3820131;
    stim[59] = 33'h1dded0fec;
    stim[60] = 33'h0f13a5362;
    stim[61] = 33'h1fa94487d;
    stim[62] = 33'h1a3e3091f;
    stim[63] = 33'h0527e481b;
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
      expv[0] = 8'h0a;
      expv[1] = 8'h81;
      expv[2] = 8'h81;
      expv[3] = 8'h81;
      expv[4] = 8'h0a;
      expv[5] = 8'h81;
      expv[6] = 8'h81;
      expv[7] = 8'h81;
      expv[8] = 8'h81;
      expv[9] = 8'h0a;
      expv[10] = 8'h0a;
      expv[11] = 8'h81;
      expv[12] = 8'h0a;
      expv[13] = 8'h0a;
      expv[14] = 8'h0a;
      expv[15] = 8'h0a;
      expv[16] = 8'h0a;
      expv[17] = 8'h0a;
      expv[18] = 8'h81;
      expv[19] = 8'h0a;
      expv[20] = 8'h0a;
      expv[21] = 8'h0a;
      expv[22] = 8'h0a;
      expv[23] = 8'h81;
      expv[24] = 8'h81;
      expv[25] = 8'h81;
      expv[26] = 8'h81;
      expv[27] = 8'h81;
      expv[28] = 8'h0a;
      expv[29] = 8'h81;
      expv[30] = 8'h81;
      expv[31] = 8'h0a;
      expv[32] = 8'h81;
      expv[33] = 8'h81;
      expv[34] = 8'h0a;
      expv[35] = 8'h81;
      expv[36] = 8'h81;
      expv[37] = 8'h81;
      expv[38] = 8'h81;
      expv[39] = 8'h81;
      expv[40] = 8'h0a;
      expv[41] = 8'h81;
      expv[42] = 8'h0a;
      expv[43] = 8'h81;
      expv[44] = 8'h81;
      expv[45] = 8'h0a;
      expv[46] = 8'h0a;
      expv[47] = 8'h0a;
      expv[48] = 8'h81;
      expv[49] = 8'h0a;
      expv[50] = 8'h0a;
      expv[51] = 8'h81;
      expv[52] = 8'h81;
      expv[53] = 8'h0a;
      expv[54] = 8'h0a;
      expv[55] = 8'h81;
      expv[56] = 8'h0a;
      expv[57] = 8'h81;
      expv[58] = 8'h81;
      expv[59] = 8'h0a;
      expv[60] = 8'h0a;
      expv[61] = 8'h81;
      expv[62] = 8'h81;
      expv[63] = 8'h81;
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
