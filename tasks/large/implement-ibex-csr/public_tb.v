// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 34;
  localparam OW = 33;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_csr dut (
    .clk_i(clk),
    .rst_ni(in_vec[33:33]),
    .wr_data_i(in_vec[32:1]),
    .wr_en_i(in_vec[0:0]),
    .rd_data_o(out_vec[32:1]),
    .rd_error_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 34'h1656539e3;
    stim[1] = 34'h1e5efd9b1;
    stim[2] = 34'h3379c6477;
    stim[3] = 34'h214232ae8;
    stim[4] = 34'h21195b413;
    stim[5] = 34'h22537c04f;
    stim[6] = 34'h2cc26333b;
    stim[7] = 34'h26d18227b;
    stim[8] = 34'h2e6483bfa;
    stim[9] = 34'h28a750bcd;
    stim[10] = 34'h383102414;
    stim[11] = 34'h3fa07f3d8;
    stim[12] = 34'h24e0339b2;
    stim[13] = 34'h3a267422a;
    stim[14] = 34'h2c558194a;
    stim[15] = 34'h2c7ceb46f;
    stim[16] = 34'h2faa325ce;
    stim[17] = 34'h3912bb963;
    stim[18] = 34'h34e5dd98b;
    stim[19] = 34'h2fbb7fa42;
    stim[20] = 34'h38ae045cb;
    stim[21] = 34'h221e2deab;
    stim[22] = 34'h3dbf6b217;
    stim[23] = 34'h39b4e3e42;
    stim[24] = 34'h2ca711bcb;
    stim[25] = 34'h3c342e521;
    stim[26] = 34'h3de42b623;
    stim[27] = 34'h300b37167;
    stim[28] = 34'h3ec0caa0b;
    stim[29] = 34'h2d0747c36;
    stim[30] = 34'h378d18ea0;
    stim[31] = 34'h2d1d1d5a2;
    stim[32] = 34'h32b02bdaf;
    stim[33] = 34'h2a1300f10;
    stim[34] = 34'h2feec9a8f;
    stim[35] = 34'h3316ae972;
    stim[36] = 34'h3ce37734e;
    stim[37] = 34'h304666934;
    stim[38] = 34'h35508d9a4;
    stim[39] = 34'h2c9b671fb;
    stim[40] = 34'h2909dff50;
    stim[41] = 34'h25dc7b1b8;
    stim[42] = 34'h3c1bed97c;
    stim[43] = 34'h3e3b23d70;
    stim[44] = 34'h22db2359e;
    stim[45] = 34'h3b9342606;
    stim[46] = 34'h29dad3725;
    stim[47] = 34'h16cd0e9e8;
    stim[48] = 34'h3718e5339;
    stim[49] = 34'h2883843fd;
    stim[50] = 34'h3457df4e8;
    stim[51] = 34'h3213515cd;
    stim[52] = 34'h1cb77566b;
    stim[53] = 34'h209e56777;
    stim[54] = 34'h21be6ff73;
    stim[55] = 34'h33b90e7f5;
    stim[56] = 34'h25fec1b0e;
    stim[57] = 34'h36ddee078;
    stim[58] = 34'h29feed0ee;
    stim[59] = 34'h21f5f1197;
    stim[60] = 34'h313874007;
    stim[61] = 34'h25302b3df;
    stim[62] = 34'h3433de14d;
    stim[63] = 34'h3afc1384a;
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
      expv[3] = 33'h1379c6476;
      expv[4] = 33'h1379c6476;
      expv[5] = 33'h01195b412;
      expv[6] = 33'h02537c04e;
      expv[7] = 33'h0cc26333a;
      expv[8] = 33'h06d18227a;
      expv[9] = 33'h06d18227a;
      expv[10] = 33'h08a750bcc;
      expv[11] = 33'h08a750bcc;
      expv[12] = 33'h08a750bcc;
      expv[13] = 33'h08a750bcc;
      expv[14] = 33'h08a750bcc;
      expv[15] = 33'h08a750bcc;
      expv[16] = 33'h0c7ceb46e;
      expv[17] = 33'h0c7ceb46e;
      expv[18] = 33'h1912bb962;
      expv[19] = 33'h14e5dd98a;
      expv[20] = 33'h14e5dd98a;
      expv[21] = 33'h18ae045ca;
      expv[22] = 33'h021e2deaa;
      expv[23] = 33'h1dbf6b216;
      expv[24] = 33'h1dbf6b216;
      expv[25] = 33'h0ca711bca;
      expv[26] = 33'h1c342e520;
      expv[27] = 33'h1de42b622;
      expv[28] = 33'h100b37166;
      expv[29] = 33'h1ec0caa0a;
      expv[30] = 33'h1ec0caa0a;
      expv[31] = 33'h1ec0caa0a;
      expv[32] = 33'h1ec0caa0a;
      expv[33] = 33'h12b02bdae;
      expv[34] = 33'h12b02bdae;
      expv[35] = 33'h0feec9a8e;
      expv[36] = 33'h0feec9a8e;
      expv[37] = 33'h0feec9a8e;
      expv[38] = 33'h0feec9a8e;
      expv[39] = 33'h0feec9a8e;
      expv[40] = 33'h0c9b671fa;
      expv[41] = 33'h0c9b671fa;
      expv[42] = 33'h0c9b671fa;
      expv[43] = 33'h0c9b671fa;
      expv[44] = 33'h0c9b671fa;
      expv[45] = 33'h0c9b671fa;
      expv[46] = 33'h0c9b671fa;
      expv[47] = 33'h000000000;
      expv[48] = 33'h000000000;
      expv[49] = 33'h1718e5338;
      expv[50] = 33'h0883843fc;
      expv[51] = 33'h0883843fc;
      expv[52] = 33'h000000000;
      expv[53] = 33'h000000000;
      expv[54] = 33'h009e56776;
      expv[55] = 33'h01be6ff72;
      expv[56] = 33'h13b90e7f4;
      expv[57] = 33'h13b90e7f4;
      expv[58] = 33'h13b90e7f4;
      expv[59] = 33'h13b90e7f4;
      expv[60] = 33'h01f5f1196;
      expv[61] = 33'h113874006;
      expv[62] = 33'h05302b3de;
      expv[63] = 33'h1433de14c;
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
