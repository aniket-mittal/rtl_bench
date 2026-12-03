// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 101;
  localparam OW = 66;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_aligner dut (
    .clk(clk),
    .rst_n(in_vec[100:100]),
    .fetch_valid_i(in_vec[99:99]),
    .if_valid_i(in_vec[98:98]),
    .fetch_rdata_i(in_vec[97:66]),
    .branch_addr_i(in_vec[65:34]),
    .branch_i(in_vec[33:33]),
    .hwlp_addr_i(in_vec[32:1]),
    .hwlp_update_pc_i(in_vec[0:0]),
    .aligner_ready_o(out_vec[65:65]),
    .instr_aligned_o(out_vec[64:33]),
    .instr_valid_o(out_vec[32:32]),
    .pc_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 101'h0fcbbfda010f4ffed59fbcaa4f;
    stim[1] = 101'h0e239a0b3098d54a2722bfbc65;
    stim[2] = 101'h1365e42c521e326f7c5e80f972;
    stim[3] = 101'h13a27e28faacd65f426570129a;
    stim[4] = 101'h1d154c5beccea02efe9791085f;
    stim[5] = 101'h11e63ea275e181c00a25286850;
    stim[6] = 101'h10ed88f2ffe071afcfa2ff286c;
    stim[7] = 101'h191be0071cd9b005bc3a8da0db;
    stim[8] = 101'h1f49d283038d9f142711603af8;
    stim[9] = 101'h1873efa95fedc7d4c41e6d1517;
    stim[10] = 101'h1d6c34ab120f6a56a25b1595a2;
    stim[11] = 101'h13c40fbd20b5659c3b139d4d71;
    stim[12] = 101'h1e33326d90404cd34e8a8631bf;
    stim[13] = 101'h117db179e1f8f6dfd40b7956dd;
    stim[14] = 101'h11596bed3c597a63d77ad4d3ac;
    stim[15] = 101'h1108a10ef62c75ae1ad348cefc;
    stim[16] = 101'h1afaaece797ff7f29dd33f1a41;
    stim[17] = 101'h1f3d0d82a6d64a89d749481989;
    stim[18] = 101'h14d2cfde10189b4aa826b09e3e;
    stim[19] = 101'h1e113e7ee3a2215a8d2166c3d3;
    stim[20] = 101'h138cfe47218b6d10c3633f5760;
    stim[21] = 101'h140af4ebc31e2b3b9c6748aa42;
    stim[22] = 101'h1a7da46c5bdb5e3b3bcdda9b7d;
    stim[23] = 101'h1a613b7d9ec6640159c7908df7;
    stim[24] = 101'h14ae863cb9cdccada0f4c7d8c4;
    stim[25] = 101'h110dfa7141980f87540450421a;
    stim[26] = 101'h11dfc942372dc5b91d0adea1b0;
    stim[27] = 101'h10792d598873cf25cc7e66cbc1;
    stim[28] = 101'h1ab06208daea5d1227ed6f6c44;
    stim[29] = 101'h11bfa0e3daadf90f188c8fb660;
    stim[30] = 101'h166a689804306cd666a0aa7ffc;
    stim[31] = 101'h1f144f6f64e191bd09152de0e9;
    stim[32] = 101'h1ec9dcc38fb6b728c8a25ff927;
    stim[33] = 101'h18f7298e8c0e49b5fc074932af;
    stim[34] = 101'h1b0a7a2ce8a86df7e618dea4a4;
    stim[35] = 101'h1c7e9627479a5fe158c0ea80a5;
    stim[36] = 101'h11c37fdbc2ce2be535043bfe54;
    stim[37] = 101'h1c15ed1fa8ca0cb1ba957fd420;
    stim[38] = 101'h1323cf2ed0bcbca6fef914cef6;
    stim[39] = 101'h10ee2bd41bdbf8993520798b64;
    stim[40] = 101'h1b8eaae0235b2c06129a6de072;
    stim[41] = 101'h161884ebdfed0d977c6d3bff42;
    stim[42] = 101'h10594063a62ffdb3d98121603a;
    stim[43] = 101'h1d751cbfbfa0c1b488988b26df;
    stim[44] = 101'h1cf8f38436e286bfa4f70140b7;
    stim[45] = 101'h1b708d0fec9adecbc0fb6afa87;
    stim[46] = 101'h1cc633d2851945e4aaf93464e7;
    stim[47] = 101'h16c8aaed51b876b5413ef19c39;
    stim[48] = 101'h133a66abf23dc24937e83050c5;
    stim[49] = 101'h101ccca83118e0c9c53d44d754;
    stim[50] = 101'h1efe835b05e4368c0b83273740;
    stim[51] = 101'h1cf574fa2f47b449f0519bab2d;
    stim[52] = 101'h1c75898b8198511857ca27a125;
    stim[53] = 101'h18d1590ba13b42d45ebbe17af7;
    stim[54] = 101'h1dad579d2f71923b46780f446c;
    stim[55] = 101'h189f2e5e66a1ee5bf14d5f8f78;
    stim[56] = 101'h1c9d8f0ac893791a69d36402ea;
    stim[57] = 101'h168c40fad02f96585a77e58c89;
    stim[58] = 101'h1fd5896f479a8db4a3a5407f7c;
    stim[59] = 101'h1588c2a2d1a535f6e7ab215023;
    stim[60] = 101'h151b3aa04ba5df8324cf47ed91;
    stim[61] = 101'h1b544f9f0c98a1cadbd0883c6d;
    stim[62] = 101'h1f02e215c78b6362e39f438255;
    stim[63] = 101'h1f445bac98e9d4e3cb9c292a39;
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
      expv[0] = 66'h3e5dfed0100000000;
      expv[1] = 66'h311cd059900000000;
      expv[2] = 66'h3b2f2162800000000;
      expv[3] = 66'h3d13f147c00000000;
      expv[4] = 66'h28aa62df7ab3597d0;
      expv[5] = 66'h2f31f513a33a80bbf;
      expv[6] = 66'h276c476c478607002;
      expv[7] = 66'h28df08df1f81c6bf3;
      expv[8] = 66'h3a4e9a4e9f81c6bf3;
      expv[9] = 66'h239f7d4afe367c509;
      expv[10] = 66'h2b61a5589e367c509;
      expv[11] = 66'h3e207de9083da95a8;
      expv[12] = 66'h3199919992d59670e;
      expv[13] = 66'h2bed8bed8101334d3;
      expv[14] = 66'h2acb4acb4101334d3;
      expv[15] = 66'h28450877a165e98f5;
      expv[16] = 66'h37d57673c8b1d6b86;
      expv[17] = 66'h39e86c1528b1d6b86;
      expv[18] = 66'h26967ef08b592a275;
      expv[19] = 66'h3089f3f71b592a275;
      expv[20] = 66'h32391089eb592a277;
      expv[21] = 66'h2057a75e062db4430;
      expv[22] = 66'h33ed2362d62db4430;
      expv[23] = 66'h3309d309df6d78ece;
      expv[24] = 66'h257425742f6d78ece;
      expv[25] = 66'h286fc86fcf6d78ece;
      expv[26] = 66'h2efe4efe4f6d78ece;
      expv[27] = 66'h23c96acc4f6d78ece;
      expv[28] = 66'h358315831f6d78ece;
      expv[29] = 66'h2dfd071ecba974489;
      expv[30] = 66'h335344c02ba974489;
      expv[31] = 66'h38a27b7b30c1b3599;
      expv[32] = 66'h261c78a270c1b359b;
      expv[33] = 66'h2c74764ef0c1b359f;
      expv[34] = 66'h3167564ef0c1b359f;
      expv[35] = 66'h23f4b13a32a1b7df9;
      expv[36] = 66'h2e1be3f4b2a1b7dfb;
      expv[37] = 66'h00af63f4b2a1b7dfb;
      expv[38] = 66'h391e7976832832c6e;
      expv[39] = 66'h2771477142f2f29bf;
      expv[40] = 66'h3c755c7552f2f29bf;
      expv[41] = 66'h30c4275eed6cb0184;
      expv[42] = 66'h22ca031d2d6cb0184;
      expv[43] = 66'h2ba8e5fdfd6cb0184;
      expv[44] = 66'h27c79c21b4c45936f;
      expv[45] = 66'h1b8467c794c459371;
      expv[46] = 66'h063187c794c459371;
      expv[47] = 66'h3645564544651792a;
      expv[48] = 66'h39d339d324651792a;
      expv[49] = 66'h20e6654188f70924d;
      expv[50] = 66'h37f41ad838f70924d;
      expv[51] = 66'h27aba7abb790da302;
      expv[52] = 66'h23ac4c5c1790da304;
      expv[53] = 66'h268ac85d166144615;
      expv[54] = 66'h2d6aad6ab4ed0b517;
      expv[55] = 66'h24f972f33dc648ed1;
      expv[56] = 66'h24ec78565dc648ed1;
      expv[57] = 66'h27d684ec6dc648ed3;
      expv[58] = 66'h3eac5eac50be59616;
      expv[59] = 66'h2c4615168e6a36d28;
      expv[60] = 66'h28d9d5024694d7db9;
      expv[61] = 66'h3aa27cf87694d7db9;
      expv[62] = 66'h381718171262872b6;
      expv[63] = 66'h3a22dd64de2d8d8b8;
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
