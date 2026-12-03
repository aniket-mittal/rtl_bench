// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 210;
  localparam OW = 169;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_multdiv_fast dut (
    .clk_i(clk),
    .rst_ni(in_vec[209:209]),
    .mult_en_i(in_vec[208:208]),
    .div_en_i(in_vec[207:207]),
    .mult_sel_i(in_vec[206:206]),
    .div_sel_i(in_vec[205:205]),
    .operator_i(in_vec[204:203]),
    .signed_mode_i(in_vec[202:201]),
    .op_a_i(in_vec[200:169]),
    .op_b_i(in_vec[168:137]),
    .alu_adder_ext_i(in_vec[136:103]),
    .alu_adder_i(in_vec[102:71]),
    .equal_to_zero_i(in_vec[70:70]),
    .data_ind_timing_i(in_vec[69:69]),
    .imd_val_q_i(in_vec[68:1]),
    .multdiv_ready_id_i(in_vec[0:0]),
    .alu_operand_a_o(out_vec[168:136]),
    .alu_operand_b_o(out_vec[135:103]),
    .imd_val_d_o(out_vec[102:35]),
    .imd_val_we_o(out_vec[34:33]),
    .multdiv_result_o(out_vec[32:1]),
    .valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 210'h1fdf1418b79e1bf63a5808bedbd08a48a90acbf25faf8c69325dc;
    stim[1] = 210'h1772fecfb85d5e2e04b72033368271c628d978f9fbfa754b72995;
    stim[2] = 210'h2c83db3c1177a1bc8e93f823889538a4e55a381878f15d35aab2a;
    stim[3] = 210'h25b00d08273198124638d4fc412aebed6036d58116b1ae78c0dca;
    stim[4] = 210'h2517d9df88105d548be92b92260121a1ce4b0c44d0e42bd16c40e;
    stim[5] = 210'h32529a4e5514b1000dead719f4bb2d32fa708a63d40ecd1bcfe78;
    stim[6] = 210'h3694e54e7875334ff1a2da73881f05041e65593d944de26d2c422;
    stim[7] = 210'h2463fd951493d724c5059848a9086da2c6a4f0f29a2247e4a0c62;
    stim[8] = 210'h3d0f63bf4e63d85e606e9c0ad25d20211fd9be2316817484d0359;
    stim[9] = 210'h2f848171aec758ed07c357fc8bcf25888887f3d0e15f8a9112511;
    stim[10] = 210'h309c475277a1b5534fa6e69ec860c2fba93117197fac9277d5134;
    stim[11] = 210'h21c4719b67fef6ab9c34717fd9b3696a8cf8009bb47e98c1c6950;
    stim[12] = 210'h3d2593a389b1114eaca47a5ee5216a2e473ba327154ca0907d069;
    stim[13] = 210'h326565b014febcc96a2f8e58d439625748a1b85d1e04772037d38;
    stim[14] = 210'h2c4fa92502e0e9461002e57b359543656d904fb43325cf11113e1;
    stim[15] = 210'h25081fb01aa34b0eb9318b417a753f05687c722384b4374f40b70;
    stim[16] = 210'h2d79a7ef631f81ca157c01cc71abaeb25984457e9baebd6469566;
    stim[17] = 210'h2393f79573e13bbbb1f65677fbe3a7b87d27f509a37653269b2c0;
    stim[18] = 210'h10a4cf2590594b40e7b3eb112f7c79a7b2cf9813e8ebac3f11dbe;
    stim[19] = 210'h3311066f064da704c3c93870433b870fc95fa12848c191d8e6391;
    stim[20] = 210'h340ee53ad3d12c8c605b5b2e39a62ae05197a4df0794880da3654;
    stim[21] = 210'h3f1ef54500d15fc3323f87374fb6f83fa8ece331bee96037c4d1f;
    stim[22] = 210'h24dc799b3c06a0160c2c2386b9d743b4ae888f372ccf0f9b6b8b5;
    stim[23] = 210'h298c97f0a6a9c64dcfa415b2fb64f4d3af1932e31b6e66d554655;
    stim[24] = 210'h36585aaa041e2c42b65128d3c0e740af7ee5a31202963b931bbb2;
    stim[25] = 210'h2d722e63017e056d5196c9e7bc88a9429bcf82104a4681490504b;
    stim[26] = 210'h2318fed8ba49c311f938bc6520314846d77d3dbc925b0ea0e1b95;
    stim[27] = 210'h1360b098a601ba3c9ef9b06e529efe00b95b841c099de279cb771;
    stim[28] = 210'h2d69cec0883fccc05fcb7ea5fd94b52d3cb37a7d391b9b5251c04;
    stim[29] = 210'h00722ad64f13e979b5a0fb879538919cc62232fa8bdde3a44e93d;
    stim[30] = 210'h273df749628ae49c2f249f41e1f30180f0a1220398805bdc8c59f;
    stim[31] = 210'h32b7d56070ffe7921e8e2149717e1f6b736a62c8a89c234edfd48;
    stim[32] = 210'h23fe8a726460b904d7a2eaf8204be5366fc2b641650da605d20bf;
    stim[33] = 210'h353f3350a2ff3724a425dd440cb746baf54832615b2c3d161c356;
    stim[34] = 210'h3252013ee52fbd0114d965966f773a89db712687f94dbfc6048b7;
    stim[35] = 210'h3d373a2a1651f4bcc2194afdf659680fccffa1904cc959aa2bff8;
    stim[36] = 210'h34224eaa3a510430bd6d6d8a38f80dcf37c4dc60d8e09255ba63a;
    stim[37] = 210'h25f172f109005a5eaf0248134be23c776179955ee2c5bcf008874;
    stim[38] = 210'h28ca32aaf619c6026bc55ba37eaa906d3ccd9dbe5348c16c47aad;
    stim[39] = 210'h2e31925c0aa604c574624acce660464e2a7cb690ec063e1b7fb61;
    stim[40] = 210'h396423b03eb36940f244ad0932b32d89836dfe78ea66f793ec64f;
    stim[41] = 210'h301a86fcd1f3c21f8ff83242c5a5b039a8acfcc4ee501744040a3;
    stim[42] = 210'h30ca7d9583849175baeaf016cdc8009030943ba7ce039678cde1c;
    stim[43] = 210'h348352ef88d6242de896626db5cc0b5bb879b58adee03061b52e5;
    stim[44] = 210'h3bdf6f312f77bdb77ac9c8091bbda2d46d04430966d85df9741ec;
    stim[45] = 210'h2e4bcad0103f572b8dee226ae95ccfb6c874cc45f182eda9fb59e;
    stim[46] = 210'h2b5bf470bfd459e78353836996f919c41be87af80abe36eea4a46;
    stim[47] = 210'h3130a1874cf81e6350855ffa318498778884b93d501a50cb7f7b2;
    stim[48] = 210'h301da162ca7597b7e35bef9712668077c8699698b2c5a54891d14;
    stim[49] = 210'h2a9ef61a4855fb5fbd98a79d1ab238afff795d9424f4951651983;
    stim[50] = 210'h3db9ce096162c07933c664b3892360a1cba410fe4eaa0c9351c70;
    stim[51] = 210'h2ccd84dcc40388db492e516fb1549b9363298b617a85a7d842c71;
    stim[52] = 210'h37e9abd48bd051f95f46094ca165e64ecf19b1254e9b1c17d4212;
    stim[53] = 210'h25d60748c9d981d712e48f2043a12c1b4e0535c7953b4998eaa85;
    stim[54] = 210'h3fe7e355428081c4949bf2a17a6c98081101e3e12e40211fbe8ba;
    stim[55] = 210'h2f7b42d0c4c8e03047e294249ab3cdb04b155b0ae049e146079f4;
    stim[56] = 210'h335217cfb53eb592ea88fbcf0badcfd41c1569e41b59341e73b3c;
    stim[57] = 210'h38ec55f898c3dd7025dd15f370293ef9a8b508580fa74ed977c0d;
    stim[58] = 210'h3f10d01cf33b18e496016d4636de2a3e25f08f62bf9c31c40da6a;
    stim[59] = 210'h3002edc9cea0608bc1ef890ddaccb9c379db616eb41f0710eec23;
    stim[60] = 210'h31d755cd6f5ede9efb74d0a17fed3cec17527a39a658ccf55bb5f;
    stim[61] = 210'h3fa3cd5d02c430549af0ee891c7fa88d17459fa8d378e14f8fc9d;
    stim[62] = 210'h26cde4fb97493483423bde33ec89afbde3baddf63158b64e9e15c;
    stim[63] = 210'h2e556a5e1015585c1dbb0ef6e989463d495d9ec7f32866b4485c0;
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
      expv[0] = 169'h0000000010f204e2d9f1418b7831a4c97772fc97ebe;
      expv[1] = 169'h000000001150e8fdaffffffffe552dca653e3e7efe8;
      expv[2] = 169'h00000000142f21b8b990c315f874d6aacaf90c315f8;
      expv[3] = 169'h0000000017f97bec684a7dfbd239e3037284a7dfbd2;
      expv[4] = 169'h000000001413103bf943ed37802f45b103943ed3780;
      expv[5] = 169'h0000000016b2d8d57a298f503a346f3f9e2298f503a;
      expv[6] = 169'h00000000158d58c3cd64f6513609b4b108b64f65136;
      expv[7] = 169'h000000001e013575b9cd8a68881f9283189cd8a6889;
      expv[8] = 169'h00000000184e2058cfe2484ab2521340d67e2484ab2;
      expv[9] = 169'h000000001c53897c18000000001d63b41f7cf43857f;
      expv[10] = 169'h05c65feb36c4157658182ab56c49df544d0182ab56d;
      expv[11] = 169'h0026ed1fb39f1cb57ffdb26e6663071a541fdb26e67;
      expv[12] = 169'h08c9c5533fb7c17cb82f9575e00241f41a62f9575e1;
      expv[13] = 169'h0e174781146fe41639c2e8f0225c80df4e2e1747810;
      expv[14] = 169'h13ed0cc978777760f9ae1ccc963c4444f87ae1ccc96;
      expv[15] = 169'h1c88e12d14585fa4781a859efe5d3d02dc01a859efe;
      expv[16] = 169'h115fa6ebb14dcb54cffc35cc9a7591a559ffc35cc9a;
      expv[17] = 169'h1d4268dd966cb269f9959dfefa4c9a6cb01d4268dd8;
      expv[18] = 169'h00000000135a5f8c28028451f430fc476fa028451f4;
      expv[19] = 169'h00000000192c7d9e1ffffffffe476398e4284a12306;
      expv[20] = 169'h000000001769b9cfd95aec1e5220368d9535aec1e52;
      expv[21] = 169'h0000000017501e66effffffffe00df1347f8cc6fba4;
      expv[22] = 169'h000000001caff4f9e85e54b4dc3e6dae2d05e54b4dd;
      expv[23] = 169'h000000001b1cd918283d908a281b55519563d908a29;
      expv[24] = 169'h0000000010e9dea4d985aaa0406e4c6eec88c480a59;
      expv[25] = 169'h0000000010fd4957380daa84e205241412e0daa84e3;
      expv[26] = 169'h00000000138093a2dcf6f2496c3a8386e50f6f2496d;
      expv[27] = 169'h000000001f22e1b08ffffffffe09e72ddc210702676;
      expv[28] = 169'h0000000010199fd018001974fc6d4947016001974fc;
      expv[29] = 169'h00000000160b4325291ec566300e913a4f11ec56630;
      expv[30] = 169'h000000001a8db1e86ffffffffe6f7231678880e6200;
      expv[31] = 169'h00000000100c36f0b97d56070e0d3b7f5238b22a270;
      expv[32] = 169'h000000001fa37d9429e8a726461817482f8d9059436;
      expv[33] = 169'h0000000010646dade903a7e2c2745870d5b03a7e2c2;
      expv[34] = 169'h0000000018217f75992013ee527f18122da9a1fe537;
      expv[35] = 169'h000000001705a19ef89109ee4066a8affe69109ee40;
      expv[36] = 169'h000000001ed8aae2d9a9a763824956e98eba9a76382;
      expv[37] = 169'h000000001746877b7d763d6ea673c0221d1763d6ea6;
      expv[38] = 169'h000000001ae6aa84fe8351548e05b11eab68351548e;
      expv[39] = 169'h000000001cfd9d45c800000000181315d1eda43b019;
      expv[40] = 169'h1f9e3a99b43609cd8ffbd904ae5e4fb193ffbd904ae;
      expv[41] = 169'h1f313b94145dfdfae906125df25d101028b06125df3;
      expv[42] = 169'h0ee9f380f4c3990f18e9beef0859e337872e9beef08;
      expv[43] = 169'h0d62b7b817cf2568d8abf9ac364186d4b92abf9ac36;
      expv[44] = 169'h10c259b6110345f09a184b36c077e5d07b70c259b60;
      expv[45] = 169'h13117c60b92b02530b889aba5636a7ed67f3117c60b;
      expv[46] = 169'h1ebe02af9488adadc8e0da65bc5bba9291febe02af9;
      expv[47] = 169'h0e4f5406979a40426f46ab79bc432dfdec946ab79bd;
      expv[48] = 169'h05a62cb17d5bb717593feb24a01522474513feb24a1;
      expv[49] = 169'h1765093d3574d733eaeca127a454594660f765093d3;
      expv[50] = 169'h043f93aa99b6571c7ff77a5a98324d471c7f77a5a99;
      expv[51] = 169'h02d85ea17c13de9c7817e1a24c1f610b1c617e1a24d;
      expv[52] = 169'h0c4953a6d1f415ef69892a74da705f50848c4953a6d;
      expv[53] = 169'h0d71e54edb338aabdfb8788d762663aaa11b8788d77;
      expv[54] = 169'h18f84b901f7020ba2afca85e9a047efa2ef8f84b901;
      expv[55] = 169'h16c2b8127f5cfc3058a50926ac05181e7d76c2b8127;
      expv[56] = 169'h1a7906d655f0c6261b4f20dac85079cecf1a7906d65;
      expv[57] = 169'h021603e9d893441f9817d252aa3b65df03617d252ab;
      expv[58] = 169'h03d8afe7171df92ca87b15fce24710369ae3d8afe70;
      expv[59] = 169'h185bad07dc77889ee8b762d07c1c43bb08ab762d07c;
      expv[60] = 169'h1e8e6996398552250b5261c31633d56ed7b5261c316;
      expv[61] = 169'h07ea34de3f58381b183ba2471c053e3f2767ea34de3;
      expv[62] = 169'h177d8c5634d8b0f51aefb18ac6593a7857177d8c562;
      expv[63] = 169'h07b1fcca1ca5dbd1f8f63f99421ad1217067b1fcca0;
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
