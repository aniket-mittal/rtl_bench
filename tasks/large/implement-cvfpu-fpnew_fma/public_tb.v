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

  fpnew_fma_90763 dut (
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
    stim[0] = 115'h11f96b4305d1b574afa836e839b86;
    stim[1] = 115'h31956bc3e8bdf6b6ac5988b353798;
    stim[2] = 115'h40f69c5c30201db6074bd46e00463;
    stim[3] = 115'h683408a1007cb74cc8a92ca3f98c7;
    stim[4] = 115'h6e55a241f54dfac981cb6e6dfa5b2;
    stim[5] = 115'h58df1d2bfe9afc17e2894d68a6bfa;
    stim[6] = 115'h418ba48bf4e547d8e7ea4242a72bb;
    stim[7] = 115'h630ddbcc5e8fb54bd87ac7a240a64;
    stim[8] = 115'h6a437c665a55e0d2db854dc7298aa;
    stim[9] = 115'h71bed5449a1a62fd17b0c96f8abd2;
    stim[10] = 115'h7344dce80abefc2534c1213fafa23;
    stim[11] = 115'h76d213be20e33934e77aaae03f3a8;
    stim[12] = 115'h5c93272229ce1cb47a35495abef9f;
    stim[13] = 115'h7594551ba1db7e0f4835e1576b525;
    stim[14] = 115'h71bfcc2e4e9ab28ce43106e07a3fa;
    stim[15] = 115'h5fb8580acb0836e563594acf53ade;
    stim[16] = 115'h517bfe0a1d5a37bb8aad37dea5604;
    stim[17] = 115'h62556efcb144b7d21c5612dc25da5;
    stim[18] = 115'h7258c7a030463669146fdcc067363;
    stim[19] = 115'h68b475bf60964bccdc7cfd88ee506;
    stim[20] = 115'h416ec0a98ef3e759406cdbad3a75b;
    stim[21] = 115'h7e9e0d95d8d466e92c6b371a7045f;
    stim[22] = 115'h4828557a2459f484475b7239aaa41;
    stim[23] = 115'h72012dfbc04f070ad9e4bd006cca9;
    stim[24] = 115'h6469487fd46ad05618569e9a1befa;
    stim[25] = 115'h4b5f0471529579e131cd19a3ac3b0;
    stim[26] = 115'h76065e664148683ae4544e86cc0fb;
    stim[27] = 115'h52a6940f2740a72e27e21695093d3;
    stim[28] = 115'h76d2c96bffc46a187ae0479ad046e;
    stim[29] = 115'h756ebd0d57e7a00f02f15b4317e94;
    stim[30] = 115'h4e5fa816378ffc0e870046c649f66;
    stim[31] = 115'h665dd4ada813afbc3796f9397ae8b;
    stim[32] = 115'h59d21c3c4441f5bbebdad24667dd7;
    stim[33] = 115'h705405a8d3a346e62a5696c9e8bae;
    stim[34] = 115'h6799d399066a338009f2188ee1025;
    stim[35] = 115'h53a963c21e8dc692029b996a56bdf;
    stim[36] = 115'h6d8c2057113bb7c5d4d122834ed31;
    stim[37] = 115'h7119f1ae4b50273919835d6106d72;
    stim[38] = 115'h458f6158f72f9e8e684b95d74a1fc;
    stim[39] = 115'h6a7cf52df98299b8cbe6756b89c7b;
    stim[40] = 115'h523f7696fb4cd1d0b2b1bffa3af52;
    stim[41] = 115'h6fb22b4ac6ae5ce06e6a9731e068e;
    stim[42] = 115'h7cdd5f3165faaa85251cee773a9e3;
    stim[43] = 115'h65b8accab201e14a45e347ef7d95c;
    stim[44] = 115'h64212dc0ec36b6a0968cb4f19b03d;
    stim[45] = 115'h5384a3bace10e432018ac330be4ce;
    stim[46] = 115'h6fa9f6e93068809f6ba7c6bf5f9b4;
    stim[47] = 115'h6ae1e0f06bb0fe0f29e2f4617623d;
    stim[48] = 115'h4d3aa7a048d54a696244ccf8bfe23;
    stim[49] = 115'h52736b56041601abe49ad5572c4cc;
    stim[50] = 115'h4714c3b8486ae21ca3b4fc467d813;
    stim[51] = 115'h5ed2040533aa01767972a4db2be23;
    stim[52] = 115'h4d5b7d1eb30bd7f9a040e9c5409fa;
    stim[53] = 115'h6648efbe7ccb8baece8daa4bad802;
    stim[54] = 115'h75599b9cd1169f79422ec002e6622;
    stim[55] = 115'h54ff12235edc0abd7769351b29caf;
    stim[56] = 115'h5598dbecd9ef13479c4eeef1ad4ab;
    stim[57] = 115'h4b71cb77a5a83f603e243ea4cb37d;
    stim[58] = 115'h5930a66941f7c82976b8b3ae11fca;
    stim[59] = 115'h59ddc753a1d20f124f2a1c76226aa;
    stim[60] = 115'h7fe61b823bfe301c0ed138eb29cc8;
    stim[61] = 115'h51f4c4e9564c0b8c69f788cf893d3;
    stim[62] = 115'h57e2a2525953387e1f7df4e2485a5;
    stim[63] = 115'h4adbb5a5f960ce3fb5309322e5687;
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
      expv[0] = 45'h17fc00000840;
      expv[1] = 45'h07fc0000084e;
      expv[2] = 45'h17fc00000870;
      expv[3] = 45'h17fc00000860;
      expv[4] = 45'h17fc00000858;
      expv[5] = 45'h17fc0000087e;
      expv[6] = 45'h17fc0000005e;
      expv[7] = 45'h07fc00000870;
      expv[8] = 45'h17fc00000856;
      expv[9] = 45'h17fc00000868;
      expv[10] = 45'h17fc00000850;
      expv[11] = 45'h0000000011d6;
      expv[12] = 45'h1f24c9c890ce;
      expv[13] = 45'h07fc00000850;
      expv[14] = 45'h18bb3dc090fe;
      expv[15] = 45'h17fc0000086e;
      expv[16] = 45'h07fc00000840;
      expv[17] = 45'h07fc00000850;
      expv[18] = 45'h17fc00000070;
      expv[19] = 45'h17fc00000840;
      expv[20] = 45'h17fc0000086e;
      expv[21] = 45'h17fc0000086e;
      expv[22] = 45'h07fc00000860;
      expv[23] = 45'h07fc00000856;
      expv[24] = 45'h17fc0000087e;
      expv[25] = 45'h07fc00000058;
      expv[26] = 45'h17fc0000007e;
      expv[27] = 45'h17fc00000068;
      expv[28] = 45'h17fc00000876;
      expv[29] = 45'h07fc00000848;
      expv[30] = 45'h17fc00000070;
      expv[31] = 45'h17fc00000846;
      expv[32] = 45'h17fc00000868;
      expv[33] = 45'h17fc00000856;
      expv[34] = 45'h07fc00000050;
      expv[35] = 45'h17fc0000086e;
      expv[36] = 45'h07fc00000858;
      expv[37] = 45'h17fc00000878;
      expv[38] = 45'h07fc0000007e;
      expv[39] = 45'h17fc0000087e;
      expv[40] = 45'h1ed3347420e8;
      expv[41] = 45'h17fc00000846;
      expv[42] = 45'h17fc00000870;
      expv[43] = 45'h07fc0000086e;
      expv[44] = 45'h07fc0000005e;
      expv[45] = 45'h17fc00000866;
      expv[46] = 45'h07fc00000858;
      expv[47] = 45'h0aec6164c0de;
      expv[48] = 45'h17fc00000850;
      expv[49] = 45'h07fc00000866;
      expv[50] = 45'h17fc00000848;
      expv[51] = 45'h17fc00000850;
      expv[52] = 45'h17fc0000087e;
      expv[53] = 45'h17fc00000840;
      expv[54] = 45'h17fc00000850;
      expv[55] = 45'h17fc00000856;
      expv[56] = 45'h17fc00000856;
      expv[57] = 45'h07fc0000007e;
      expv[58] = 45'h17fc00000066;
      expv[59] = 45'h17fc00000856;
      expv[60] = 45'h07fc00000866;
      expv[61] = 45'h17fc00000068;
      expv[62] = 45'h07fc00000850;
      expv[63] = 45'h17fc00000840;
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
