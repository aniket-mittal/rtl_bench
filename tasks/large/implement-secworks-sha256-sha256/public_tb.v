// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 43;
  localparam OW = 33;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  sha256 dut (
    .clk(clk),
    .reset_n(in_vec[42:42]),
    .cs(in_vec[41:41]),
    .we(in_vec[40:40]),
    .address(in_vec[39:32]),
    .write_data(in_vec[31:0]),
    .read_data(out_vec[32:1]),
    .error(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 43'h19845e9090f;
    stim[1] = 43'h0397b0a484f;
    stim[2] = 43'h633c57595bf;
    stim[3] = 43'h7bd75989ba7;
    stim[4] = 43'h585aac6b282;
    stim[5] = 43'h53292893078;
    stim[6] = 43'h1ae8496a199;
    stim[7] = 43'h4b1bbf4a373;
    stim[8] = 43'h73958894c3e;
    stim[9] = 43'h72e4cf44865;
    stim[10] = 43'h7ce200af507;
    stim[11] = 43'h73d3897bebd;
    stim[12] = 43'h68b36361736;
    stim[13] = 43'h7a5fcbf47eb;
    stim[14] = 43'h5bf34584f10;
    stim[15] = 43'h425dbe30b20;
    stim[16] = 43'h71ba92fe923;
    stim[17] = 43'h4429924714f;
    stim[18] = 43'h7a51d966a53;
    stim[19] = 43'h4d572ef720c;
    stim[20] = 43'h71b9b59ba65;
    stim[21] = 43'h63626e30773;
    stim[22] = 43'h4e43a82639c;
    stim[23] = 43'h72dc8a31186;
    stim[24] = 43'h58a293367e4;
    stim[25] = 43'h50c78c17347;
    stim[26] = 43'h6d3aa6e65b8;
    stim[27] = 43'h6b926425567;
    stim[28] = 43'h57e3e7a12f6;
    stim[29] = 43'h5f3fee31998;
    stim[30] = 43'h52fe0ad5b73;
    stim[31] = 43'h68f28688182;
    stim[32] = 43'h7def58376e9;
    stim[33] = 43'h56c73ef4a4e;
    stim[34] = 43'h416409e4ec9;
    stim[35] = 43'h69bb91fa9e3;
    stim[36] = 43'h6d61dc9446a;
    stim[37] = 43'h5198eb84449;
    stim[38] = 43'h441a5cb78fc;
    stim[39] = 43'h7baae79a860;
    stim[40] = 43'h5ee21933e81;
    stim[41] = 43'h7635b210cf7;
    stim[42] = 43'h6cc4bb0d328;
    stim[43] = 43'h4d423bca2f5;
    stim[44] = 43'h710ebb94fd0;
    stim[45] = 43'h638dee19d98;
    stim[46] = 43'h5306d6bd293;
    stim[47] = 43'h61ded8db091;
    stim[48] = 43'h5c8475cceb6;
    stim[49] = 43'h6b802d89b0e;
    stim[50] = 43'h6abb7dc8030;
    stim[51] = 43'h684600072f8;
    stim[52] = 43'h515f94c0c6a;
    stim[53] = 43'h7a3e58a3aa7;
    stim[54] = 43'h6ec60cfab33;
    stim[55] = 43'h5ab3a5fa62f;
    stim[56] = 43'h547a2f42c9f;
    stim[57] = 43'h194e47d9c58;
    stim[58] = 43'h54920b42a82;
    stim[59] = 43'h74366519f71;
    stim[60] = 43'h5241af4e799;
    stim[61] = 43'h63d0f4c49c0;
    stim[62] = 43'h688d7273929;
    stim[63] = 43'h6b3c299d93d;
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
      expv[0] = 33'h000000000;
      expv[1] = 33'h000000000;
      expv[2] = 33'h000000000;
      expv[3] = 33'h000000000;
      expv[4] = 33'h000000000;
      expv[5] = 33'h000000000;
      expv[6] = 33'h000000000;
      expv[7] = 33'h000000000;
      expv[8] = 33'h000000000;
      expv[9] = 33'h000000000;
      expv[10] = 33'h000000000;
      expv[11] = 33'h000000000;
      expv[12] = 33'h000000000;
      expv[13] = 33'h000000000;
      expv[14] = 33'h000000000;
      expv[15] = 33'h000000000;
      expv[16] = 33'h000000000;
      expv[17] = 33'h000000000;
      expv[18] = 33'h000000000;
      expv[19] = 33'h000000000;
      expv[20] = 33'h000000000;
      expv[21] = 33'h000000000;
      expv[22] = 33'h000000000;
      expv[23] = 33'h000000000;
      expv[24] = 33'h000000000;
      expv[25] = 33'h000000000;
      expv[26] = 33'h000000000;
      expv[27] = 33'h000000000;
      expv[28] = 33'h000000000;
      expv[29] = 33'h000000000;
      expv[30] = 33'h000000000;
      expv[31] = 33'h000000000;
      expv[32] = 33'h000000000;
      expv[33] = 33'h000000000;
      expv[34] = 33'h000000000;
      expv[35] = 33'h000000000;
      expv[36] = 33'h000000000;
      expv[37] = 33'h000000000;
      expv[38] = 33'h000000000;
      expv[39] = 33'h000000000;
      expv[40] = 33'h000000000;
      expv[41] = 33'h000000000;
      expv[42] = 33'h000000000;
      expv[43] = 33'h000000000;
      expv[44] = 33'h000000000;
      expv[45] = 33'h000000000;
      expv[46] = 33'h000000000;
      expv[47] = 33'h000000000;
      expv[48] = 33'h000000000;
      expv[49] = 33'h000000000;
      expv[50] = 33'h000000000;
      expv[51] = 33'h000000000;
      expv[52] = 33'h000000000;
      expv[53] = 33'h000000000;
      expv[54] = 33'h000000000;
      expv[55] = 33'h000000000;
      expv[56] = 33'h000000000;
      expv[57] = 33'h000000000;
      expv[58] = 33'h000000000;
      expv[59] = 33'h000000000;
      expv[60] = 33'h000000000;
      expv[61] = 33'h000000000;
      expv[62] = 33'h000000000;
      expv[63] = 33'h000000000;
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
