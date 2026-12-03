// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 262;
  localparam OW = 211;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_lsu_cappuccino dut (
    .clk(clk),
    .rst(in_vec[261:261]),
    .padv_execute_i(in_vec[260:260]),
    .padv_ctrl_i(in_vec[259:259]),
    .exec_lsu_adr_i(in_vec[258:227]),
    .ctrl_lsu_adr_i(in_vec[226:195]),
    .ctrl_rfb_i(in_vec[194:163]),
    .exec_op_lsu_load_i(in_vec[162:162]),
    .exec_op_lsu_store_i(in_vec[161:161]),
    .exec_op_lsu_atomic_i(in_vec[160:160]),
    .ctrl_op_lsu_load_i(in_vec[159:159]),
    .ctrl_op_lsu_store_i(in_vec[158:158]),
    .ctrl_op_lsu_atomic_i(in_vec[157:157]),
    .ctrl_op_msync_i(in_vec[156:156]),
    .ctrl_lsu_length_i(in_vec[155:154]),
    .ctrl_lsu_zext_i(in_vec[153:153]),
    .ctrl_epcr_i(in_vec[152:121]),
    .spr_bus_addr_i(in_vec[120:105]),
    .spr_bus_we_i(in_vec[104:104]),
    .spr_bus_stb_i(in_vec[103:103]),
    .spr_bus_dat_i(in_vec[102:71]),
    .dc_enable_i(in_vec[70:70]),
    .dmmu_enable_i(in_vec[69:69]),
    .supervisor_mode_i(in_vec[68:68]),
    .dbus_err_i(in_vec[67:67]),
    .dbus_ack_i(in_vec[66:66]),
    .dbus_dat_i(in_vec[65:34]),
    .pipeline_flush_i(in_vec[33:33]),
    .snoop_adr_i(in_vec[32:1]),
    .snoop_en_i(in_vec[0:0]),
    .store_buffer_epcr_o(out_vec[210:179]),
    .lsu_result_o(out_vec[178:147]),
    .lsu_valid_o(out_vec[146:146]),
    .lsu_except_dbus_o(out_vec[145:145]),
    .lsu_except_align_o(out_vec[144:144]),
    .lsu_except_dtlb_miss_o(out_vec[143:143]),
    .lsu_except_dpagefault_o(out_vec[142:142]),
    .store_buffer_err_o(out_vec[141:141]),
    .atomic_flag_set_o(out_vec[140:140]),
    .atomic_flag_clear_o(out_vec[139:139]),
    .msync_stall_o(out_vec[138:138]),
    .spr_bus_dat_dc_o(out_vec[137:106]),
    .spr_bus_ack_dc_o(out_vec[105:105]),
    .spr_bus_dat_dmmu_o(out_vec[104:73]),
    .spr_bus_ack_dmmu_o(out_vec[72:72]),
    .dc_hit_o(out_vec[71:71]),
    .dbus_adr_o(out_vec[70:39]),
    .dbus_req_o(out_vec[38:38]),
    .dbus_dat_o(out_vec[37:6]),
    .dbus_bsel_o(out_vec[5:2]),
    .dbus_we_o(out_vec[1:1]),
    .dbus_burst_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 262'h39dda648462c807d4bb6fb846555e7dc68a6475744ec0317bb05d1b2e3c52c1ce3;
    stim[1] = 262'h316e4c99da50f514cdff7735120f02c8dd25e72d3eef7a203215cd1bcca8ddbe63;
    stim[2] = 262'h0432a85ad8e60b101b0eb4a841752d97429c4358f9735dc4fab3068f9dac8c4bd2;
    stim[3] = 262'h06b667a7fb6c3c17c26dc417e38c0e200691b1c629e7501d81fb8e03feb546334e;
    stim[4] = 262'h07c245804baa49e90cba876952aa9be9c39c6a14b35354c90bcb0f2f80e9e997c9;
    stim[5] = 262'h0531da82a823f3a587aba5ef3abd41538904a2adbdea7b801e7d8f4ecb54e33fd3;
    stim[6] = 262'h1a375d96319e14643224224e21d776ee90861ba405153100bc4a843a6896988a2c;
    stim[7] = 262'h3f465aac60aa452c29970e3124afa6f5bd9c1b0fdb99ad1c788df97a83272afeac;
    stim[8] = 262'h1b56f5af618d3203eab801313668362a4819c62da93ed00d6d963c8e1dbc2bdc99;
    stim[9] = 262'h00da80c380b523773caf33d91e81c60b223af8bfbbba87654aa57ff73dd3ec5b9d;
    stim[10] = 262'h19c0ea6b97237e1c8494e84c33bf8372b3c8b53e954eae104227dfb0a7c554ce04;
    stim[11] = 262'h1c91af6cf85552b753eca642b689c26d2975133d997fffbe0bae88f4118099f530;
    stim[12] = 262'h046a137e482d96ab32efd2019c60f808c3f126aa47b02d4bf9ee11e771a4853163;
    stim[13] = 262'h163cd4cbf48fae62cf22b630af23c87830443fb805e9bd4dbe4fabeacccde96458;
    stim[14] = 262'h1c219d716578ec6478f9f2f766ee56eaa5dad0e72700ae74cb32d0ab773b5e0a08;
    stim[15] = 262'h14ec3ec18dbccc8b0647fef32f9754188858e337fdef0c7404a194bbe42ba0eb20;
    stim[16] = 262'h061c0e6ae06818610c961d190f0299fe078711309d8be60ac9e41fae27137d5a6a;
    stim[17] = 262'h18118a3ca1390c1c55992a811b7519434dd177a111d5c5cd3ffdc9757012cc14f9;
    stim[18] = 262'h0cd2af7503e40166c2da133dc82552edc810ba5d0012c90c3286dd6d841c82984d;
    stim[19] = 262'h1c1cb4f2f4781065d8ed2918ababb3b02c32b24ead2e5b6165d31af570a07468d1;
    stim[20] = 262'h1e10f6338c61b734a0432ee2df1cee325a9e40517262810fe9dcc659f371642fac;
    stim[21] = 262'h11c5e5b169105c72d25b3b81b22677acb041b165bc579af2d75e8994c0000bae00;
    stim[22] = 262'h0e18f0bed7915d80982d1286b781f03c0e3f2842d470b8d4b300b7667d2024a65a;
    stim[23] = 262'h1055126fd173c3ab2eb6be85fc406d0d17da4e9a8908f26b28abec62f28df04ae1;
    stim[24] = 262'h03b46e3247f96bb963613e88ed38239f7cc9fe2466859a73ae70f3be2d3cce7918;
    stim[25] = 262'h1974c64a5d30e5cc6c4b502960674cc562d8d1dc0ca1037ae2fa5675be595612f9;
    stim[26] = 262'h1c38d7cbc28290f4d9d8aef4c4158367038b82a3c6e794fdaddf17f31e31cc853d;
    stim[27] = 262'h0ba313ff8bd71140a6cdfd431b84822cdbc40b6eb7a1f268e6739b7ba4c994fc71;
    stim[28] = 262'h0cc875ca6c32673c3bcf9bef931aba3063582bdeff9528a33d93855a10b874c2ca;
    stim[29] = 262'h01571ae262fd13502a2661913ff8f9f7b768656c6b17d41fd3b7de1a63bfd3e750;
    stim[30] = 262'h1eb6fa5907b054609be4e3a66b3fbd5d58197dd09e9842e9f13795b8acb749aece;
    stim[31] = 262'h16402ceb79cc3144de84e77d579ec54363ea164dbb2963c27351fb87a179a8d36d;
    stim[32] = 262'h1671cb70c18ffe43dbc537d165608c84b24539ef112f698e8693d8523115df5f0a;
    stim[33] = 262'h04cd98f552fb272bee140e45afa4f54b1d3d3d8cd2433bc36beb9aa2f9b1f7a9ce;
    stim[34] = 262'h1bbbdd9a384ca42050dcf4b42728cfb20f63289f7738a46359b8f0c4c0f03efb40;
    stim[35] = 262'h1b48455a3c1ad521837bfb5860bfadf150029b925b9fe8a78e3bdab66f5e89b3b4;
    stim[36] = 262'h15a6694f702a8d6cd72a722d8165565171ad619ab330444f6a6e2f4c65d6b16539;
    stim[37] = 262'h11bf6d36df043389f2f15288e6021472b4d2ec58590cb4a1bf6d6acea42a65f441;
    stim[38] = 262'h127d4f47adcec85456407dd2ff4bd524826e6f2ad1b3503b045aba4f313c14c28a;
    stim[39] = 262'h03eb42d735793133287f060d2d0b15f45e4fc3b78af8eaec736b86bda84dede3d9;
    stim[40] = 262'h0cef8bc03e5f93b3467df702b7fdd8938ef6741b7c47a47a7a80f93740898dfd5c;
    stim[41] = 262'h1f407907e34112cf6c9dee28e46403bcc396eb2e25303106436c785926eb443741;
    stim[42] = 262'h0b5c46cd1c13cb5c422d3c08a7a07cd2be9d125a0cdd29ab161bcaead8bcbfbe76;
    stim[43] = 262'h15a3a2b9eeab8e12a12cfe8584faa28e892f24933dcd34ad8e9a09ab8970ed96e7;
    stim[44] = 262'h075143c890b75e0cdcf37c7295418624b2658fec356ab060fd2d91d025916298bf;
    stim[45] = 262'h188a2e2a7b71fa684685b53f742723791408ff850c6cb3e9b45b1d2e184434fa46;
    stim[46] = 262'h02c1c8ec5c8df905784605202479923941ea18507a8c69d4a7db4c518629e2d5d5;
    stim[47] = 262'h0c45bddf52bdce123839c84950b975e02aa1ff85e7cb4536468f93d5379294be23;
    stim[48] = 262'h0cc170bcda97b9142784202eaf70ef8a198d8161df3fd47511fdeeb1456a93b243;
    stim[49] = 262'h05aafd706869112735f5fd4d1e75b1473acb42ef83b1b6c6cf7caad6f3548f1625;
    stim[50] = 262'h03af255d75d09fdb941cf9ba46ddf8228101fd3b4686bb7c2432c372234b4d1af7;
    stim[51] = 262'h0e77d7983b3ea5a435b6a53eb4973e0c715c421e9689820415eb62210603a17918;
    stim[52] = 262'h0f7f2ba9461a287abd25776d37e6c99f0ad903a8c961a1df3e439ade16512ee20b;
    stim[53] = 262'h0ed1bee865ee029591b2aab89c558ce8fb78a2c3660c6c49ac35bd469dbf641a2f;
    stim[54] = 262'h2d3fa89849e01a6638c1ef81fad2a3573445c190552cadb05e1a76060d6a8b663e;
    stim[55] = 262'h1861abb82daafcec7f0ae59f729980b8f02a20b1c83b1a08ce2824c4294c9f4802;
    stim[56] = 262'h15d479ddc46776c6a8cfd70dbd114bd27f144980190ca5052a333326222e82c4f5;
    stim[57] = 262'h0d9da8a5f2a05f763457194c3e8bf4d8ed207c9ef9ade836d9fe4f1b11fd35dfd9;
    stim[58] = 262'h130a5e6ae9ee08e931a2f886fcbc074cb0f12a6b2c69c0becec31bca5211a933af;
    stim[59] = 262'h0c2ddd3a1bbdc378bef800a00b7fd141f0c673a08d86a2fe4b0d410f67b4a9525b;
    stim[60] = 262'h035258bd5cb8763720fa558e748b158bc7a08abe60ff9e9bb54227d381f44eaad2;
    stim[61] = 262'h04e11cd00fe00dfd51cb50a603128d30ff0b0c4793b71f180637f8898d914601db;
    stim[62] = 262'h17ed6fa20e95462a99997157069842e4e995a3e8cb9bd562c90763130a4c31cbab;
    stim[63] = 262'h1eb06600bca341f71089d4c120d53cfe16a96b1ebaa54e335ebbd344a4f67c41df;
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
      expv[0] = 211'hxxxxxxxxxxxxxxxxxxx0000000000000000xxxxxxxxxxxxxxxxxx;
      expv[1] = 211'hxxxxxxxxxxxxxxx00000000000000000000xxxxxxxxxxxxxxxxxx;
      expv[2] = 211'hxxxxxxxxxxxxxxx0100000000000000000000000000xxxxxxxxxc;
      expv[3] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[4] = 211'hxxxxxxxxxxxxxxx0100000000000000000000000000xxxxxxxxxc;
      expv[5] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[6] = 211'hxxxxxxxxx000xxxxx00000000000000000000000000xxxxxxxxxc;
      expv[7] = 211'hxxxxxxxxxxxxxxx0200000000000000000000000000xxxxxxxxxc;
      expv[8] = 211'hxxxxxxxxxxxxxxx0100000000000000000000000000xxxxxxxxxc;
      expv[9] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[10] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[11] = 211'hxxxxxxxxxxxxx000100000000000000000000000000xxxxxxxxxc;
      expv[12] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[13] = 211'hxxxxxxxxx00000xxx00000000000000000000000000xxxxxxxxxc;
      expv[14] = 211'hxxxxxxxxxxx00000200000000000000000000000000xxxxxxxxxc;
      expv[15] = 211'hxxxxxxxxx000xxxxx00000000000000000000000000xxxxxxxxxc;
      expv[16] = 211'hxxxxxxxxx00000xxx00000000000000000000000000xxxxxxxxxc;
      expv[17] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[18] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[19] = 211'hxxxxxxxxxxx00000300000000000000000000000000xxxxxxxxxc;
      expv[20] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[21] = 211'hxxxxxxxxx000xxxxx00000000000000000000000000xxxxxxxxxc;
      expv[22] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxxc;
      expv[23] = 211'hxxxxxxxxxxxxxxxxx00000000000000000000000000xxxxxxxxx4;
      expv[24] = 211'hxxxxxxxxx57d8c5e2000000000000000000000000000abec62f04;
      expv[25] = 211'hxxxxxxxxx0007d8c2000000000000000000000000000abec62f3c;
      expv[26] = 211'hxxxxxxxxxfffde000000000000000000000000000000abec62f3c;
      expv[27] = 211'hxxxxxxxxx000157da000000000000000000000000000abec62f3c;
      expv[28] = 211'hxxxxxxxxxe0000002000000000000000000000000000abec62f3c;
      expv[29] = 211'hxxxxxxxxxd8c5e002000000000000000000000000000abec62f3c;
      expv[30] = 211'hxxxxxxxxxe0000000000000000000000000000000000abec62f3c;
      expv[31] = 211'hxxxxxxxxxe0000000000000000000000000000000000abec62f3c;
      expv[32] = 211'hxxxxxxxxxfffffde0000000000000000000000000004abec62f3c;
      expv[33] = 211'hxxxxxxxxxffffb0a500000000000000000000000000293d85233c;
      expv[34] = 211'hxxxxxxxxxa460000600000000000000000000000000293d85233c;
      expv[35] = 211'hxxxxxxxxx27b0a46200000000000000000000000000293d85233c;
      expv[36] = 211'hxxxxxxxxx0000a46200000000000000000000000000293d85233c;
      expv[37] = 211'hxxxxxxxxx000000a200000000000000000000000000293d85233c;
      expv[38] = 211'hxxxxxxxxxa460000300000000000000000000000000293d85233c;
      expv[39] = 211'hxxxxxxxxxb0a4600000000000000000000000000000293d85233c;
      expv[40] = 211'hxxxxxxxxx27b0a46000000000000000000000000000293d85233c;
      expv[41] = 211'h7624e3bdfffffb0a200000000000000000000000000293d85233c;
      expv[42] = 211'h7624e3bdffffffd2000000000000000000000000000293d85233c;
      expv[43] = 211'h7624e3bdd27b0a460000000000000000000413cb5c4693d852320;
      expv[44] = 211'h7624e3bdfffffff12000000000000000000413cb5c429a09ab8a0;
      expv[45] = 211'h7624e3bd8000534120000000000000000000000000029a09ab8bc;
      expv[46] = 211'h7624e3bdf100000000000000000000000000000000029a09ab8bc;
      expv[47] = 211'h7624e3bdf100000000000000000000000000000000029a09ab8bc;
      expv[48] = 211'h7624e3bdffffffd300000000000000000000000000029a09ab8bc;
      expv[49] = 211'h3be286630000357100400000000000000000000000029a09ab8bc;
      expv[50] = 211'h3be286636aea80002000000000000000000297b91423575757560;
      expv[51] = 211'h3be2866300006aea800000000000000000000000000357575757c;
      expv[52] = 211'h3be2866300006a80000000000000000000000000000357575757c;
      expv[53] = 211'h3be286637fffeaeaa00000000000000000000000000357575757c;
      expv[54] = 211'h3be286630000006aa00000000000000000000000000357575757c;
      expv[55] = 211'h3be286636a800000100000000000000000000000000357575757c;
      expv[56] = 211'h3be286637fffffeaa00000000000000000000000000357575757c;
      expv[57] = 211'h3be286636aea8000300000000000000000000000000357575757c;
      expv[58] = 211'h3be286636aea8000200000000000000000000000000357575757c;
      expv[59] = 211'h3be286636a800000200000000000000000000000000357575757c;
      expv[60] = 211'h3be286636aeaeaeaa00000000000000000000000000357575757c;
      expv[61] = 211'h3be286630000006aa00000000000000000000000000357575757c;
      expv[62] = 211'h3be286636a800000200000000000000000000000000357575757c;
      expv[63] = 211'h3be286637fffeaeaa00000000000000000000000000357575757c;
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
