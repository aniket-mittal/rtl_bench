// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 297;
  localparam OW = 116;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_execute_alu dut (
    .clk(clk),
    .rst(in_vec[296:296]),
    .padv_decode_i(in_vec[295:295]),
    .padv_execute_i(in_vec[294:294]),
    .pipeline_flush_i(in_vec[293:293]),
    .opc_alu_i(in_vec[292:289]),
    .opc_alu_secondary_i(in_vec[288:285]),
    .imm16_i(in_vec[284:269]),
    .immediate_i(in_vec[268:237]),
    .immediate_sel_i(in_vec[236:236]),
    .decode_immediate_i(in_vec[235:204]),
    .decode_immediate_sel_i(in_vec[203:203]),
    .decode_valid_i(in_vec[202:202]),
    .decode_op_mul_i(in_vec[201:201]),
    .op_alu_i(in_vec[200:200]),
    .op_add_i(in_vec[199:199]),
    .op_mul_i(in_vec[198:198]),
    .op_mul_signed_i(in_vec[197:197]),
    .op_mul_unsigned_i(in_vec[196:196]),
    .op_div_i(in_vec[195:195]),
    .op_div_signed_i(in_vec[194:194]),
    .op_div_unsigned_i(in_vec[193:193]),
    .op_shift_i(in_vec[192:192]),
    .op_ffl1_i(in_vec[191:191]),
    .op_setflag_i(in_vec[190:190]),
    .op_mtspr_i(in_vec[189:189]),
    .op_mfspr_i(in_vec[188:188]),
    .op_movhi_i(in_vec[187:187]),
    .op_ext_i(in_vec[186:186]),
    .op_fpu_i(in_vec[185:178]),
    .fpu_round_mode_i(in_vec[177:176]),
    .op_jbr_i(in_vec[175:175]),
    .op_jr_i(in_vec[174:174]),
    .immjbr_upper_i(in_vec[173:164]),
    .pc_execute_i(in_vec[163:132]),
    .adder_do_sub_i(in_vec[131:131]),
    .adder_do_carry_i(in_vec[130:130]),
    .decode_rfa_i(in_vec[129:98]),
    .decode_rfb_i(in_vec[97:66]),
    .rfa_i(in_vec[65:34]),
    .rfb_i(in_vec[33:2]),
    .flag_i(in_vec[1:1]),
    .carry_i(in_vec[0:0]),
    .flag_set_o(out_vec[115:115]),
    .flag_clear_o(out_vec[114:114]),
    .carry_set_o(out_vec[113:113]),
    .carry_clear_o(out_vec[112:112]),
    .overflow_set_o(out_vec[111:111]),
    .overflow_clear_o(out_vec[110:110]),
    .fpcsr_o(out_vec[109:98]),
    .fpcsr_set_o(out_vec[97:97]),
    .alu_result_o(out_vec[96:65]),
    .alu_valid_o(out_vec[64:64]),
    .mul_result_o(out_vec[63:32]),
    .adder_result_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 297'h110b48c68f7d90615a172926e0023e32bae8eabdd231e2e2553cbc797df7f41d6f8667f201a;
    stim[1] = 297'h13ce272ff9ebafc52fa68dd2ed6f629f7ce43c2ada3ebbb3e0e5fda037befb037a1757a5ab6;
    stim[2] = 297'h09ffc31b61cd0a17faadca306f44a15a57c33a1f122253497bddf66c41ab179f8190b44ff94;
    stim[3] = 297'h04451720fbb93dd759e491f7c415724efe48842389b9e65c1e34601a7fb3a6ae9de0d0564ae;
    stim[4] = 297'h0e1594825d538be15e6b992194372e20edc80d1bb0072fdadfdc6216c6ac1a1cf5659319aff;
    stim[5] = 297'h08f9ef04f09c018dbc7ab77c6356a2ef3993fe40027087b79baab0dfde787fe6a218387e72c;
    stim[6] = 297'h01fdb1550a0100b9fd9293d0ab9ecc558a6734b8fd2b1da985e4ebb1b7362ffe578120bacc3;
    stim[7] = 297'h051531e85867e435065907cabb1a2b09b2700aef3ec732bf240a0eb0b706d9f146a4adc42cd;
    stim[8] = 297'h0d11e9bf8b16eb1e6e6e56d0380c1e85459e08668d9887212ae9ab445f9e904c6a956967677;
    stim[9] = 297'h0ab07516ce6eda172491e490a4c008b3dbb00a3ebb412992d43c32868cfdd3e15404edbd2c2;
    stim[10] = 297'h0832de9f20eae8124cb4113561af0c668f955763f21db24e278954f4c00846146b4f2dfc62a;
    stim[11] = 297'h0b7cf246514984afba30cad072ee63c6346d66cd2942019f6c3fe86645de4eef3903b626f8e;
    stim[12] = 297'h02769b8df0852226933be408552f2670731bb0feb841ac2fc4a01c62283a7893279b75572d9;
    stim[13] = 297'h05dbfe79803f4a03227e608a88f324ca0b8bb3d461d29dacb36add9056d7ddc9cf31f438723;
    stim[14] = 297'h054c9d6eb60a31f5e587381a4c265bb94ad33673e51b76fdb1406979c0ff02bca8d4d9c9e85;
    stim[15] = 297'h05b4ecab7d893f3e4ed970d7bf6cff59af85e59cee95c80ea4dfcd0b53067db7f093e983153;
    stim[16] = 297'h0b7567098893b9eb19d78e93e863533bfcdae05bbafaedde1eb6720f39bdcc536696847195f;
    stim[17] = 297'h0b1f25319f297ae6d6d1ebc180f4fbc5bf187997ebce546df60842ba2c6649bb70ba6cd9f3c;
    stim[18] = 297'h08f7350e221369e65d175b13d83facd3cb31bb39eb03f3c48e4ba45080dac6a123cccf55cff;
    stim[19] = 297'h04ade9c8e6e3658bf16ee89287cae4dab0b64e16ff340a90316ba871240d6cb2d12c8ee491d;
    stim[20] = 297'h01e39292b6fff6178ef77a8498ea424eca17d3b6a8e73f7f31637f0e950dfed5c0a1846d934;
    stim[21] = 297'h0f86fa2c4d5c5926f9333ab6a72eeb87987f2b9abd40fa077679c3f858c03af89f730df6b80;
    stim[22] = 297'h0554f411bc86b8c12c9d0d740140b94870559822a647bcb0f76e5ec01d2d5b871f5b40ff41f;
    stim[23] = 297'h0727cd6ccfc8cee6f380a62874bc6167bb9e9dd17284c410cdc5886e645e2bcb9add0c3fd97;
    stim[24] = 297'h0030a85eed63214dfff0bf0f60282d2d3d53706c7daf5b41fb566fc2fe3d7fb395d8d064578;
    stim[25] = 297'h00e24214210083adc45ec74ce0271b06b82240b0b8767c53075a8d543801389743dec08e8f2;
    stim[26] = 297'h0199db7d93d60abd1379d1da932185d22f8f3ff33f2d170b0de112db5a30adfc52c69cb75a6;
    stim[27] = 297'h0c6f27241f62872cfa8ad1c6e1c27293e0cd9a50244a232d9aad8768d6b4b1c5bc2d6e4d7dd;
    stim[28] = 297'h0517f8b63e48b5c987cd82caa59fc639d6c4628cf0f4dfb8710f10d4d686b4dcfaa31b31c5b;
    stim[29] = 297'h09f7d27be69771e3a7d6408b863766eff40d8bd74fe2f4f9ba11337d0693815ee86498d9329;
    stim[30] = 297'h031d2b46395b9292d9882deae5311b8fa2ae266150eb246464df109f44785cdcc076184499a;
    stim[31] = 297'h07388f40cda3f3a2054ebc842abf18b769816492e314e59ae4d43610d7ccc713054fd7a37a5;
    stim[32] = 297'h0be6e3540d9e4f0cb28570f06dd2d78b5145a5426d1435af81c814f99d2ff5cd85deca4ae8c;
    stim[33] = 297'h045961751dc30cf260820bbb2c4875f12be4db1a90fde97384b527166d7be9d1dd67fa7f1d2;
    stim[34] = 297'h08322eeda1e5803a28b145e4af57978b367fd51c2d1f37bcd5dedaecec39fd101783270a44c;
    stim[35] = 297'h0c936ce1431607b8d63a002f6b646c09f20bca2db9b5a347dc8971a71fc65a9aa9a7443f452;
    stim[36] = 297'h0ad0bbfc0da3f65fc73c8d517697d10d1fb7fdf6f14acdb2f918a3d2470f71310c9c2ab0429;
    stim[37] = 297'h02538ea6b325e392498603466c8dfd666572757721ab4a7eb2b44b86af661fe44eaa8e7e57d;
    stim[38] = 297'h008f2dfeb398fef6c97bea13fadb75275ec3c3465134a1bc2e5d591cd172747c7048d00dc50;
    stim[39] = 297'h0d5cff733baf4c0f225cffde302d9bd036249dc6216c294b21056413a1830e2e79ad8041d64;
    stim[40] = 297'h09c93e1377222ba0b2d9dccea077e4d4c3b6b81ba8713a3736f08cb5aea78d448957b9c7168;
    stim[41] = 297'h0fdd4a3df88b30f8340e87ef0c0f1027b0c511ba1d8fe5421302612fdec6ec2ff3ab4de314a;
    stim[42] = 297'h0d138f8b731fd3b06f09e1b8ec89b6b5df93440e8f9a7a539d56440789c0e7ea2da423ba60a;
    stim[43] = 297'h058127e72f9a6e0dd906b1143ab4cfd3522759967c45a26edd6a091f50c7513672e3d198cdc;
    stim[44] = 297'h00fdc29c09c53d3fa8206f81e6af84c71a25996f732dbe9a7aab027e171a56366764573c482;
    stim[45] = 297'h087995f3dc82ed3d9d1f8118d59b12ab47a351ab2c3f67bbcb8c8095bb9fbf574101599091d;
    stim[46] = 297'h044aed872ec184bb08c135bbf33b432649fceb6bf2754410b96bd1bdc33774f3041391bee7a;
    stim[47] = 297'h08ece8949584fb44db33744e30c1a303317a575d1ab6a1d27f8bfc0613d566700ba1b0d9190;
    stim[48] = 297'h10a056ddc9ff9b6e2859cee0d7d93d32f4ee6f9937253c0c83c845266c7262c791eae428768;
    stim[49] = 297'h08dc3cef87b28ce80e1119b967bfa0937cf1789d3e435d17d6be3653963c8f0ce25ab51c777;
    stim[50] = 297'h0d43846a195ee848452ed133c0f5a77167c9f9a6cf15f8954ce579b20340d0fdc1f25d42c93;
    stim[51] = 297'h1b231b97056fc2b218ffd826c72d123dbaf4d3a657b5b25e3373b946bbb2bb35c12dfbe0bdb;
    stim[52] = 297'h0b6c24c91e9d5fea31c65ac50fc2c005b0599ca4a7ecbe4280aaf8b59e767f15ba6e5815c79;
    stim[53] = 297'h0e22cd7ef1c6707fceaceae8b81d2cae952e8a3e33163ccc39a0f000c54c14b1dfa7569a33a;
    stim[54] = 297'h0977ea87eed8b46abb1c640e49f91dc8a95d969c5e3b387f3d347b2818328c3a3066ae28f0a;
    stim[55] = 297'h0636f2de1aa82f6439d89016f0dcd62817cece8d65c16342f3b9edcf707e6c5741d473bb690;
    stim[56] = 297'h079d59175225adad70fa923eb6c8a6242607a23dee69e21363e65a200ddb281af5bc3e24dfa;
    stim[57] = 297'h00258ce020e609494aa606e8770b8ffa7a0ed35614c5d9280c2a806249ca23cbba509c606f0;
    stim[58] = 297'h063bad16538b7e54270badf0197ae48852a10d4cd6de03b8c3bdaaa1913621d31efa4d5ddc5;
    stim[59] = 297'h0142bde40bf04598dbb593b1cd96fb0ba93fd5a4fb930fee70cde296b418267d48529e33181;
    stim[60] = 297'h031bedb718e44aeff1a158a63cf2192a4abd7a65715ba9d84cb9b0f20a332c9e505d9595a43;
    stim[61] = 297'h0abb525c5f683e0e16c634baf7af02d5e5a589b83f1b8bc12ce3e5ef4168614be593b9c5195;
    stim[62] = 297'h08a09fe84434f3966bc44a87927e74573e0edc52d830b32cf2134bca77aa6d2f34c665e9784;
    stim[63] = 297'h05d1ca9a652204d211918852961240746e887304e6a7bc550cdc2e34a72d2a28f877dad2a3d;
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
      expv[0] = 116'h00001bffdfb7dxxxxxxxx278f3dee;
      expv[1] = 116'h7x001fffbbfd4xxxxxxxxf8e1e5ca;
      expv[2] = 116'h7x00161cd0a16xxxxxxxx5d450311;
      expv[3] = 116'h80001ffbd7dfexxxxxxxx50be1b8c;
      expv[4] = 116'hx00017dd3efea551a1ed0df1239c5;
      expv[5] = 116'h5x001f3ff359dd8ec88425a4d9b4e;
      expv[6] = 116'h78001bb7ff2bc80629d3d5dc079ba;
      expv[7] = 116'h1c0007eefee3580ac80b0ef33d300;
      expv[8] = 116'h640000000000580ac80b0249b940d;
      expv[9] = 116'h0x0010159016080ac80b05e86f25b;
      expv[10] = 116'hx00007b7fe35e80ac80b05dd04337;
      expv[11] = 116'h5c000f37ffdee80ac80b0a1e07f3b;
      expv[12] = 116'h90001dbeeb97c505dca7057b7a955;
      expv[13] = 116'h1c001beff4e7a505dca709f57823b;
      expv[14] = 116'h74001fe1ff5f6505dca7057100b9d;
      expv[15] = 116'h5c0017d893f3e9fe14054ca50d36e;
      expv[16] = 116'h34001eef3bbff9fe1405432e770a5;
      expv[17] = 116'h540019f297ae6d79f3b2eaf7385f3;
      expv[18] = 116'h98000f67faf7f0d4a83a89e57dbce;
      expv[19] = 116'h14000efe7f78a0d4a83a8a9247e09;
      expv[20] = 116'h14000fffffe160d4a83a8dc7b5bf7;
      expv[21] = 116'h5800199fff5fa0d4a83a8cd23bd5d;
      expv[22] = 116'h14001bc86b8c1e8efb35493b178de;
      expv[23] = 116'h9000xxxxxxxxxe8efb354047e2f06;
      expv[24] = 116'h1000000000003f21f9f607f4d3db1;
      expv[25] = 116'h9000029c4bbbff21f9f6015629ee5;
      expv[26] = 116'h1400197ffeabf4c69e5378ca2f6a9;
      expv[27] = 116'h14001effe6fee4c69e53788804ce8;
      expv[28] = 116'h500003feef7dc4c69e537fbaf1906;
      expv[29] = 116'h98001fe9ff7e24c69e5375ab9c2b0;
      expv[30] = 116'h10001f2e6e6ce4c69e5370912609b;
      expv[31] = 116'h5c0007ebd9bfaddfb8068727ad9fe;
      expv[32] = 116'h34001fffe7f6e6f301a913b0061ba;
      expv[33] = 116'h2400xxxxxxxxx5d76e4664fbd4b01;
      expv[34] = 116'h5c001dff8d2be5d76e466f4906971;
      expv[35] = 116'h5c00xxxxxxxxx02cc4da57c596d92;
      expv[36] = 116'h480007fabfe7ef6a08d044496bf62;
      expv[37] = 116'h5400174fff2fef6b7d4faee4597db;
      expv[38] = 116'h14001d7a3efaaf6b7d4faed1228d5;
      expv[39] = 116'h500013bff7fcf9c4f0b2eaa105fed;
      expv[40] = 116'h94001bdee3cff85824e86fd1c2e7f;
      expv[41] = 116'h540017f6f7fbc85824e866e79337c;
      expv[42] = 116'h14001273fd36c85824e867310bf34;
      expv[43] = 116'h540012f9a6e0c85824e86b51210d1;
      expv[44] = 116'h58000dbf5bf3ef2c417fc6e3b783c;
      expv[45] = 116'h10001fdfaff3c1c95526c6d3ed3a2;
      expv[46] = 116'h14001bfe79cbb1c95526c75348e6d;
      expv[47] = 116'h04001afb7c8dcd5180e83ced65bca;
      expv[48] = 116'h14001d7377fbe7f434078751bc021;
      expv[49] = 116'h58001f5f8e7ba7f4340785d10a567;
      expv[50] = 116'h9400196effe4e7f434078ccb9022b;
      expv[51] = 116'h98001ffdfafec93726f7612fd540e;
      expv[52] = 116'h34001f3f8affe182bf645209bffcb;
      expv[53] = 116'h98000f1e7feff182bf645a935ffbd;
      expv[54] = 116'h3c001b571d786dd82a5d864e98c83;
      expv[55] = 116'h440001aa82f64457b5e4ea7e26f63;
      expv[56] = 116'h0c0015225adac457b5e4e15b342ac;
      expv[57] = 116'h1400071fe5dda457b5e4e181c2a45;
      expv[58] = 116'h14001f36efef7457b5e4eef51d50a;
      expv[59] = 116'hb4000d5f3fac2c34b08e4162128c1;
      expv[60] = 116'h3c00199e4faeedb20b14459249eb9;
      expv[61] = 116'h94001dfce7feedb20b144f06c43fb;
      expv[62] = 116'h5c001736f7be75a8a3860c34c62b4;
      expv[63] = 116'h04001ffd7d7de7d6ec237d53d5952;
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
