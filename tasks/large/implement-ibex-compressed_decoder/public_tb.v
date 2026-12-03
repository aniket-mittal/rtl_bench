// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 36;
  localparam OW = 36;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_compressed_decoder dut (
    .clk_i(clk),
    .rst_ni(in_vec[35:35]),
    .valid_i(in_vec[34:34]),
    .id_in_ready_i(in_vec[33:33]),
    .instr_i(in_vec[32:1]),
    .flush_expanded_i(in_vec[0:0]),
    .instr_o(out_vec[35:4]),
    .is_compressed_o(out_vec[3:3]),
    .gets_expanded_o(out_vec[2:1]),
    .illegal_instr_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 36'h035e284b4;
    stim[1] = 36'h1ff34b6ff;
    stim[2] = 36'hf0a5aa413;
    stim[3] = 36'he3ea95a7c;
    stim[4] = 36'h82efcf0f1;
    stim[5] = 36'hf98093594;
    stim[6] = 36'hcd07ab124;
    stim[7] = 36'hc8cf6861e;
    stim[8] = 36'hb4cb5b6e5;
    stim[9] = 36'hb4507f04c;
    stim[10] = 36'ha20ac32ce;
    stim[11] = 36'h80463fa85;
    stim[12] = 36'he78031435;
    stim[13] = 36'h9b2fcaedd;
    stim[14] = 36'h9e9c1b599;
    stim[15] = 36'ha2ce1eb14;
    stim[16] = 36'heacccfb10;
    stim[17] = 36'hac96b6bfa;
    stim[18] = 36'h8e7fc89d1;
    stim[19] = 36'hc58e66eae;
    stim[20] = 36'hdafae1bf4;
    stim[21] = 36'h80ff86bf7;
    stim[22] = 36'h979502b70;
    stim[23] = 36'hcddce435a;
    stim[24] = 36'hb9e4221cf;
    stim[25] = 36'haca6051f2;
    stim[26] = 36'hf2a33112b;
    stim[27] = 36'ha25c367da;
    stim[28] = 36'hf28d3d00c;
    stim[29] = 36'heb20d0805;
    stim[30] = 36'hac228f075;
    stim[31] = 36'hf639faccd;
    stim[32] = 36'hab7391c0f;
    stim[33] = 36'hefc9f86f6;
    stim[34] = 36'hc15a68aa1;
    stim[35] = 36'hd2ddae6ca;
    stim[36] = 36'hdb0405ba7;
    stim[37] = 36'hfb60e8aaa;
    stim[38] = 36'hc4c5c4a2c;
    stim[39] = 36'he5a8b30b7;
    stim[40] = 36'h8d509771b;
    stim[41] = 36'h9fbfbe828;
    stim[42] = 36'hfbb92877b;
    stim[43] = 36'haad126596;
    stim[44] = 36'h9d87c27db;
    stim[45] = 36'haebe88d89;
    stim[46] = 36'hd9b265832;
    stim[47] = 36'h5c667895a;
    stim[48] = 36'ha4a47f543;
    stim[49] = 36'hd138073c1;
    stim[50] = 36'h861cf7e7d;
    stim[51] = 36'h99a254263;
    stim[52] = 36'hbea1ca0ef;
    stim[53] = 36'h93e3f7deb;
    stim[54] = 36'hb4ab17ee1;
    stim[55] = 36'hcca53e586;
    stim[56] = 36'hf22729815;
    stim[57] = 36'ha61ead255;
    stim[58] = 36'h8e9371e20;
    stim[59] = 36'hff79a94b9;
    stim[60] = 36'h91cd64442;
    stim[61] = 36'hf6837bbb3;
    stim[62] = 36'h9c508b678;
    stim[63] = 36'hc0bdf49e8;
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
      expv[0] = 36'h094122038;
      expv[1] = 36'hff9a5b7f0;
      expv[2] = 36'hfe2002138;
      expv[3] = 36'h00050913c;
      expv[4] = 36'h177e78789;
      expv[5] = 36'h012a8ab38;
      expv[6] = 36'h024128838;
      expv[7] = 36'h467b430f0;
      expv[8] = 36'h0bc12a238;
      expv[9] = 36'ha283f8269;
      expv[10] = 36'h105619670;
      expv[11] = 36'h0231fd429;
      expv[12] = 36'h00600a338;
      expv[13] = 36'h0f8127038;
      expv[14] = 36'h02b6aa238;
      expv[15] = 36'h1670f58a9;
      expv[16] = 36'h56667d889;
      expv[17] = 36'heefff06f8;
      expv[18] = 36'h04c4a5038;
      expv[19] = 36'h2c7337570;
      expv[20] = 36'h01ed9d938;
      expv[21] = 36'h07fc35fb0;
      expv[22] = 36'h2e8107138;
      expv[23] = 36'h46a000ef8;
      expv[24] = 36'hcf2110e70;
      expv[25] = 36'h0de000ef8;
      expv[26] = 36'h0054f4938;
      expv[27] = 36'hdebff06f8;
      expv[28] = 36'h9469e8069;
      expv[29] = 36'h000400678;
      expv[30] = 36'h6114783a9;
      expv[31] = 36'h039126238;
      expv[32] = 36'h5b9c8e070;
      expv[33] = 36'h7e4fc37b0;
      expv[34] = 36'h00c526038;
      expv[35] = 36'hffff93378;
      expv[36] = 36'hd8202dd30;
      expv[37] = 36'h015005138;
      expv[38] = 36'h262e25169;
      expv[39] = 36'h2d45985b0;
      expv[40] = 36'hd73ff06f8;
      expv[41] = 36'hfdfdf4149;
      expv[42] = 36'h00f003938;
      expv[43] = 36'h568932cb0;
      expv[44] = 36'hffb383938;
      expv[45] = 36'h00c6a4838;
      expv[46] = 36'h216000ef8;
      expv[47] = 36'h060485638;
      expv[48] = 36'hf40698e38;
      expv[49] = 36'h89c039e09;
      expv[50] = 36'h30e7bf3e9;
      expv[51] = 36'h40c0006f8;
      expv[52] = 36'hf50e50770;
      expv[53] = 36'hbfdff06f8;
      expv[54] = 36'ha558bf709;
      expv[55] = 36'h6529f2c30;
      expv[56] = 36'h08012c038;
      expv[57] = 36'h30f5692a9;
      expv[58] = 36'h00c710238;
      expv[59] = 36'h014627838;
      expv[60] = 36'h108000ef8;
      expv[61] = 36'hf8058fe38;
      expv[62] = 36'h070727838;
      expv[63] = 36'h05efa4f49;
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
