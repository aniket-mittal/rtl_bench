// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 243;
  localparam OW = 259;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_decode_execute_cappuccino dut (
    .clk(clk),
    .rst(in_vec[242:242]),
    .padv_i(in_vec[241:241]),
    .pc_decode_i(in_vec[240:209]),
    .decode_rfb_i(in_vec[208:177]),
    .execute_rfb_i(in_vec[176:145]),
    .predicted_flag_i(in_vec[144:144]),
    .pipeline_flush_i(in_vec[143:143]),
    .decode_opc_alu_i(in_vec[142:139]),
    .decode_opc_alu_secondary_i(in_vec[138:135]),
    .decode_imm16_i(in_vec[134:119]),
    .decode_immediate_i(in_vec[118:87]),
    .decode_immediate_sel_i(in_vec[86:86]),
    .decode_adder_do_sub_i(in_vec[85:85]),
    .decode_adder_do_carry_i(in_vec[84:84]),
    .decode_immjbr_upper_i(in_vec[83:74]),
    .decode_rfd_adr_i(in_vec[73:69]),
    .decode_rfa_adr_i(in_vec[68:64]),
    .decode_rfb_adr_i(in_vec[63:59]),
    .ctrl_rfd_adr_i(in_vec[58:54]),
    .ctrl_op_lsu_load_i(in_vec[53:53]),
    .ctrl_op_mfspr_i(in_vec[52:52]),
    .ctrl_op_mul_i(in_vec[51:51]),
    .decode_rf_wb_i(in_vec[50:50]),
    .decode_op_alu_i(in_vec[49:49]),
    .decode_op_setflag_i(in_vec[48:48]),
    .decode_op_jbr_i(in_vec[47:47]),
    .decode_op_jr_i(in_vec[46:46]),
    .decode_op_jal_i(in_vec[45:45]),
    .decode_op_bf_i(in_vec[44:44]),
    .decode_op_bnf_i(in_vec[43:43]),
    .decode_op_brcond_i(in_vec[42:42]),
    .decode_op_branch_i(in_vec[41:41]),
    .decode_op_lsu_load_i(in_vec[40:40]),
    .decode_op_lsu_store_i(in_vec[39:39]),
    .decode_op_lsu_atomic_i(in_vec[38:38]),
    .decode_lsu_length_i(in_vec[37:36]),
    .decode_lsu_zext_i(in_vec[35:35]),
    .decode_op_mfspr_i(in_vec[34:34]),
    .decode_op_mtspr_i(in_vec[33:33]),
    .decode_op_rfe_i(in_vec[32:32]),
    .decode_op_add_i(in_vec[31:31]),
    .decode_op_mul_i(in_vec[30:30]),
    .decode_op_mul_signed_i(in_vec[29:29]),
    .decode_op_mul_unsigned_i(in_vec[28:28]),
    .decode_op_div_i(in_vec[27:27]),
    .decode_op_div_signed_i(in_vec[26:26]),
    .decode_op_div_unsigned_i(in_vec[25:25]),
    .decode_op_shift_i(in_vec[24:24]),
    .decode_op_ffl1_i(in_vec[23:23]),
    .decode_op_movhi_i(in_vec[22:22]),
    .decode_op_ext_i(in_vec[21:21]),
    .decode_op_msync_i(in_vec[20:20]),
    .decode_op_fpu_i(in_vec[19:12]),
    .decode_opc_insn_i(in_vec[11:6]),
    .decode_except_ibus_err_i(in_vec[5:5]),
    .decode_except_itlb_miss_i(in_vec[4:4]),
    .decode_except_ipagefault_i(in_vec[3:3]),
    .decode_except_illegal_i(in_vec[2:2]),
    .decode_except_syscall_i(in_vec[1:1]),
    .decode_except_trap_i(in_vec[0:0]),
    .execute_predicted_flag_o(out_vec[258:258]),
    .execute_mispredict_target_o(out_vec[257:226]),
    .execute_opc_alu_o(out_vec[225:222]),
    .execute_opc_alu_secondary_o(out_vec[221:218]),
    .execute_imm16_o(out_vec[217:202]),
    .execute_immediate_o(out_vec[201:170]),
    .execute_immediate_sel_o(out_vec[169:169]),
    .execute_adder_do_sub_o(out_vec[168:168]),
    .execute_adder_do_carry_o(out_vec[167:167]),
    .execute_immjbr_upper_o(out_vec[166:157]),
    .execute_rfd_adr_o(out_vec[156:152]),
    .execute_rf_wb_o(out_vec[151:151]),
    .execute_op_alu_o(out_vec[150:150]),
    .execute_op_setflag_o(out_vec[149:149]),
    .execute_op_jbr_o(out_vec[148:148]),
    .execute_op_jr_o(out_vec[147:147]),
    .execute_op_jal_o(out_vec[146:146]),
    .execute_op_brcond_o(out_vec[145:145]),
    .execute_op_branch_o(out_vec[144:144]),
    .execute_op_lsu_load_o(out_vec[143:143]),
    .execute_op_lsu_store_o(out_vec[142:142]),
    .execute_op_lsu_atomic_o(out_vec[141:141]),
    .execute_lsu_length_o(out_vec[140:139]),
    .execute_lsu_zext_o(out_vec[138:138]),
    .execute_op_mfspr_o(out_vec[137:137]),
    .execute_op_mtspr_o(out_vec[136:136]),
    .execute_op_rfe_o(out_vec[135:135]),
    .execute_op_add_o(out_vec[134:134]),
    .execute_op_mul_o(out_vec[133:133]),
    .execute_op_mul_signed_o(out_vec[132:132]),
    .execute_op_mul_unsigned_o(out_vec[131:131]),
    .execute_op_div_o(out_vec[130:130]),
    .execute_op_div_signed_o(out_vec[129:129]),
    .execute_op_div_unsigned_o(out_vec[128:128]),
    .execute_op_shift_o(out_vec[127:127]),
    .execute_op_ffl1_o(out_vec[126:126]),
    .execute_op_movhi_o(out_vec[125:125]),
    .execute_op_ext_o(out_vec[124:124]),
    .execute_op_bf_o(out_vec[123:123]),
    .execute_op_bnf_o(out_vec[122:122]),
    .execute_op_msync_o(out_vec[121:121]),
    .execute_op_fpu_o(out_vec[120:113]),
    .execute_jal_result_o(out_vec[112:81]),
    .execute_opc_insn_o(out_vec[80:75]),
    .decode_branch_o(out_vec[74:74]),
    .decode_branch_target_o(out_vec[73:42]),
    .execute_except_ibus_err_o(out_vec[41:41]),
    .execute_except_itlb_miss_o(out_vec[40:40]),
    .execute_except_ipagefault_o(out_vec[39:39]),
    .execute_except_illegal_o(out_vec[38:38]),
    .execute_except_ibus_align_o(out_vec[37:37]),
    .execute_except_syscall_o(out_vec[36:36]),
    .execute_except_trap_o(out_vec[35:35]),
    .pc_execute_o(out_vec[34:3]),
    .decode_valid_o(out_vec[2:2]),
    .decode_bubble_o(out_vec[1:1]),
    .execute_bubble_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 243'h75f256cef1dba90fe6c195d015820d850282b8ae05c386dd418adc6cdbf2f;
    stim[1] = 243'h66e28162ad0cdf901d8863eb3d4300c91a7ffd6a324d37c83a82d67d66b8c;
    stim[2] = 243'h213ab7241a30629a1f9f0a4fcde1fec9e6689e99f89617afe53418bcbf226;
    stim[3] = 243'h3191dc113ef240464c555cb668cbda2bb3b1b7f8553e2b16652c35143615b;
    stim[4] = 243'h25c31be587e5161fb6e013e601b337bf33c43ee320a3017bfc4b189735a20;
    stim[5] = 243'h291ea42cee189ff7aed6b56439e7e57a6ecd4982a375fabd3ab61b99e8d07;
    stim[6] = 243'h3e14e425ebd1e8b3926f034e9b436ddf7435a658e71e494c8f000b0146945;
    stim[7] = 243'h1f86217c4f1cb6551509af65b705c8b33ef3f1195d2d02bc626a6ff24a258;
    stim[8] = 243'h35439d457509e8da6410094e17a08997fcffab7d02df60db0c27c53c96b69;
    stim[9] = 243'h160fc88072a67b49fda28fff9cf5acb0bb548caf0f516411c4e23a6f360f7;
    stim[10] = 243'h215eabca1ef35aba8914d3aada34e9f60974739cc8b592a8da8a141047ffe;
    stim[11] = 243'h0676dfb54017fc574beae9f7138acf36ed032b15a5b480450f1f2f733e3a3;
    stim[12] = 243'h00e2a70e5318859f9977c5289c7a0813f2f1a9ac3a5af0d5cde0eb9055edf;
    stim[13] = 243'h0001328a90ea6457f3a8b232fa3e44f43631109fe000f9cff79b1545d5bd4;
    stim[14] = 243'h24d2c99658129fbfc87d58a029e7621627867e3f2a28c651da3f12e826864;
    stim[15] = 243'h71dd69e1874b6e43bf1b51cb26d51252f95846b6b64699ce1150ffe97ae2a;
    stim[16] = 243'h23fe94bb7c3b1f5c793036dd13d1efddf3ae119463c05a0520fab6a53a0f4;
    stim[17] = 243'h098479fe991bf5a9dda3adab1c03e7429742a9286e56d3dccec0726fd8c36;
    stim[18] = 243'h0f31963029e02371c613befca3cbed65054beba0ef08ffb11d28fef0ef63a;
    stim[19] = 243'h3a740f2544b2bf80781445f425849aece2886ea29b2cdadeee66e78699532;
    stim[20] = 243'h2ab6d7f2727f7e38ba885f82fd4b10b8a8af6fb4a69aed17316c104411402;
    stim[21] = 243'h0a53577e79355c7f7744104cc0c5c2e41aa0c4cef19662d8514d045bb7a43;
    stim[22] = 243'h0667e789cd8fbb2201cc0a8128e31d7b6add4a6910287a3d9416bf6fca7fe;
    stim[23] = 243'h169e4dc6219433e3130183b1dbe247085d07c0a213d8295c446209da463a5;
    stim[24] = 243'h2a259600180b30fb550c77f8294b122f2e2ac8ac02271eb4282dd7de8ae23;
    stim[25] = 243'h29f2ab2e7dab9528a6a8afe8c8c9175596ee222f45a60fcde5347073afb27;
    stim[26] = 243'h13a0e50eb1f0b93049e92ec967928b48cb09137204544b344df3c557385ec;
    stim[27] = 243'h1aec5897169883b09087a168a966568d41d3da4242f19dca9201f97246326;
    stim[28] = 243'h2062fcfffdbe7a8fd4eef3a6bc5aa63382b203ffae28eb590d1f1a33099d6;
    stim[29] = 243'h191d8d256dfd9e914b6d232c03a66db7d09518218064e308ffc92705b48b1;
    stim[30] = 243'h0ec92cdeddc9b8ee65e6b4ad4f69770724aaedb91bb178dc33ca8bbb2b30e;
    stim[31] = 243'h2aa1de697592ebcc5ffd82cf148cd0b1ede5f63bbccf3b3f799b41ecaade6;
    stim[32] = 243'h15c296c3aab495a06c1ae382c3251187cd2a40b44162f53559fd3c561b979;
    stim[33] = 243'h24e1d8c8629ae306f5f4253c31a1adba3e8bd575ea41575fd8b3c2b60745d;
    stim[34] = 243'h1d90709be69fd5f80f363f63e1c901d7c5f0c60bda0f78e82d22a68ecab57;
    stim[35] = 243'h189db3f22c647da050dd50a48d6df69cab04a89872228d27dbd13a1e9206c;
    stim[36] = 243'h29678d55d8caf7a427a8ecccdf6264cc6d426c0021a2a03c44ae42c009aa8;
    stim[37] = 243'h25371d91ea1d51105577369ee2eb7edccbef0ca99280a9234c9a820b5a55d;
    stim[38] = 243'h1f942620279079b74c9464082d87c536437f7eb15b361ccc429d1d8aaa6ae;
    stim[39] = 243'h2db11bcc003c2bb1ce491d871eec348a70468048a93ddf7fcd5f2b197a49f;
    stim[40] = 243'h3ee2645ba558d8bfb1d9066dcd89d61896f77533b5825b5384f983d2bfc60;
    stim[41] = 243'h27aee0c956017b09c6945039f6278795617390a8a4ffe9a8f939281558a37;
    stim[42] = 243'h037e75a4989b0809ccbb054f423735915a696e264ba66e135623f0913a8ca;
    stim[43] = 243'h67f2a9999aae652c398a470446dfbc09839358d939c9dab3c366344426a86;
    stim[44] = 243'h127a1f6aa10f375a3a1cbf841a65c6f539ed7153d13e90ca8d9ef60bbad76;
    stim[45] = 243'h06eb5647b94856b3cadcf542b8dff0523f196ab4206721f6f2fda3375d15b;
    stim[46] = 243'h337cf2a87c5dff2491b977a04d776a07504c09a89eb19bcff6192eeb06598;
    stim[47] = 243'h036f81158435d4e72eb25d4ec8c9da12003bdc0aa3bb2a04af72e35f35e3a;
    stim[48] = 243'h18fd8764dfdcc1aeae574240ed8d8dda13555116ec051522f738230499e44;
    stim[49] = 243'h194b63601b60eb7126339aaa8f8e8396f90afb321a0874aae2c003968c773;
    stim[50] = 243'h2a1fd6f005a0cdbee111305230cfdcd409c60e58ef550381d482d0b1638aa;
    stim[51] = 243'h73711bd0804adc9d23f4df4b41614aa5ba5f8fceab5185fea631c0e76be34;
    stim[52] = 243'h2b92274e1d6a48f569a273e2c9da831c1a21fedc924c416de6afb9480c0ba;
    stim[53] = 243'h123f3b386b2a75a2f4816b8b87ad1ac468f612339b1c1399a5117b68bd800;
    stim[54] = 243'h3128265d5c823c3deb533eb4b7958ab9987edcb74f4f0b1e6f73be376bc28;
    stim[55] = 243'h0b7ef8ba83509cad00bc2281b350f48494b4522e6a0f1ddb783b76be35103;
    stim[56] = 243'h1769f9513bcc0704be2b0d9b9f52d0ed13c97ac746591d5754cc2862d4792;
    stim[57] = 243'h189a1f4a690a4cd72e1d01c0e3c2d1f9934bf5ea0c97e6b1d3fc59e0c6fb4;
    stim[58] = 243'h068bd9df8f2b9eb4ff72cd1b4d82c915a937966dcf2b749412870229f5c65;
    stim[59] = 243'h254dda5e1b14d58099e06fc336703d44b742de7b3cef3043488a8a26905e0;
    stim[60] = 243'h3f0dfdaaa5c6eade40aaf9f2f0e11bb14df9ac796f614ec797852a1c6fb0d;
    stim[61] = 243'h3ee9951f6befd8e65021eba52a20dec28213990d23d09a1f7f9997eecbfc0;
    stim[62] = 243'h2e97d2084d70139f5013a36047dad599941505351a7571261be475d2a76e3;
    stim[63] = 243'h2e42443e8fe7e642d3e04d368374894dd6c50ef4c74508bdf3a204feaa769;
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
      expv[0] = 259'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 259'hxxxxxxxxxc106c281415c5602e100140000015f256cfe28e8e62de4057c95b3ba;
      expv[2] = 259'hxxxxxxxxxa180648d3ffeb4192600140000006e28163a2b460c534001b8a058aa;
      expv[3] = 259'hxxxxxxxxxf0ff64f3344f4c7c4b000000000013ab72502bde4808ca504eadc906;
      expv[4] = 259'hxxxxxxxxx65ed15d9d8dbfc2a9f0000000001191dc1222cc089ec219c6477044e;
      expv[5] = 259'h0b8637cd0d99bdf99e21f70105100188000005c31be68290cb4508e0170c6f967;
      expv[6] = 259'h0b8637cd0f3f2bd3766a4c051ba001000000091ea42de2bbc63606c5a47a90b3c;
      expv[7] = 259'h0b8637cd1a1b6efba1ad32c738f0000000001e14e426e29e396caa04f8539097c;
      expv[8] = 259'h0b8637cd1a1b6efba1ad32c738f0000000001e14e426e2ea924bbcc4f8539097a;
      expv[9] = 259'h0b8637cd3d044cbfe7fd5be016f001c0000015439d4662bb451fff2ad50e7515d;
      expv[10] = 259'h0b8637cd3d044cbfe7fd5be016f001c0000015439d466281dff4d22ad50e7515a;
      expv[11] = 259'h0b8637cd11a74fb04ba39ce645a001000000015eabcb02cb841950bd057aaf284;
      expv[12] = 259'h0b8637cd11a74fb04ba39ce645a001000000015eabcb02a6310b3f3d057aaf280;
      expv[13] = 259'h0b8637cd11a74fb04ba39ce645a001000000015eabcb02a1d4c8affd057aaf280;
      expv[14] = 259'h0b8637cd11a74fb04ba39ce645a001000000015eabcb028a4e7f6ebd057aaf282;
      expv[15] = 259'h0b8637cd0f3b10b13c33f1e151400180000004d2c997428e96dc8764134b26596;
      expv[16] = 259'h2294760d36a89297cac235a5b2300040000011dd69e282b8763eb8c04775a7862;
      expv[17] = 259'h498c6771de8f7eef9d708ca31e000148000003fe94bc6294c270e5340ffa52edd;
      expv[18] = 259'h498c6771de8f7eef9d708ca31e000140000003fe94bc62de1faa0c740ffa52ed8;
      expv[19] = 259'h498c6771de8f7eef9d708ca31e000140000003fe94bc62c9657f00f40ffa52ed8;
      expv[20] = 259'h34e81e4cac24d76714437514d96df373c3001a740f264a3510bf05f369d03c956;
      expv[21] = 259'h556dafe6ea5885c5457b7da534d0003000000ab6d7f362b26ab8fec12adb5fc9c;
      expv[22] = 259'h556dafe6ea5885c5457b7da534d0003000000ab6d7f3629b1f7644012adb5fc98;
      expv[23] = 259'h556dafe6ea5885c5457b7da534d0003000000ab6d7f362832867c6012adb5fc98;
      expv[24] = 259'h556dafe6ea5885c5457b7da534d0003000000ab6d7f36294538e45012adb5fc9a;
      expv[25] = 259'h556dafe6ca58917971564560113000f000000a25960102bb572a5161a89658006;
      expv[26] = 259'h556dafe6c648baacb77111622d300030000009f2ab2f62e3e17260a5a7caacb9c;
      expv[27] = 259'h556dafe6c648baacb77111622d300030000009f2ab2f62ad31076125a7caacb98;
      expv[28] = 259'h556dafe6c648baacb77111622d300030000009f2ab2f62bf7e4ec5e5a7caacb9a;
      expv[29] = 259'h556dafe6e2d5319c15901fe5714001b000000062fd00e2f03ce800d5018bf3ffc;
      expv[30] = 259'h556dafe6e2d5319c15901fe5714001b000000062fd00e2bb9371dcd5018bf3ff8;
      expv[31] = 259'h556dafe6e2d5319c15901fe5714001b000000062fd00e2d43756e8d5018bf3ff8;
      expv[32] = 259'h556dafe6e466858f6f2fb1dde67f0da0f6c00aa1de6a7b95692b40e72a8779a5c;
      expv[33] = 259'h556dafe6e466858f6f2fb1dde67f0da0f6c00aa1de6a7bc96ce747e72a8779a58;
      expv[34] = 259'h556dafe6cd0d6dd1f45eabaf520b19e15b4004e1d8c968cd3fabf01e93876321c;
      expv[35] = 259'h556dafe6cd0d6dd1f45eabaf520b19e15b4004e1d8c968b30426b75e938763218;
      expv[36] = 259'h556dafe6cd0d6dd1f45eaba7520001e0000004e1d8c962b195ef485e93876321a;
      expv[37] = 259'h556dafe6fb1326636a1360010d100120000009678d56c2d43aa220a8259e35574;
      expv[38] = 259'h556dafe6d75bf6e65f78654c94098d41056005371d92ea9928c8105e94dc7647c;
      expv[39] = 259'h556dafe6d75bf6e65f78654494000140000005371d92e2807857639e94dc76478;
      expv[40] = 259'h5b62379a3761a4538234024549e0018000000db11bcd028ab1b17f5db6c46f304;
      expv[41] = 259'h3dc4c8b96c4eb0c4b7bba985ac1000c000001ee2645ca2cdf1b284a07b89916ec;
      expv[42] = 259'h3dc4c8b9713c3cab0b9c854527ff1c940aa007aee0ca5471361013b79ebb83254;
      expv[43] = 259'h3dc4c8b9713c3cab0b9c854527ff1c940aa007aee0ca54355cca58779ebb83252;
      expv[44] = 259'h10cd4ab436fde04c1c9ac6c1ce400100000007f2a99a82a438f7b3401fcaa6660;
      expv[45] = 259'h10cd4ab436fde04c1c9ac6c1ce400100000007f2a99a82b290ad67801fcaa6660;
      expv[46] = 259'h10cd4ab436fde04c1c9ac6c1ce400100000007f2a99a82b8bbfe49001fcaa6660;
      expv[47] = 259'h10cd4ab42bbb503a82604d44f58000800000137cf2a962856d3d6d184df3caa1c;
      expv[48] = 259'h10cd4ab42bbb503a82604d44f58000800000137cf2a962bfb9835d584df3caa18;
      expv[49] = 259'h10cd4ab42bbb503a82604d44f58000800000137cf2a962b6c1d6e2584df3caa18;
      expv[50] = 259'h10cd4ab42bbb503a82604d44f58000800000137cf2a962cb419b7dd84df3caa1a;
      expv[51] = 259'h10cd4ab4067ee6a04e3072c77aa0014800000a1fd6f102c7e9be96ab287f5bc05;
      expv[52] = 259'h10cd4ab40b0a552dd2fc7e655a8000c0000013711bd182bad491eac04dc46f422;
      expv[53] = 259'h10cd4ab40ed418e0d10ff6e4926001c000000b92274f02d654eb45f92e489d384;
      expv[54] = 259'h10cd4ab40ed418e0d10ff6e4926001c000000b92274f02e38dfe11b92e489d382;
      expv[55] = 259'h62504cbcbcac55ccc3f6e5a27a7001c800001128265e42d8a610052a44a099755;
      expv[56] = 259'h62504cbcbcac55ccc3f6e5a27a7001c800001128265e42bc561b372a44a099751;
      expv[57] = 259'h62504cbcbcac55ccc3f6e5a27a7001c000001128265e42921499ae6a44a099750;
      expv[58] = 259'h62504cbcbcac55ccc3f6e5a27a7001c000001128265e429e573d69ea44a099750;
      expv[59] = 259'h62504cbcbcac55ccc3f6e5a27a7001c000001128265e42cb8ebc642a44a099750;
      expv[60] = 259'h62504cbcb381ea25ba16f3d9e77905451340054dda5f0bcb8dd5bca0153769784;
      expv[61] = 259'h62504cbc8708dd8a6fcd63cb7b02c2950ec01f0dfdabb62043d74a4efc37f6aae;
      expv[62] = 259'h62504cbc9106f614109cc8611e8000d000001ee9952062dd98fec3807ba6547de;
      expv[63] = 259'h1d98fec3bed6accca0a829a0d3a0000800000e97d20942a7c09a6d23ba5f48215;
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
