// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 67;
  localparam OW = 66;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_aligner dut (
    .clk(clk),
    .rst(in_vec[66:66]),
    .i_ibus_adr(in_vec[65:34]),
    .i_ibus_cyc(in_vec[33:33]),
    .i_wb_ibus_rdt(in_vec[32:1]),
    .i_wb_ibus_ack(in_vec[0:0]),
    .o_ibus_rdt(out_vec[65:34]),
    .o_ibus_ack(out_vec[33:33]),
    .o_wb_ibus_adr(out_vec[32:1]),
    .o_wb_ibus_cyc(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 67'h61a4464a6167dcd84;
    stim[1] = 67'h5c73ce27d1d99e55d;
    stim[2] = 67'h1448c2668e01a4c3b;
    stim[3] = 67'h039398758831e1fa8;
    stim[4] = 67'h3ebef2ae5cbe25b88;
    stim[5] = 67'h3948d66d2d016a816;
    stim[6] = 67'h368dab0353bf092a2;
    stim[7] = 67'h33938cc61ff553147;
    stim[8] = 67'h113793b1beb95d5ba;
    stim[9] = 67'h2a571460506b92688;
    stim[10] = 67'h73d8f8fa2fbb1926d;
    stim[11] = 67'h3578ed9feb9e82a7b;
    stim[12] = 67'h23837cd1b1768dd96;
    stim[13] = 67'h241b76ceb36cf9fcb;
    stim[14] = 67'h28603c62d0ad8c288;
    stim[15] = 67'h3bbf39f17f92f24b8;
    stim[16] = 67'h28ec912be147da84f;
    stim[17] = 67'h2171d06d4da32b6aa;
    stim[18] = 67'h3e78c158a07162891;
    stim[19] = 67'h357394fe31a16f42e;
    stim[20] = 67'h272df78f49042ad12;
    stim[21] = 67'h1c06aa0f764444112;
    stim[22] = 67'h181c0f9c9c8090618;
    stim[23] = 67'h243aae9d40a9cbc09;
    stim[24] = 67'h356806dfde92aa5af;
    stim[25] = 67'h1f0a5f51e67435e3a;
    stim[26] = 67'h2800f37adc87b74be;
    stim[27] = 67'h31941f6790e745db8;
    stim[28] = 67'h01f6a3892faeb9d88;
    stim[29] = 67'h25f573fa3bfd851c3;
    stim[30] = 67'h02d716f86fff6f431;
    stim[31] = 67'h3efc6ed37f92ebf59;
    stim[32] = 67'h17b79e6884fe522f8;
    stim[33] = 67'h22813569a920f1677;
    stim[34] = 67'h183cba025ac3f15d1;
    stim[35] = 67'h3a3b842fbc8fff357;
    stim[36] = 67'h330faa95a8420dcc4;
    stim[37] = 67'h1fab281a0fb45559b;
    stim[38] = 67'h3ae6bb01f167baef3;
    stim[39] = 67'h355dceced9c26f2d5;
    stim[40] = 67'h062b8b775f368a4f0;
    stim[41] = 67'h3da304a1ace659004;
    stim[42] = 67'h3152a6c7fef996747;
    stim[43] = 67'h0711a9ab79003d322;
    stim[44] = 67'h39f4444d8788e3c04;
    stim[45] = 67'h069743993474d2a39;
    stim[46] = 67'h3015ca88aaa509731;
    stim[47] = 67'h23c98a3f1134e4448;
    stim[48] = 67'h3f4ec95165263b9d3;
    stim[49] = 67'h2b5851e9996572a5d;
    stim[50] = 67'h067276aea546a3d71;
    stim[51] = 67'h06fa7373c38cfab6e;
    stim[52] = 67'h1c8c2d54fbe289f47;
    stim[53] = 67'h3784a16505bff9c5d;
    stim[54] = 67'h2099f3b470ae51a14;
    stim[55] = 67'h04dfb201b41ef2988;
    stim[56] = 67'h3ea90e5e329798fa2;
    stim[57] = 67'h25fa558ba032fc9c9;
    stim[58] = 67'h39b8672e86bdf7857;
    stim[59] = 67'h052f0a09f0fe25913;
    stim[60] = 67'h25d832ac17cf6590d;
    stim[61] = 67'h31fe6a2948d7e5b91;
    stim[62] = 67'h229242b4bbd810721;
    stim[63] = 67'h2fd84f8dd1466b1aa;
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
      expv[0] = 66'hxxxxxxxxx0d22325x;
      expv[1] = 66'h23b33cab8e39e713e;
      expv[2] = 66'h1c0349874a2461334;
      expv[3] = 66'h03f51c0341c9cc3b4;
      expv[4] = 66'h0b711c035f5f7957a;
      expv[5] = 66'h1502dc035ca46b371;
      expv[6] = 66'h12545c035b46d5822;
      expv[7] = 66'h2628dc0379c9c6638;
      expv[8] = 66'h3ab77fea889bc9d95;
      expv[9] = 66'h24d13fea952b8a30a;
      expv[10] = 66'h324dbfeab9ec7c7d9;
      expv[11] = 66'h173d054f5abc76cff;
      expv[12] = 66'h1bb2d73d11c1be695;
      expv[13] = 66'h33f9573d320dbb67d;
      expv[14] = 66'h215b185114301e316;
      expv[15] = 66'h3f25e4971ddf9cf8b;
      expv[16] = 66'h028fb509d4764895f;
      expv[17] = 66'h16d5428f90b8e8372;
      expv[18] = 66'h0512028fbf3c60acd;
      expv[19] = 66'h2342de85dab9ca7f1;
      expv[20] = 66'h120855a25396fbc7a;
      expv[21] = 66'h2c8888224e035507b;
      expv[22] = 66'h390120c30c0e07ce4;
      expv[23] = 66'h01539781321d574ea;
      expv[24] = 66'h3d2554b5dab4036fe;
      expv[25] = 66'h2bc77d254f852fa97;
      expv[26] = 66'h2e97fd25540079bde;
      expv[27] = 66'h0bb73d2558ca0fb44;
      expv[28] = 66'h33b13d2540fb51c51;
      expv[29] = 66'h0a387d2572fab9fd9;
      expv[30] = 66'h1e8637fb216b8b7cb;
      expv[31] = 66'h17eb1ffeff7e376a3;
      expv[32] = 66'h245f3f25cbdbcf34c;
      expv[33] = 66'h22ceff25f1409ab55;
      expv[34] = 66'h3587e2ba2c1e5d012;
      expv[35] = 66'h391ffe6add1dc217d;
      expv[36] = 66'h1b98b91fd987d54b5;
      expv[37] = 66'h2ab3791fefd5940d8;
      expv[38] = 66'h35de5f68bd735d817;
      expv[39] = 66'h3384de5a9aaee7676;
      expv[40] = 66'h149e3384c315c5bc2;
      expv[41] = 66'h3200b384ded182515;
      expv[42] = 66'h2ce8f384f8a953647;
      expv[43] = 66'h32007a644388d4d5b;
      expv[44] = 66'h0f11c7809cfa2226c;
      expv[45] = 66'h28e9a547234ba1cc9;
      expv[46] = 66'h154a12e6180ae5445;
      expv[47] = 66'h0889154a11e4c5200;
      expv[48] = 66'h373a554a3fa764a93;
      expv[49] = 66'h254b8a4c75ac28f54;
      expv[50] = 66'h0a8d47ae03393b575;
      expv[51] = 66'h356dca8d437d39ba6;
      expv[52] = 66'h13e8ca8d6e4616aaf;
      expv[53] = 66'h0b7ff38bbbc250b28;
      expv[54] = 66'h215ca342904cf9da3;
      expv[55] = 66'h283de531026fd900d;
      expv[56] = 66'h252f31f45f54872f1;
      expv[57] = 66'h0065f93912fd2ac5d;
      expv[58] = 66'h2f0ac065fcdc3397c;
      expv[59] = 66'h21fc4b2242978504f;
      expv[60] = 66'h0b21a1fc72ec19568;
      expv[61] = 66'h0b722f9ef8ff35152;
      expv[62] = 66'h20e411aff149215ad;
      expv[63] = 66'h228cd63557ec27c6e;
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
