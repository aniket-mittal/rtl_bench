// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 398;
  localparam OW = 136;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_if_stage dut (
    .clk(clk),
    .rst_n(in_vec[397:397]),
    .m_trap_base_addr_i(in_vec[396:373]),
    .u_trap_base_addr_i(in_vec[372:349]),
    .trap_addr_mux_i(in_vec[348:347]),
    .boot_addr_i(in_vec[346:315]),
    .dm_exception_addr_i(in_vec[314:283]),
    .dm_halt_addr_i(in_vec[282:251]),
    .req_i(in_vec[250:250]),
    .instr_gnt_i(in_vec[249:249]),
    .instr_rvalid_i(in_vec[248:248]),
    .instr_rdata_i(in_vec[247:216]),
    .instr_err_i(in_vec[215:215]),
    .instr_err_pmp_i(in_vec[214:214]),
    .clear_instr_valid_i(in_vec[213:213]),
    .pc_set_i(in_vec[212:212]),
    .mepc_i(in_vec[211:180]),
    .uepc_i(in_vec[179:148]),
    .depc_i(in_vec[147:116]),
    .pc_mux_i(in_vec[115:112]),
    .exc_pc_mux_i(in_vec[111:109]),
    .m_exc_vec_pc_mux_i(in_vec[108:104]),
    .u_exc_vec_pc_mux_i(in_vec[103:99]),
    .jump_target_id_i(in_vec[98:67]),
    .jump_target_ex_i(in_vec[66:35]),
    .hwlp_jump_i(in_vec[34:34]),
    .hwlp_target_i(in_vec[33:2]),
    .halt_if_i(in_vec[1:1]),
    .id_ready_i(in_vec[0:0]),
    .instr_req_o(out_vec[135:135]),
    .instr_addr_o(out_vec[134:103]),
    .instr_valid_id_o(out_vec[102:102]),
    .instr_rdata_id_o(out_vec[101:70]),
    .is_compressed_id_o(out_vec[69:69]),
    .illegal_c_insn_id_o(out_vec[68:68]),
    .pc_if_o(out_vec[67:36]),
    .pc_id_o(out_vec[35:4]),
    .is_fetch_failed_o(out_vec[3:3]),
    .csr_mtvec_init_o(out_vec[2:2]),
    .if_busy_o(out_vec[1:1]),
    .perf_imiss_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 398'h1cacdd4a5ae8317d6d0447c3777cec9d0c5b2bc3cb628a4b1914900af4a8352a667f2c44317c55f01b056085567e393f63f8;
    stim[1] = 398'h10b1ececc2659bd4225d38293098a43dbdcea786b2b3e8ff98f5811e9d9aaa7bee13d8191b53dbe9ff889f63582a99c32ec7;
    stim[2] = 398'h20296714c62c9a52bd72c636ce703d506da6969c23cbecc387b9f1087fe468f1cbe343a010e29ebc6e56fee132fd909b3a26;
    stim[3] = 398'h243a0889c871bec7674ade868dd496a87690dc5491169c46672834d6103525510e4eebb3dde97aad3ea3e98f5a1eef92de51;
    stim[4] = 398'h33a539705e1b2bb28959c532aeb1b85dc1dd5e72edd008d1b93fbc555c79e36c00456a03aae41473309c989dda63c5f1e537;
    stim[5] = 398'h20a52cc38cd01b5069e563a28fb6308c39cf017af6045959e259899defe372af867bae124347751711519c6e4ccbff459457;
    stim[6] = 398'h341314c0a003746d30bfab5370f5445bc22357cc5d2216094168f3caf7a95f3c1f0351e38fe7c799dcc026071d83939f8e68;
    stim[7] = 398'h3418f152ff7441aa4230eb9d2bc2f6ff1d1f115140e93b893d7a75ce8b74cabe4e003689922dbb2935204c1d37554f3152bf;
    stim[8] = 398'h2ce6cf81ee0d7b8d7238720daf1c71b86a9913b11fdd4241ea1a6d2a8b60204880f9fe4fe7b1e3f974f6784c8e2381d041c3;
    stim[9] = 398'h3d8b1fa0236931855c8ce8027a41b4bd82e2f68b007bd2aebee5b0619a308fbf266140164f3f13ebf746eebc1fe4d22b9fbd;
    stim[10] = 398'h2ebd0288a29ca1c9b90f5cc8cdd6ea31c06876498f1efc1cf091b2bbb14defd21a76d8af43a0e7d0e9f12cf19ac646acad4b;
    stim[11] = 398'h373dcdaac50bcbb47a05251795abfcc74461d8889833b113f4607559e35018505f8aa2b9f6aa4c16821297f29a1cfcf88387;
    stim[12] = 398'h22ecd85d14072b0bb5efc3ba302150b37a0c5996a3bc21ff5a53c0f69f79f8b4cbd6178465162285b029b2c8113318c94c64;
    stim[13] = 398'h25ac6d530bdda695e3e092c4aed60ffcf135c1f1626cce6044e6f6f44936744477456e4c3a0ec87b94fea85caa9e71242ad9;
    stim[14] = 398'h3978f1a5c4a1f9e4f8ca59a71a329483de8e4e196895db137406fae7bb3d2d7b25f032d3b729b46f4029ff780693409cfe8a;
    stim[15] = 398'h227e38c09bc18a10e7f713b5443eb6c1134ec50b2277d84aa3ea8607ef9a5e5bdd6b989ba434035e08de428a451de99f7e10;
    stim[16] = 398'h39de9f5fed852744c9193f1143ddc7bba8887d580a33c8dd5fb4000f1dd8caf914f62d0a15f1f84b3afac6f6a28aff68b726;
    stim[17] = 398'h2f86fb33c6e9e1f061f482e9d689d7b64c774f95e925e739f213d9295be919c455d9813e301457008a9495e33f1c92024e37;
    stim[18] = 398'h3cdf1d0d6716dac30181ac6a00b0056073f9bda7f35b33dcf61785a5984296703c385254b28439f1820ca44b2ff0cd082bc0;
    stim[19] = 398'h3313335fbd8cfcae0875101c01493454cdbe4f1a32e82373c6ec60e7481ce37325e49f676c401344beac7864e3321cbddbcd;
    stim[20] = 398'h24e3d799b107e244db436a2ad75b8ce52c44e9f7f0e0714b32739d8b43de336a357d298854878b58c9e9a9c2f911da7e32c5;
    stim[21] = 398'h3531fb9452c628902baaaa2efb87c96dcdf70fa6230ff5490df2b97a2fa427feaf3920812d7fbb2f68fb14a570298d37cc4b;
    stim[22] = 398'h2533721f3061419e132c105d19e183430a546058086459451576c0dd0b4b706369e1fbdf92ce70be3832cb109570a223d60d;
    stim[23] = 398'h230baa0abc184d1fb454acc57e2c6f264f05b9b227f630847258da81aa2ede947ef5110accd024911ac49c335a326d30173e;
    stim[24] = 398'h3d313588a5524cea84bfc8e497407cb78653777ef7b44a0afb635d1080ada93d5041b07db40103543fa2c658f077d4ae25b4;
    stim[25] = 398'h3238e2eaf0328fb017d1a4ecae802156d61aed457febbaf7f6708b0215163d75141a4f92482568ea0a18d6163bb8695332d9;
    stim[26] = 398'h281124ae07303cea456a365a4c09ac8869d9a6a81cd2c5375448c8c1ddd1fa1fca48668997cf8c22d894e635c84f16dafcfe;
    stim[27] = 398'h335a8c7795572fb6d297517a5ffc9f7e82a5b79abc5a8a25817dff0d9bbd84b7736bd9baab463d79f390fadb235bab0c2975;
    stim[28] = 398'h256680c06571b8a94e82331f5be21111add7d85586e5e189b7e9c4113d0447593f196f23c6e3685da41df4b752e1adf6fee1;
    stim[29] = 398'h2d939c3cf845682c1b6de4c63824c0b596f6a20bb3ed2b620effb68b9db833afca6208e631ea7af13d9c7319db5ba3d62d4e;
    stim[30] = 398'h36f50829fd832961788caa6610d776ddc4f0954ce9935dc3166a4ea31f0b67337c18f3c0d98ae200fd7e86f0fed3b3bfd41a;
    stim[31] = 398'h28ad33ddff56ba5516dec85c39ec09398bf22ee16c155598c4abc4750744d5cb4a2763f71d84cfb960bed5a87fc29cc057ee;
    stim[32] = 398'h2a29d1f1a523700c7db948d498cc7d8a5945bc3b7a0e373d093455dd27e41194ea0dd1c543a8070610733905aaf60ad82302;
    stim[33] = 398'h25b90a37551d687c5f6ec295bdb9056612cd2bb3a4b0de4bc78df99fb947ac9d96172ef3051970fda398dc2faa062180f945;
    stim[34] = 398'h2904765c99e7512c467a832995afb1ae2360acdce092ef268233b3e1af29c0f30ccfce30eaefbfc25b2f392486661ae10732;
    stim[35] = 398'h3b203f5f642dc3de644f35d4712a48c746a6da859fc209f96d3ff4a4042607237311023cf5e9b08dd8d66174ef49a46ae21c;
    stim[36] = 398'h31614b485d05626651efa5922d5995550f10a9fe109d46062ec420f365a2fa9671620a80ad710acb6c125ce3be0a59e02ca8;
    stim[37] = 398'h20a4fcd3813819c4578e34b2b5fd1db114d480bf795943d1a4eab2e1d3d17c81a2da97898d8ea71c6a45fafca6f925b579ab;
    stim[38] = 398'h3c294f88d1838acb295eecc03d1183530a4a8bf95eba3b5f6fd71c2934532912a2a02ffde490524adb45cb60d96e34b0557e;
    stim[39] = 398'h278547c77b3c3cb9a5785cc086c088371785ddf49e332deff373b5750631f7c8b83ed7ee64c9f4ae2a64996e73c3f043f322;
    stim[40] = 398'h29abb38e4d081585d05dd2589608f63b9e16a2e1259769b2a0709daf5b4ddcdd115a222bf277f9e55f4a1694ba50b77ed282;
    stim[41] = 398'h338f019a547edb5cf3825873f851fed824bb694f7304c75bbe1791569a33329be7257b9a7f063cb72b5f99d4a5bcf3ae192e;
    stim[42] = 398'h3f9e92b5f24e606d01786121518148c6a04d2df089901f4b536dcec851f02d48d86c1fa7bd533bcca61278499850d80293ec;
    stim[43] = 398'h23c4fe0ecfa346cbcf4b623fdf979dc82b0a6551676b07d36cfb64060a259ecdfac2430bd166a1d41e4a3d02c7f32284a23b;
    stim[44] = 398'h23c2866e1199471cc265261f55d01b3855accf232db0a6e4d4f9f8df571e1440f077a94fe262beebef5b9bca492724ecda24;
    stim[45] = 398'h315b3210eb0cf81167a2c32ed0d6c65fa99877d172182622385f8b7635a95278af30ef58718198389ba5ad69bb9714dc928b;
    stim[46] = 398'h2a6cbf51e799c9246c419fdaedcfd82d47bc6df80e54e49d588abfa1bfc1fc5a748336c594824bf2b61a5ae0210359a9b6fc;
    stim[47] = 398'h2d6703c8e8ab6f9c05ddb392c4c7daa3e384ae8ee0bfba26ba3deca7a88f4dd5de575350db2d72ca05efb579d7e32ae9dd52;
    stim[48] = 398'h3f2eb42f1327121ca842d9ea515c78a8c178fab8a5ab92c83f0d070fc29b74010603e911cfbb4bcfbcbe3dea18130a2239d5;
    stim[49] = 398'h2dcf4c96944086d80bae293b2dbdd296a93104f1b63fffa024a7dddd0fc324ae142d3a686587952d6508de1655200fec8c41;
    stim[50] = 398'h27f37eaba7a94ee22de943beea011ebf8c982271f946acf0748a6f58f8b2dc91fd0518687f945c9e26a9721e81f6bc003301;
    stim[51] = 398'h22e879b40a37dda9d18958628c0ef8b1792b480c43ec9d195f10c9744949e75ee7b15f64be3f94323f7a6c92d424e9513fca;
    stim[52] = 398'h23e2c0568ab062042cf123954479da29a6884b0208934bfb21fcc1a32a1a7b50167f74c6b64d9cdc7d208471d76610a403f9;
    stim[53] = 398'h26eb50b9588f52bf7bf3b0da43c832b4955026bb4aed5fd34277e36be74cae84cbeba3e915bbb2e115b5427e29ccd554d042;
    stim[54] = 398'h2aafd70ab2cc838e4340f4e90cdb88ec35d86b5740a63e5680c2495e116a81f2b2911146c410d0d87a24792f1577600b9602;
    stim[55] = 398'h3f75ee0363e21eb338361965d498ea7fec7ec04b163dca5f579ddef56dea11375e5e5ab351109a77ea946a0e81b57e6383ea;
    stim[56] = 398'h2b75efaef2eabcee9ffa6cb2031de6e87452d854f4cd004340cfa0580d2f22ec1a190fe46d57890e61bfbc668cbdcbac1b6f;
    stim[57] = 398'h29177ab50741514cd42202c86720fe5c7f7b22e44f057cedb7c9ac937a6775e5d06d0c30bda2d4d25a5db4368782dfffe870;
    stim[58] = 398'h2ae131fe5b03616c48e060f2191e2d32d07a743ddc47434e7f927d7365064ebc39b9aa8963652dd7cafe2b4ecb2c0eb182ac;
    stim[59] = 398'h39bb1350be4e9014f6221e6e12da98931212e5cdde458dc976b504a019afb95a1343e8db09e89567475d64d8788830fc8f7b;
    stim[60] = 398'h35a134ba5752a209718a826be583b969d0d4bdfb8cc074c470aba1961008bcc3878022f4fdb9db2750ca0e08171d12566949;
    stim[61] = 398'h20240c7f1da5434fd58aae6c64a1c3c567c2bc59b1a0fceec49ee91e6793025a18f69ebb78b0a15e7c3626acba7ce9051b7f;
    stim[62] = 398'h325962b2f303008d5510522065882375b0a931982492b4cc172d131d042e680c648ef2b706326236f0bc3c2edd45c1f1c84b;
    stim[63] = 398'h3b56c9cd2b9a77066955615a2792ba60ed7df1ae25a6898ee8a9bbfe50d3677188750d8769c2d4a64fc4183f8bc1710ff99d;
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
      expv[0] = 136'h4727ec7e00000000000000000000000000;
      expv[1] = 136'hbd4225d200000000000000000000000002;
      expv[2] = 136'hb213674400000000000000000000000003;
      expv[3] = 136'hddf25bca00000000000000000000000003;
      expv[4] = 136'hddf25bca00000000000000000000000002;
      expv[5] = 136'h775171140000000009313bb4c000000002;
      expv[6] = 136'hf7517114000000000eea2e22a000000003;
      expv[7] = 136'h29e62a56000000000eea2e22a000000002;
      expv[8] = 136'h29e62a56000000000eea2e22a000000000;
      expv[9] = 136'h29e62a56000000000eea2e22a000000002;
      expv[10] = 136'h1c9b90f440914900eeea2e22ceea2e22a2;
      expv[11] = 136'h3b47a05240914900e393721e8eea2e22a2;
      expv[12] = 136'h3ba3021440914900e768f40a4eea2e22a2;
      expv[13] = 136'h3ba3021400914900e77460428eea2e22a3;
      expv[14] = 136'h9ff7806800914900e77460428eea2e22a2;
      expv[15] = 136'h3d33efc200914900e3fef00d2eea2e22a3;
      expv[16] = 136'hf44c919200914900e3fef00d2eea2e22a2;
      expv[17] = 136'hf44c919200914900ee8992324eea2e22a2;
      expv[18] = 136'hf37c740000914900e3e0c3e90eea2e22a2;
      expv[19] = 136'hf37c740000914900ee6f8e800eea2e22a2;
      expv[20] = 136'h192f24fa00914900e325e49f6eea2e22a2;
      expv[21] = 136'h192f24fa400000003325e49f8325e49f62;
      expv[22] = 136'h192f24fa400000003325e49f8325e49f62;
      expv[23] = 136'h192f24fa43010498e325e49fa325e49f82;
      expv[24] = 136'h992f24fa43010498e325e49fa325e49f82;
      expv[25] = 136'hd68ea0a043010498e325e49fa325e49f82;
      expv[26] = 136'hd68ea0a003010498ead1d4142325e49f82;
      expv[27] = 136'hcea456a203010498e9d48ad44325e49f82;
      expv[28] = 136'h4ea456a442804aa0e9d48ad469d48ad441;
      expv[29] = 136'h4ea456a442804aa0e9d48ad469d48ad441;
      expv[30] = 136'hcea456a402804aa0e9d48ad469d48ad442;
      expv[31] = 136'hcea456a402804aa0e9d48ad469d48ad442;
      expv[32] = 136'he849a2ae02804aa0eb4a2763e9d48ad442;
      expv[33] = 136'he849a2ae02804aa0ed093455c9d48ad442;
      expv[34] = 136'hc4301f28400000003d093455ed093455c2;
      expv[35] = 136'hc4301f28000000003d093455ed093455c2;
      expv[36] = 136'h3de644f20000000037bcc89e4d093455c3;
      expv[37] = 136'h1c4578e20000000037bcc89e4d093455c0;
      expv[38] = 136'h2cb295ee000000003388af1c4d093455c0;
      expv[39] = 136'h2cb295ee00000000359652bdcd093455c2;
      expv[40] = 136'h585d05dc00000000359652bdcd093455c2;
      expv[41] = 136'h35cf3824000000003b0ba0bb8d093455c2;
      expv[42] = 136'hb5cf38240000000036b9e7048d093455c3;
      expv[43] = 136'hb5cf38240000000036b9e7048d093455c2;
      expv[44] = 136'hb5cf3824000000003d979e96cd093455c2;
      expv[45] = 136'h6cbcf4b6000000003d979e96cd093455c2;
      expv[46] = 136'h6ac455fc000000003d979e96cd093455c2;
      expv[47] = 136'heac455fc000000003d588abfad093455c3;
      expv[48] = 136'h6ac455fe000000003d588abfad093455c3;
      expv[49] = 136'h6ac455fe000000003d588abfad093455c3;
      expv[50] = 136'h57800660000000003d588abfad093455c2;
      expv[51] = 136'h0ba1e680000000003af000cc0d093455c2;
      expv[52] = 136'h1950d3da0000000031743cd00d093455c2;
      expv[53] = 136'habf7bf3a00000000332a1a7b4d093455c2;
      expv[54] = 136'h708b540e00000000357ef7e74d093455c2;
      expv[55] = 136'h46a0e81a000000003e116a81ed093455c2;
      expv[56] = 136'h46a0e81a0000000038d41d036d093455c3;
      expv[57] = 136'h46a0e81a0000000038d41d036d093455c3;
      expv[58] = 136'hc6a0e81a0000000038d41d036d093455c3;
      expv[59] = 136'hc6a0e81a0000000038d41d036d093455c3;
      expv[60] = 136'hc6a0e81a0000000038d41d036d093455c2;
      expv[61] = 136'hc6a0e81a4000000038d41d0388d41d0363;
      expv[62] = 136'hc6a0e81a0000000038d41d0388d41d0360;
      expv[63] = 136'hc6a0e81a0000000038d41d0388d41d0362;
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
