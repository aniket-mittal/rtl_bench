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
    stim[0] = 115'h0efcf2c626350d80606d6ff853e20;
    stim[1] = 115'h1ddd313d8f9c48c6def078b45525f;
    stim[2] = 115'h4240eb952200c81aedf293d32d714;
    stim[3] = 115'h7fcd0b5a82cbc24cc31d561a330cd;
    stim[4] = 115'h4cd670e409977a282068228dac5da;
    stim[5] = 115'h413afb8733a7f8713bb513b0631f4;
    stim[6] = 115'h5a663528a3329d9c457c5348adace;
    stim[7] = 115'h44b2b0c1ee4c990446ecf3b2b9f52;
    stim[8] = 115'h4d313ca80dec72d0c9b77e458c80b;
    stim[9] = 115'h604ad84eb8fc6c8e0ea041fa1b6ef;
    stim[10] = 115'h40797459b15bfb7bfd71d6df5f3df;
    stim[11] = 115'h4617e87319fd61b47555460fd315c;
    stim[12] = 115'h6063499cec40df38b9e58dcd78e64;
    stim[13] = 115'h03560e57cf97a8e9a6e9bdd93fb3f;
    stim[14] = 115'h748b1157a3ffe91a1bbcdb28e8ddd;
    stim[15] = 115'h428810766b4cd56e51eeb15f689f2;
    stim[16] = 115'h4fc6b87a289b51973d0ba69de8b12;
    stim[17] = 115'h45c23447a3e32072d37d5df507df1;
    stim[18] = 115'h718bf9f90ed643acf7533ffac2954;
    stim[19] = 115'h46934ec4f144b35165b7f92ffecda;
    stim[20] = 115'h69bebc0eb174bf50d8e566c506dcb;
    stim[21] = 115'h493f128b92e4789d5aa627295fc18;
    stim[22] = 115'h4975a2ee69d11239c2f92d7f186ef;
    stim[23] = 115'h66a3a8993d31d7fdc436e66b52fa1;
    stim[24] = 115'h63e02bd9b6d75a2b9bbd256d96555;
    stim[25] = 115'h6383968ee97fb391fd5fcab0000fd;
    stim[26] = 115'h64d4947310719cf7b9082da1b704c;
    stim[27] = 115'h1f5464d96993cb3c061036810c92f;
    stim[28] = 115'h537d5446f924b615949aa94538873;
    stim[29] = 115'h6ec4f3677797d2236f6215fcfa3c2;
    stim[30] = 115'h6559d3f2bf31759ede194700edf19;
    stim[31] = 115'h7c1726f4c96affb18fe94da68d1a6;
    stim[32] = 115'h518c393c5bc8f328f1854a20474e3;
    stim[33] = 115'h70c239e3d76ccff5ef791acd9b620;
    stim[34] = 115'h5ea2b457d932427dd2360dfe35300;
    stim[35] = 115'h4aa37211b7be9304c3fca03acb930;
    stim[36] = 115'h52fb52aebd73038a5b0bbaa2a9624;
    stim[37] = 115'h7595b0fc9fcda532a9a86beabb336;
    stim[38] = 115'h5588e4523dedbd0b879b81285d734;
    stim[39] = 115'h5454600b33cd19f4baba6d38e1091;
    stim[40] = 115'h5243ca9440597387c8438dafa3e7c;
    stim[41] = 115'h61cd89010c4c5bd4c27ddc2b3d137;
    stim[42] = 115'h75369a171780c51d786c47674dd3b;
    stim[43] = 115'h6548e91430e36cc47e82ebd942dbd;
    stim[44] = 115'h7ce6ab25b5c4047bb4f20c9bff9bc;
    stim[45] = 115'h6039a5f3cbc0206fa328fbffc6608;
    stim[46] = 115'h7af628b92aeb94fac20d4665ee60d;
    stim[47] = 115'h5fa23eea6b3552bf48561963f07a1;
    stim[48] = 115'h5dc7e3a9d87dbc09fc5268ba48cfb;
    stim[49] = 115'h7fe6ae63677b8b499be47b82dc341;
    stim[50] = 115'h17118d71d991e111f41937084b3db;
    stim[51] = 115'h6c07d45909c9e006875fba8ae8d4a;
    stim[52] = 115'h52d840af64fd10b90706a7a0e9900;
    stim[53] = 115'h6b604ee05dbd0bcee34eb7471d765;
    stim[54] = 115'h4ffea57fb099453032ede3a34e2d2;
    stim[55] = 115'h6cafc5a77b0d3d5326430f94b2e1e;
    stim[56] = 115'h713893436bf5a6d25fe417761b70f;
    stim[57] = 115'h48e931fccdbcbcf7f882d7d905559;
    stim[58] = 115'h46eb27eecdb86d0c3aa5d57469675;
    stim[59] = 115'h5f01fac84fc29ff15fce8b8d51558;
    stim[60] = 115'h6bf2b5d86ced92a8ba0f82dba8c46;
    stim[61] = 115'h6f2ba90d44390c128160ac055bd85;
    stim[62] = 115'h7ead9829fdf9e8fb720c94449b95f;
    stim[63] = 115'h74fd53ab9dd086d445f073723c5aa;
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
      expv[0] = 45'h07fc00000850;
      expv[1] = 45'h17fc0000006e;
      expv[2] = 45'h07fc00000848;
      expv[3] = 45'h07fc00000066;
      expv[4] = 45'h17fc0000086e;
      expv[5] = 45'h07fc00000078;
      expv[6] = 45'h17fc00000866;
      expv[7] = 45'h1b93264100e8;
      expv[8] = 45'h17fc00000846;
      expv[9] = 45'h17fc00000876;
      expv[10] = 45'h17bbad7b40ee;
      expv[11] = 45'h07fc0000006e;
      expv[12] = 45'h07fc00000870;
      expv[13] = 45'h17fc0000085e;
      expv[14] = 45'h07fc0000086e;
      expv[15] = 45'h17fc00000878;
      expv[16] = 45'h17fc00000848;
      expv[17] = 45'h07fc00000878;
      expv[18] = 45'h07fc00000868;
      expv[19] = 45'h17fc0000086e;
      expv[20] = 45'h17fc00000866;
      expv[21] = 45'h07fc0000084e;
      expv[22] = 45'h17fc00000876;
      expv[23] = 45'h07fc00000050;
      expv[24] = 45'h07fc00000868;
      expv[25] = 45'h07fc0000007e;
      expv[26] = 45'h07fc00000066;
      expv[27] = 45'h17fc00000856;
      expv[28] = 45'h17fc00000878;
      expv[29] = 45'h15c6dd6810e0;
      expv[30] = 45'h07fc0000004e;
      expv[31] = 45'h17fc00000050;
      expv[32] = 45'h17fc00000870;
      expv[33] = 45'h07fc00000850;
      expv[34] = 45'h07fc00000040;
      expv[35] = 45'h07fc00000858;
      expv[36] = 45'h07fc00000850;
      expv[37] = 45'h1e666a1b70d8;
      expv[38] = 45'h07fc00000858;
      expv[39] = 45'h07fc00000048;
      expv[40] = 45'h07fc0000087e;
      expv[41] = 45'h1873624050d8;
      expv[42] = 45'h17fc0000085e;
      expv[43] = 45'h07fc0000085e;
      expv[44] = 45'h07fc0000085e;
      expv[45] = 45'h07fc00000846;
      expv[46] = 45'h07fc00000846;
      expv[47] = 45'h07fc00000850;
      expv[48] = 45'h17fc0000087e;
      expv[49] = 45'h0ce07c50b0e0;
      expv[50] = 45'h17fc0000006e;
      expv[51] = 45'h17fc00000866;
      expv[52] = 45'h07fc00000840;
      expv[53] = 45'h07fc00000870;
      expv[54] = 45'h17fc00000068;
      expv[55] = 45'h17fc0000084e;
      expv[56] = 45'h17fc00000846;
      expv[57] = 45'h07fc0000086e;
      expv[58] = 45'h07fc00000878;
      expv[59] = 45'h07fc0000086e;
      expv[60] = 45'h17fc00000860;
      expv[61] = 45'h07fc00000840;
      expv[62] = 45'h17fc0000086e;
      expv[63] = 45'h17fc00000856;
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
