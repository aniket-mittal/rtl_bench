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
    stim[0] = 115'h185204738fe45676ac8f4cb794c10;
    stim[1] = 115'h1da797e6946bb46e3b74fbb3c08ef;
    stim[2] = 115'h7066f7b110b2a813780a263cff03d;
    stim[3] = 115'h76d149ce3c4a1e35e6abee95cb8f1;
    stim[4] = 115'h6f152b7fa51d410f84ac263b3b7e8;
    stim[5] = 115'h43d70c402dc1dbb9fcf8549b8c83d;
    stim[6] = 115'h5188946506f7667d81b8465f36fd6;
    stim[7] = 115'h7136d90c2f24d4e9b4e25c46ebeb5;
    stim[8] = 115'h5387f33800979be4c6df9e2164c27;
    stim[9] = 115'h68d006518ea1dab383c31249ab6a6;
    stim[10] = 115'h57c629d110a19953beb850ea1c531;
    stim[11] = 115'h5c8287bd3e7e5c3de1373a4774013;
    stim[12] = 115'h65def8c7c479318809e0ed10e06c1;
    stim[13] = 115'h415d3100bc1128bb5f0356d69287e;
    stim[14] = 115'h58705283ebd288bc4a8250caf6898;
    stim[15] = 115'h6a167224a90fec9d2bda4cd91a70a;
    stim[16] = 115'h7421fad0195c283ffeafb38317e96;
    stim[17] = 115'h79b1e7c4d1334720a5c8d4f1e9112;
    stim[18] = 115'h68144bd93ee0aeefc472644054aa9;
    stim[19] = 115'h69fe8158bfe3ffdbc89e536026a4d;
    stim[20] = 115'h7804006196dcd0c4bbf8125ea31cf;
    stim[21] = 115'h5cb389a07b3b8cc14b601c677203e;
    stim[22] = 115'h404796b21fcfd32881ccfabbbfe6e;
    stim[23] = 115'h618aefff376fb0584d5fa72c94bfb;
    stim[24] = 115'h53345b1cbfcc3bec2288d0cb6198a;
    stim[25] = 115'h5fd8ab88d9d62eb51880ac6ec5421;
    stim[26] = 115'h7e243c92b9f5671bd44883db8ec96;
    stim[27] = 115'h7ba9b232a269f2bd55990226bd14c;
    stim[28] = 115'h4bba50335376475b1e6d8b0624d81;
    stim[29] = 115'h7fa37cedcfe0533ff08ca67d8ab6f;
    stim[30] = 115'h49cae530ddd26c50db928f7050a37;
    stim[31] = 115'h4d45b7db644361cfd3e883c52d3f5;
    stim[32] = 115'h6123aaeff50ecae541535b0a60d44;
    stim[33] = 115'h61ed3537dd17c0c012e4caf092799;
    stim[34] = 115'h405ba3748b396df87a154ca1dda9a;
    stim[35] = 115'h5c3e3bc3a6fb379dee2a0a4ec99d1;
    stim[36] = 115'h537ec99c456a33fcd3c8be83482bf;
    stim[37] = 115'h49ab70cea944f8012b35f061646b1;
    stim[38] = 115'h1fa44a6457682698c59b07e088f94;
    stim[39] = 115'h516ca8d160b17d7544306846448e2;
    stim[40] = 115'h66314fa703a869bcb5647148ce388;
    stim[41] = 115'h68ccebab5de6786015c7f6894cf18;
    stim[42] = 115'h41b25e50e7be934a4bcad99501d03;
    stim[43] = 115'h5da909dfa393a60320aac576096f7;
    stim[44] = 115'h737b07355a96921358d292db580b4;
    stim[45] = 115'h646816814484c556c0ce2e7469ee6;
    stim[46] = 115'h5c253dee9bd961d639e7ce61f345a;
    stim[47] = 115'h6d90c0a1ef5428315f1d6b04bb81b;
    stim[48] = 115'h4f552d78bcff1e4849e49a54b89bc;
    stim[49] = 115'h42ddbc4d23883822d519aa052ba2e;
    stim[50] = 115'h5ce22e87525d3208c44723b518ada;
    stim[51] = 115'h61db95c6a3a3d39fbd4f8e4f812cf;
    stim[52] = 115'h604d84501b8fd3af0b1696e48305b;
    stim[53] = 115'h41c4842628413584b906d546ec548;
    stim[54] = 115'h4bdbcf40acd38fbbf2a6ee16e45ca;
    stim[55] = 115'h5d2c690e80abfdca83601460544fd;
    stim[56] = 115'h442b1a83891825c2bf282c41b1e21;
    stim[57] = 115'h4062c2e7cf72171804e47ccf433af;
    stim[58] = 115'h53341b93ef5af46b7acf831816431;
    stim[59] = 115'h492d34155064229d0f0305df884af;
    stim[60] = 115'h45c1f12354cdd2bf5c017a54a4a91;
    stim[61] = 115'h5c1d7e1a66c09e2013af95389ea30;
    stim[62] = 115'h4782e2fe81fc7f9e830087a0b12cd;
    stim[63] = 115'h50f8c14354d41262caba36cae9ebb;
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
      expv[0] = 45'h07fc00000848;
      expv[1] = 45'h17fc00000876;
      expv[2] = 45'h0e38572430de;
      expv[3] = 45'h07fc00000878;
      expv[4] = 45'h07fc00000876;
      expv[5] = 45'h07fc0000085e;
      expv[6] = 45'h1c62251940e8;
      expv[7] = 45'h07fc00000858;
      expv[8] = 45'h17fc00000850;
      expv[9] = 45'h17fc00000850;
      expv[10] = 45'h07fc00000858;
      expv[11] = 45'h17fc00000048;
      expv[12] = 45'h07fc00000860;
      expv[13] = 45'h17fc0000087e;
      expv[14] = 45'h07fc0000084e;
      expv[15] = 45'h17fc00000846;
      expv[16] = 45'h17fc00000848;
      expv[17] = 45'h17fc00000048;
      expv[18] = 45'h07fc00000856;
      expv[19] = 45'h07fc00000866;
      expv[20] = 45'h17fc00000066;
      expv[21] = 45'h17fc0000005e;
      expv[22] = 45'h17fc00000876;
      expv[23] = 45'h17fc0000087e;
      expv[24] = 45'h17fc00000846;
      expv[25] = 45'h07fc00000850;
      expv[26] = 45'h17fc00000848;
      expv[27] = 45'h0eea6c8c90e6;
      expv[28] = 45'h07fc00000840;
      expv[29] = 45'h17fc00000876;
      expv[30] = 45'h17fc00000858;
      expv[31] = 45'h07fc00000078;
      expv[32] = 45'h07fc00000860;
      expv[33] = 45'h07fc0000084e;
      expv[34] = 45'h17fc0000084e;
      expv[35] = 45'h07fc00000868;
      expv[36] = 45'h17fc0000005e;
      expv[37] = 45'h07fc00000858;
      expv[38] = 45'h07fc00000048;
      expv[39] = 45'h17fc00000870;
      expv[40] = 45'h07fc00000046;
      expv[41] = 45'h07fc0000004e;
      expv[42] = 45'h17fc00000840;
      expv[43] = 45'h17fc00000878;
      expv[44] = 45'h07fc00000058;
      expv[45] = 45'h17fc00000870;
      expv[46] = 45'h17fc0000086e;
      expv[47] = 45'h17fc0000084e;
      expv[48] = 45'h07fc0000085e;
      expv[49] = 45'h17fc00000856;
      expv[50] = 45'h17fc0000086e;
      expv[51] = 45'h17fc00000066;
      expv[52] = 45'h17fc0000006e;
      expv[53] = 45'h07fc00000866;
      expv[54] = 45'h17fc00000866;
      expv[55] = 45'h07fc0000087e;
      expv[56] = 45'h07fc00000850;
      expv[57] = 45'h17fc00000056;
      expv[58] = 45'h07fc00000858;
      expv[59] = 45'h17fc00000856;
      expv[60] = 45'h07fc00000848;
      expv[61] = 45'h07fc00000858;
      expv[62] = 45'h09e0b8bf90e6;
      expv[63] = 45'h17fc0000085e;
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
