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
    stim[0] = 115'h094a667bf74102ef6f3f81751b89e;
    stim[1] = 115'h08a27499241caa3e0ab97df77883f;
    stim[2] = 115'h76eaa513c095d963cbda004d73e9e;
    stim[3] = 115'h4ae7ce3f30887b72b0170816f5358;
    stim[4] = 115'h4a91866d9b33757b754f58b5ce08c;
    stim[5] = 115'h4dcc4b877861098af2eb1053fd43c;
    stim[6] = 115'h6186217f1dc4de5e704426ebbbdd9;
    stim[7] = 115'h515f8b1432ce6c39f9a129e4c567c;
    stim[8] = 115'h47a5f25fa4e090141c5ae3d88fa77;
    stim[9] = 115'h4154702ca9f05bd7a4eb774169b82;
    stim[10] = 115'h7c483a3d6d174d139ea1c64d744c0;
    stim[11] = 115'h6fd6c706c00a0e77eeb3164da4bf6;
    stim[12] = 115'h4607348b15b2430f4ef5ebe890d65;
    stim[13] = 115'h41626a7cf1b66e046e6ad1b6cae72;
    stim[14] = 115'h5231348585d2e182516f9d0169254;
    stim[15] = 115'h6608db98b618fa893fdf6c3e7dd85;
    stim[16] = 115'h6aee06f6f26e130a997081b8900da;
    stim[17] = 115'h708b141ddfd0c8b86c3694e67c147;
    stim[18] = 115'h63ab0b973edc23f1c64daef873b28;
    stim[19] = 115'h454b5e2b36e5a03bcddb908bbf9e9;
    stim[20] = 115'h60943eaec93bfff53b80530822902;
    stim[21] = 115'h749a5187e5f10d55bd5b055edf336;
    stim[22] = 115'h4d204a9615994c4bddc1781bf221a;
    stim[23] = 115'h6edba7b302ff88b6ce88fee86cbb2;
    stim[24] = 115'h559af8ed2510481c18a499cbcd626;
    stim[25] = 115'h5095985310c6e82bde59085b45ef2;
    stim[26] = 115'h6bf4d0ed71a30b9999590f07c4b17;
    stim[27] = 115'h62934c0f525a3e48a9830ddbc22c9;
    stim[28] = 115'h5c841a6408ab21b8b72ce90fd0bc9;
    stim[29] = 115'h68ffeb1a418c9f22e91c0bcbaf3e3;
    stim[30] = 115'h6cef7d51c51800ef20da8de0f8ee6;
    stim[31] = 115'h6c03fecbc5b16ea6e5901a22319aa;
    stim[32] = 115'h76497b39e890ebe1a0e3e6c1546a4;
    stim[33] = 115'h7c09142adb0ea6f7641ebddb6f58b;
    stim[34] = 115'h4bd19230ec8fe2ade2ee03250e0cb;
    stim[35] = 115'h7aca01c41788943db135b8b9dc0ed;
    stim[36] = 115'h49910c4cadb28ad285411341ccbcc;
    stim[37] = 115'h42ef2005cd552bcc8e04c05405a2e;
    stim[38] = 115'h50aa4fdd263d91be3a9f8b23786fa;
    stim[39] = 115'h67f40e4245fdad3d9d4d51c07b919;
    stim[40] = 115'h55af50833e2f3cbe1c2a6981be1c1;
    stim[41] = 115'h6cd8e38f4a3e8879fcdf1c05558ae;
    stim[42] = 115'h65b77db68cee029a8f6227079fa5f;
    stim[43] = 115'h59dc6dc84ba321769003ecc33d2a3;
    stim[44] = 115'h4e5d496ef831cecc7e764ff1be4ec;
    stim[45] = 115'h61dd179a524c669ed235f4098297f;
    stim[46] = 115'h5498120760711f4650200ef4f83ca;
    stim[47] = 115'h5b071d6bbf48a475dd53c6fe040cf;
    stim[48] = 115'h75b56db927fbe57355a9d7b8e3ed5;
    stim[49] = 115'h792fd5ce8c42aa4fcc659eb6a22ac;
    stim[50] = 115'h5e513ab45c051af6f6768ff8f1eff;
    stim[51] = 115'h43d21d1c2736058311917db170593;
    stim[52] = 115'h7b2184c38f1116ec18ba68b4bec57;
    stim[53] = 115'h42c7c20765834aeabe038f639876b;
    stim[54] = 115'h705b274254d9a1229d7f73a20d98b;
    stim[55] = 115'h663ca5b156cdea3711abcc3c9182f;
    stim[56] = 115'h467c21429a89a23a92c71df9115fe;
    stim[57] = 115'h5bd55d849e61124e861914c8bc989;
    stim[58] = 115'h4dbdc683209b205517884cc45d2dc;
    stim[59] = 115'h4c9204b486015d76c45b11649e2e1;
    stim[60] = 115'h7abf2e1890e44cff45864bca52f7d;
    stim[61] = 115'h69cb8a034587708673f68420ba125;
    stim[62] = 115'h76563ca1c72c7c9ff370c3bd4b1d1;
    stim[63] = 115'h62134321b27f113c6b427306078a7;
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
      expv[0] = 45'h17fc0000084e;
      expv[1] = 45'h17fc0000085e;
      expv[2] = 45'h17fc0000084e;
      expv[3] = 45'h07fc0000006e;
      expv[4] = 45'h07fc00000046;
      expv[5] = 45'h07fc0000085e;
      expv[6] = 45'h07fc0000086e;
      expv[7] = 45'h07fc0000087e;
      expv[8] = 45'h17fc00000878;
      expv[9] = 45'h17fc00000840;
      expv[10] = 45'h07fc00000860;
      expv[11] = 45'h17fc00000878;
      expv[12] = 45'h07fc00000870;
      expv[13] = 45'h17fc00000878;
      expv[14] = 45'h07fc00000068;
      expv[15] = 45'h07fc00000840;
      expv[16] = 45'h17fc0000006e;
      expv[17] = 45'h170a66b6d0e0;
      expv[18] = 45'h07fc00000856;
      expv[19] = 45'h07fc00000876;
      expv[20] = 45'h17fc00000840;
      expv[21] = 45'h14db4f1a20d8;
      expv[22] = 45'h15665312f0ce;
      expv[23] = 45'h17fc00000858;
      expv[24] = 45'h17fc00000850;
      expv[25] = 45'h17fc00000878;
      expv[26] = 45'h17fc00000848;
      expv[27] = 45'h07fc00000066;
      expv[28] = 45'h07fc00000866;
      expv[29] = 45'h17fc00000070;
      expv[30] = 45'h17fc00000870;
      expv[31] = 45'h17fc00000856;
      expv[32] = 45'h07fc00000850;
      expv[33] = 45'h17fc00000846;
      expv[34] = 45'h17fc00000066;
      expv[35] = 45'h07fc00000076;
      expv[36] = 45'h07fc00000866;
      expv[37] = 45'h17fc00000856;
      expv[38] = 45'h17fc0000087e;
      expv[39] = 45'h07fc0000084e;
      expv[40] = 45'h07f8000002e0;
      expv[41] = 45'h17fc00000856;
      expv[42] = 45'h17fc0000086e;
      expv[43] = 45'h1e771b7210d0;
      expv[44] = 45'h07fc00000876;
      expv[45] = 45'h17fc0000087e;
      expv[46] = 45'h182c4d8ef0e6;
      expv[47] = 45'h17fc00000066;
      expv[48] = 45'h07fc00000868;
      expv[49] = 45'h07fc00000056;
      expv[50] = 45'h17fc0000087e;
      expv[51] = 45'h17fc00000848;
      expv[52] = 45'h17fc00000868;
      expv[53] = 45'h17fc00000876;
      expv[54] = 45'h17fc00000846;
      expv[55] = 45'h17fc00000856;
      expv[56] = 45'h17fc0000087e;
      expv[57] = 45'h07fc00000846;
      expv[58] = 45'h07fc0000006e;
      expv[59] = 45'h07fc00000070;
      expv[60] = 45'h07fc0000007e;
      expv[61] = 45'h0a6d5eea50d0;
      expv[62] = 45'h07fc00000068;
      expv[63] = 45'h17fc00000850;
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
