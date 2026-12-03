// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 115;
  localparam OW = 45;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_fma dut (
    .clk_i(clk),
    .rst_ni(in_vec[114:114]),
    .operands_i(in_vec[113:18]),
    .is_boxed_i(in_vec[17:15]),
    .rnd_mode_i(in_vec[14:12]),
    .op_i(in_vec[11:8]),
    .op_mod_i(in_vec[7:7]),
    .tag_i(in_vec[6:6]),
    .mask_i(in_vec[5:5]),
    .aux_i(in_vec[4:4]),
    .in_valid_i(in_vec[3:3]),
    .flush_i(in_vec[2:2]),
    .out_ready_i(in_vec[1:1]),
    .reg_ena_i(in_vec[0:0]),
    .in_ready_o(out_vec[44:44]),
    .result_o(out_vec[43:12]),
    .status_o(out_vec[11:7]),
    .extension_bit_o(out_vec[6:6]),
    .tag_o(out_vec[5:5]),
    .mask_o(out_vec[4:4]),
    .aux_o(out_vec[3:3]),
    .out_valid_o(out_vec[2:2]),
    .busy_o(out_vec[1:1]),
    .early_out_valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 115'h12bc85bc02dff58037c42640cabdb;
    stim[1] = 115'h107ce7f23a24bd0d488201dc8f972;
    stim[2] = 115'h4c8588b162179f12ff41fe42ba9de;
    stim[3] = 115'h7569c1071da2e34c82960206e3578;
    stim[4] = 115'h717ca27a28f5ae3c8c7a5131e5d68;
    stim[5] = 115'h43ed0cb35cb3598bee6b53181c1e0;
    stim[6] = 115'h7659746c1e8e779d21abc95cc5a05;
    stim[7] = 115'h79fe2f1cbad2c68b3aa4eb35631c0;
    stim[8] = 115'h47cb71efb06795aba436a63127be7;
    stim[9] = 115'h407eedc192c6cbdcb442c1ee3f298;
    stim[10] = 115'h7ae009b3a5b3dcab788ec212f6c6d;
    stim[11] = 115'h7a3554fc5070c8dd00ba554507389;
    stim[12] = 115'h678e30a61331d152837db6a0bd8d7;
    stim[13] = 115'h5c4a69946095be79e944aed0aefd9;
    stim[14] = 115'h51d26b5579f8b3a376819b41b7ff0;
    stim[15] = 115'h7997fe2fba35c64d731b279f6057a;
    stim[16] = 115'h7af135a4a15f8864e5fc727af0479;
    stim[17] = 115'h55b91d9d2ce3563d04bb3f85a6321;
    stim[18] = 115'h6c85b55f8d5d37b962ba89d533638;
    stim[19] = 115'h5710fb78609690dd5efb73091f1b3;
    stim[20] = 115'h4b527d95bd69bdfe5c8a8af1d99ab;
    stim[21] = 115'h6ad0d7759398d0483e55d1cce82d7;
    stim[22] = 115'h6ede910c24613216320fca4073f9e;
    stim[23] = 115'h6ad06cdc087fd4b1a411e75b23e8e;
    stim[24] = 115'h58dd5c39cde1a7b1ac7e39b12ef61;
    stim[25] = 115'h74a14e9d4cde62db06cf30b9a4694;
    stim[26] = 115'h69d336dba333a862e2869afc7cfee;
    stim[27] = 115'h64f878f19ebc91d6793c299593ef2;
    stim[28] = 115'h55be0cd1505d7c10ce184f041a06f;
    stim[29] = 115'h40e9ea494b0a19bf40001caf10434;
    stim[30] = 115'h77c9d589d58bcdf7ff03d1e0d7543;
    stim[31] = 115'h7c12299c1de036d80a4afa8e8fe3a;
    stim[32] = 115'h701cb60aea7957a3bd2ed6a4e0abc;
    stim[33] = 115'h5d02c6f42ef8fec7638ad6f05a10b;
    stim[34] = 115'h6865dbb8c1ed5d85c8edc67268a8f;
    stim[35] = 115'h47ba9c77868d3c8170e9f9e88f0de;
    stim[36] = 115'h767ebe98db741942cdba913ff6211;
    stim[37] = 115'h4a2d35fa9ea60b5f885136476087c;
    stim[38] = 115'h44e59d427a016922852344ae7090a;
    stim[39] = 115'h65cd134abd01f3dea8434b50772b2;
    stim[40] = 115'h4a2a1990b4e6ec5fda4db6b023534;
    stim[41] = 115'h7215b22b9ee52651ec0575fa7f454;
    stim[42] = 115'h4282f105e509dc11bc059bf3e1a80;
    stim[43] = 115'h47a0cf0e4d1e144417208dacc4308;
    stim[44] = 115'h70e768f289913f223be2a94224e3b;
    stim[45] = 115'h5db1c2eb748f5bed350e0e7d4d1a0;
    stim[46] = 115'h5ff11591df6dcd11f63d1b5297438;
    stim[47] = 115'h5e5f43b1e61cc61c0870c91ddca32;
    stim[48] = 115'h599b1a04fcaeefbda11dc209e9aa0;
    stim[49] = 115'h5dda32d2218cd23cc827b3aa63b6a;
    stim[50] = 115'h6bfb51ea0e8b4b32e2b46ab98ad37;
    stim[51] = 115'h5f4854eb03741481aaa34f3cd81c9;
    stim[52] = 115'h6f629d83ee131ca81c77916127a39;
    stim[53] = 115'h50b6047ae098eccd5e8cc1b788bf3;
    stim[54] = 115'h40b36e0acb7ceedc4c307ad97a55f;
    stim[55] = 115'h65310feaa30a41c30beea0eb353f4;
    stim[56] = 115'h625aa216e85211d0427ae27ce34e9;
    stim[57] = 115'h42cec3c08dcc476748c2bf8623910;
    stim[58] = 115'h57c01ab3f56f3c2424ba9966b2a9d;
    stim[59] = 115'h7f545a4bd1729078d1ac3f6d7eda8;
    stim[60] = 115'h7ba209f495a83401461106e4eb6ca;
    stim[61] = 115'h7bfd0e24d7a33e142a2a1fa5b1267;
    stim[62] = 115'h7808c440b95dd391617508dbd7d9b;
    stim[63] = 115'h50771f790ee0b83c5f23a6ef8249b;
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
      expv[0] = 45'h17fc0000086e;
      expv[1] = 45'h17fc00000878;
      expv[2] = 45'h17fc0000086e;
      expv[3] = 45'h07fc0000087e;
      expv[4] = 45'h07fc00000876;
      expv[5] = 45'h07fc00000070;
      expv[6] = 45'h07fc00000840;
      expv[7] = 45'h07fc00000060;
      expv[8] = 45'h17fc00000870;
      expv[9] = 45'h04b1b2f720ce;
      expv[10] = 45'h07fc00000876;
      expv[11] = 45'h07fc00000046;
      expv[12] = 45'h17fc00000868;
      expv[13] = 45'h07fc0000006e;
      expv[14] = 45'h0e7e2ce8e0f8;
      expv[15] = 45'h17fc0000087e;
      expv[16] = 45'h07fc0000087e;
      expv[17] = 45'h07fc00000050;
      expv[18] = 45'h07fc0000085e;
      expv[19] = 45'h17fc00000058;
      expv[20] = 45'h17fc00000856;
      expv[21] = 45'h17fc00000068;
      expv[22] = 45'h13b7a44300ce;
      expv[23] = 45'h17fc00000846;
      expv[24] = 45'h07fc00000070;
      expv[25] = 45'h07fc00000848;
      expv[26] = 45'h1274cdb6e0f6;
      expv[27] = 45'h17fc00000878;
      expv[28] = 45'h17fc00000076;
      expv[29] = 45'h07fc00000858;
      expv[30] = 45'h17fc00000860;
      expv[31] = 45'h17fc0000085e;
      expv[32] = 45'h07fc0000085e;
      expv[33] = 45'h17fc00000046;
      expv[34] = 45'h17fc00000846;
      expv[35] = 45'h17fc0000006e;
      expv[36] = 45'h06dd0650b0c8;
      expv[37] = 45'h07fc0000087e;
      expv[38] = 45'h17fc00000846;
      expv[39] = 45'h1f407cf7a0d8;
      expv[40] = 45'h07fc00000858;
      expv[41] = 45'h07fc00000868;
      expv[42] = 45'h07fc00000840;
      expv[43] = 45'h07fc00000046;
      expv[44] = 45'h17fc0000085e;
      expv[45] = 45'h07fc00000050;
      expv[46] = 45'h07fc0000085e;
      expv[47] = 45'h17fc00000858;
      expv[48] = 45'h07fc00000850;
      expv[49] = 45'h17fc00000876;
      expv[50] = 45'h17fc00000858;
      expv[51] = 45'h07fc00000066;
      expv[52] = 45'h07fc0000085e;
      expv[53] = 45'h17fc00000878;
      expv[54] = 45'h17fc0000086e;
      expv[55] = 45'h07fc00000078;
      expv[56] = 45'h07fc00000876;
      expv[57] = 45'h07fc00000848;
      expv[58] = 45'h07fc0000084e;
      expv[59] = 45'h07fc00000856;
      expv[60] = 45'h17fc00000866;
      expv[61] = 45'h1eff438920f0;
      expv[62] = 45'h17fc0000084e;
      expv[63] = 45'h17fc0000084e;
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
