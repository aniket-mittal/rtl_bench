// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 219;
  localparam OW = 183;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_execute_ctrl_cappuccino dut (
    .clk(clk),
    .rst(in_vec[218:218]),
    .padv_i(in_vec[217:217]),
    .padv_ctrl_i(in_vec[216:216]),
    .execute_except_ibus_err_i(in_vec[215:215]),
    .execute_except_itlb_miss_i(in_vec[214:214]),
    .execute_except_ipagefault_i(in_vec[213:213]),
    .execute_except_illegal_i(in_vec[212:212]),
    .execute_except_ibus_align_i(in_vec[211:211]),
    .execute_except_syscall_i(in_vec[210:210]),
    .lsu_except_dbus_i(in_vec[209:209]),
    .lsu_except_align_i(in_vec[208:208]),
    .lsu_except_dtlb_miss_i(in_vec[207:207]),
    .lsu_except_dpagefault_i(in_vec[206:206]),
    .execute_except_trap_i(in_vec[205:205]),
    .pipeline_flush_i(in_vec[204:204]),
    .op_mul_i(in_vec[203:203]),
    .op_lsu_load_i(in_vec[202:202]),
    .op_lsu_store_i(in_vec[201:201]),
    .op_lsu_atomic_i(in_vec[200:200]),
    .lsu_length_i(in_vec[199:198]),
    .lsu_zext_i(in_vec[197:197]),
    .op_msync_i(in_vec[196:196]),
    .op_mfspr_i(in_vec[195:195]),
    .op_mtspr_i(in_vec[194:194]),
    .alu_valid_i(in_vec[193:193]),
    .lsu_valid_i(in_vec[192:192]),
    .msync_stall_i(in_vec[191:191]),
    .op_jr_i(in_vec[190:190]),
    .op_jal_i(in_vec[189:189]),
    .op_rfe_i(in_vec[188:188]),
    .alu_result_i(in_vec[187:156]),
    .adder_result_i(in_vec[155:124]),
    .rfb_i(in_vec[123:92]),
    .execute_jal_result_i(in_vec[91:60]),
    .flag_set_i(in_vec[59:59]),
    .flag_clear_i(in_vec[58:58]),
    .carry_set_i(in_vec[57:57]),
    .carry_clear_i(in_vec[56:56]),
    .overflow_set_i(in_vec[55:55]),
    .overflow_clear_i(in_vec[54:54]),
    .fpcsr_i(in_vec[53:42]),
    .fpcsr_set_i(in_vec[41:41]),
    .pc_execute_i(in_vec[40:9]),
    .execute_rf_wb_i(in_vec[8:8]),
    .execute_rfd_adr_i(in_vec[7:3]),
    .execute_bubble_i(in_vec[2:2]),
    .ctrl_mfspr_ack_i(in_vec[1:1]),
    .ctrl_mtspr_ack_i(in_vec[0:0]),
    .ctrl_rf_wb_o(out_vec[182:182]),
    .wb_rf_wb_o(out_vec[181:181]),
    .ctrl_rfd_adr_o(out_vec[180:176]),
    .wb_rfd_adr_o(out_vec[175:171]),
    .ctrl_alu_result_o(out_vec[170:139]),
    .ctrl_lsu_adr_o(out_vec[138:107]),
    .ctrl_rfb_o(out_vec[106:75]),
    .ctrl_flag_set_o(out_vec[74:74]),
    .ctrl_flag_clear_o(out_vec[73:73]),
    .ctrl_carry_set_o(out_vec[72:72]),
    .ctrl_carry_clear_o(out_vec[71:71]),
    .ctrl_overflow_set_o(out_vec[70:70]),
    .ctrl_overflow_clear_o(out_vec[69:69]),
    .ctrl_fpcsr_o(out_vec[68:57]),
    .ctrl_fpcsr_set_o(out_vec[56:56]),
    .pc_ctrl_o(out_vec[55:24]),
    .ctrl_op_mul_o(out_vec[23:23]),
    .ctrl_op_lsu_load_o(out_vec[22:22]),
    .ctrl_op_lsu_store_o(out_vec[21:21]),
    .ctrl_op_lsu_atomic_o(out_vec[20:20]),
    .ctrl_lsu_length_o(out_vec[19:18]),
    .ctrl_lsu_zext_o(out_vec[17:17]),
    .ctrl_op_msync_o(out_vec[16:16]),
    .ctrl_op_mfspr_o(out_vec[15:15]),
    .ctrl_op_mtspr_o(out_vec[14:14]),
    .ctrl_op_rfe_o(out_vec[13:13]),
    .ctrl_except_ibus_err_o(out_vec[12:12]),
    .ctrl_except_itlb_miss_o(out_vec[11:11]),
    .ctrl_except_ipagefault_o(out_vec[10:10]),
    .ctrl_except_ibus_align_o(out_vec[9:9]),
    .ctrl_except_illegal_o(out_vec[8:8]),
    .ctrl_except_syscall_o(out_vec[7:7]),
    .ctrl_except_dbus_o(out_vec[6:6]),
    .ctrl_except_dtlb_miss_o(out_vec[5:5]),
    .ctrl_except_dpagefault_o(out_vec[4:4]),
    .ctrl_except_align_o(out_vec[3:3]),
    .ctrl_except_trap_o(out_vec[2:2]),
    .execute_valid_o(out_vec[1:1]),
    .ctrl_valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 219'h5e06e27669fbc35069133d9dea470ed14197b434d775addb2d093a5;
    stim[1] = 219'h446cd3ed83712802633e109804a19ae9e95b7448a1c8983f6091b33;
    stim[2] = 219'h1a2298428c8f09cfd8745b8c9e8a6cd61b361896bde75a11e82cb7c;
    stim[3] = 219'h0b0410f269b51c91c1f1b4d5b474e5a126b2aa247b72208d9d37a2b;
    stim[4] = 219'h0653d07d56b81047c8c48b4cd2bb56dad69731b7f3c56da0632bd4e;
    stim[5] = 219'h2063e7dccbadbc4383c677ddf45ce91695bd3d0574615a50209d60b;
    stim[6] = 219'h09c28502e36f5369c59c8609c7653aa701c6b063f775f63410ea201;
    stim[7] = 219'h1e47c38079c14c3ca21ef69b33816dcb7c549080ff6da7e8180c1af;
    stim[8] = 219'h3c10ae0648f19355e5ceacd029b4fd6516de2cc688aab6f8f80d043;
    stim[9] = 219'h0da2ab961ff7a70e4d4ffc68db6417f040037eb7e2f2689e4ecd990;
    stim[10] = 219'h2fa390dffa9cee28ab8e229e528aec77c70ab47cb0044aa1a8b6ffa;
    stim[11] = 219'h1f3fc90e98480ad2d2117d405cae67d8bbf73d0b9d3a6f03a005763;
    stim[12] = 219'h0cd63d5e8b4a125118cf262a3d80c6e42133cdf495a66ed753206b0;
    stim[13] = 219'h2a65079b1f5b6e5eecf91a555cda76531aaafa11fe1d57f925d3965;
    stim[14] = 219'h20660a4e4bd22d7f98d6d3da7417a5ea89ee531e2af45d4b8c4eebe;
    stim[15] = 219'h31a47539d09aa1828fa5462911098d152aabf26adabd026c4afa357;
    stim[16] = 219'h2fab01d7dcef62ead0d18cceb42a3e26593624dbadeffce17ccebb5;
    stim[17] = 219'h0c7cd6a0b194ca4ae6934d2585c3ba69e19cb92f86d930056696d5e;
    stim[18] = 219'h234141bc1e6da6d1b9c32c2bfc605976e2a71d281729c37805e3404;
    stim[19] = 219'h3f1056ef097195a705bdb7a0a617b2f69e43b36b40982dc1d0c2cc5;
    stim[20] = 219'h090ecc1908f586f632356de018269e9dc3d3294d942f624a31ad1bb;
    stim[21] = 219'h38946f76c62c23de299f7995ee77b808435fb86f7845e4cabdc60ba;
    stim[22] = 219'h2046b774193f2d98bfb375ee289b917cd42403e10638e022f21f98e;
    stim[23] = 219'h181f22a8766d10f09ad22f59a911d9283adaceba7cfd4a5eb56b095;
    stim[24] = 219'h2dac3de3041b9a74d21312c4e53223c6fd9ae9b087e5da590e71938;
    stim[25] = 219'h358d317e41202b60974a253b8ab9133e97be25c28b8d8932c8f021f;
    stim[26] = 219'h0ecc7eb1858e7963c1578257841053839cbf081e30c550abef6f539;
    stim[27] = 219'h2154d40250d5a246f3d347dafe6ed8ab5beba602d36ae269353b9a7;
    stim[28] = 219'h1f928cf1d7bb67c2ea139a80bb912fa4e9a0231d30bd65fa7619a42;
    stim[29] = 219'h36b4a9cedd6435c404cac209cf3470342227fbe05a79bae6af3741a;
    stim[30] = 219'h3bd4a5a2416643b9fe2e51cd319b7ef2f2de21fee581e756808f60b;
    stim[31] = 219'h16c222dc3ad12c8ead377ba0b32d113a3221dfde284cbe44e6a81c5;
    stim[32] = 219'h00676f24cb3c3864f46eb4ab6964263149da605b2484e4e78bcf56a;
    stim[33] = 219'h12033969f4812f4d353214e1a56281b5d14dcf23c1416d1fc93f9a4;
    stim[34] = 219'h3e0e64228a5bf62a975241a4d0b0afbf2bb167fc5970ac24fd3c526;
    stim[35] = 219'h13fb1471af1a6f4724595d1d2e60df054798e36720addce8760c31c;
    stim[36] = 219'h32f8e162ad9ae2affad23db1f0b008b56e167db92290926d97979e3;
    stim[37] = 219'h1bfda72a64505dcc2f02c2d31b627f9a325e725dec231242bc9c685;
    stim[38] = 219'h07cb8420e6b7354380191503e59c24f1da1d804827bfe4f86095e7b;
    stim[39] = 219'h3759bde8d9ea15eb8a37b5ce688d8f8b93e5ceeafd62f486d665347;
    stim[40] = 219'h225ef1c6ce24ee0b1cc1e4988aadc48b29520417328646973da8813;
    stim[41] = 219'h0676ef3087d3fa68d102770ccf261757bb7a1cb984ab7c8aa1c223b;
    stim[42] = 219'h32c2cf5ecb8aca5a5a6bc4440c450d25ad5ed08658ca293eb59f32c;
    stim[43] = 219'h20ffe0eb8a08176e5102804bd57b88a7299683338e4cbe8a26e7c19;
    stim[44] = 219'h1d626bd0547fe87e48ad6234865af4f9245adbf1c886602125fc756;
    stim[45] = 219'h328f894d0df785ef19580ca9cd047d80508057a06232b8b82e5fe1b;
    stim[46] = 219'h2a3861732e12a5fe37912218aab1850ee86b27b8ac608078b1438e7;
    stim[47] = 219'h261db4ba7c4662f288c57c61d9072c7942f415be22ff77da53f2d09;
    stim[48] = 219'h004bae9d737ac73bc9b05c3caf34ca4459b57011d3c0f0ecd678225;
    stim[49] = 219'h3068d244e157aa608e6e9ba0d5f30afabfb4c1531d26c06f9f11e23;
    stim[50] = 219'h0153f663d3d3d6c3d8d06cbd2ddf7224fca82661c5b96aa3dc4b390;
    stim[51] = 219'h059efab1adff7eac7ce9d4ff1e2184649f5f5414c04f30df116afef;
    stim[52] = 219'h10939523daaa3ed1c0620e90416d6c00caeded45b489040c3812e8f;
    stim[53] = 219'h0c9a6779f3acc97b977384d14745fe5728544bcc0426fd6426b5399;
    stim[54] = 219'h123111e92c454b31f6438de488548e3e4f6238f051b034a4ef8fe07;
    stim[55] = 219'h155c4802ef228bc5f939f9ab9cbcad1070fd2fbefbd0b4e7f2503d5;
    stim[56] = 219'h3b80ce6a651df6400f39c08466240f7a1c4b6006ba72e5785304f11;
    stim[57] = 219'h3b49125b688eb9a9f313682a622e7df7d2b666331f4575ed0526c0d;
    stim[58] = 219'h259dab155199236bca5bc6cdc4b6e5c7d00e59661a3882a788823cd;
    stim[59] = 219'h03c786af897fe7e719c78e9ae13d954eabd2678f0b01201b614e885;
    stim[60] = 219'h06fa5e2b383aba316ff07847fecd313db5b7183646dbdb0c1bf0858;
    stim[61] = 219'h20f80a9f29a54075ca54cf704c35920e43924ee3ae7fd1e59fbc7e2;
    stim[62] = 219'h3a0d262798255dd35605d32de4e5ee85cf5a667a355cf7960d997b6;
    stim[63] = 219'h03aa49060a58c54330f1466c1bba22d13b3a5018b503a3faf4c6dc4;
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
      expv[0] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxx0000000001000x00x3;
      expv[2] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxx0000000001000x00x1;
      expv[3] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxx0000000001000x0043;
      expv[4] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxx0000000001000x0013;
      expv[5] = 183'hxxxxxxxxxxxxxxxxxxxxxxxxxxxx0000000001000x0011;
      expv[6] = 183'h01xx5d6de21c1e33beefa2e748b3a000d28104eb07c010;
      expv[7] = 183'h010e5d6de21c1e33beefa2e748b3a000d28104eb07c001;
      expv[8] = 183'h010e5d6de21c1e33beefa2e748b3a000d28104eb060001;
      expv[9] = 183'h0808b6f166372e7566814da7eb2c4000b7c7c0682e1809;
      expv[10] = 183'h0840b6f166372e7566814da7eb2c4000b7c7c0680e1841;
      expv[11] = 183'h5f463855a3e72e756682945763bd8000550d45b700e001;
      expv[12] = 183'h1ffe3855a3e72e756682945763bd8000550d45b7000001;
      expv[13] = 183'h1ffe3855a3e72e756682945763bd8000550d45b7000019;
      expv[14] = 183'h4cf8d557d08f2e756682e6d3b29fe000550d45b707a010;
      expv[15] = 183'h37644f7298f72e756683a0bd2f514000550d45b70a40d7;
      expv[16] = 183'h4abe84d50c147d2a3148884c68aec000550d45b7052351;
      expv[17] = 183'h5652c9b126dc7d2a314da151f1356000550d45b701e010;
      expv[18] = 183'h36b2c9b126dc7d2a314da151f1356000550d45b701e078;
      expv[19] = 183'h00b0f36d368dce19615fe302cbb0a000550d45b7018030;
      expv[20] = 183'h1804f21d9b582dedbd0530bd97b20000550d45b706fd09;
      expv[21] = 183'h18c4f21d9b582dedbd0530bd97b20000550d45b706fd30;
      expv[22] = 183'h17c21afdc3794cfbccaf73bdc043c0002655ee300f5218;
      expv[23] = 183'h51b8c9f96cc5fd9baf7144dc8be020002655ee30074094;
      expv[24] = 183'h1188c9f96cc5fd9baf7144dc8be020002655ee30060013;
      expv[25] = 183'h478fecd74d869098962729911e342000d2c8738c0dfb70;
      expv[26] = 183'h033cbdf12e14ba5129dc55c899f44000d2c8738c014033;
      expv[27] = 183'h031cbdf12e14ba5129dc55c899f44000d2c8738c014031;
      expv[28] = 183'h541adf5d30179e9a3ed7f376c55e8000d2c8738c04019b;
      expv[29] = 183'h74a2df5d30179e9a3ed7f376c55e8000d2c8738c040189;
      expv[30] = 183'h23a1113fdf002656104e79a381a2c000d73579ba09ce5b;
      expv[31] = 183'h011f96f10ff7f1728e698cdbf79720003ab4047b059798;
      expv[32] = 183'h010f96f10ff7f1728e698cdbf79720003ab4047b059783;
      expv[33] = 183'h010f96f10ff7f1728e698cdbf79720003ab4047b040003;
      expv[34] = 183'h010f96f10ff7f1728e698cdbf79720003ab4047b040003;
      expv[35] = 183'h44095d8b3fe4ba920d2685857dfac0003ab4047b641c37;
      expv[36] = 183'h04215d8b3fe4ba920d2685857dfac0003ab4047b040033;
      expv[37] = 183'h5c2370b3edcfd691ed8f858045a90000936cbcbc0146e8;
      expv[38] = 183'h1ce370b3edcfd691ed8f858045a90000936cbcbc000023;
      expv[39] = 183'h1ce370b3edcfd691ed8f858045a90000936cbcbc000023;
      expv[40] = 183'h48e6cf50af5c51bdae73446c7c5fe000936cbcbc0dc021;
      expv[41] = 183'h22414a9020b8e60f24c4556e2459800034b9ed4401c4bf;
      expv[42] = 183'h02114a9020b8e60f24c4556e2459800034b9ed4401c4dc;
      expv[43] = 183'h45156af68432d35e22206228692ac00034b9ed440f4684;
      expv[44] = 183'h03294cb4199a8814025eabdc453c6000f451373e60e000;
      expv[45] = 183'h03194cb4199a8814025eabdc453c6000f451373e60e040;
      expv[46] = 183'h03186fbc2f7a8814025e6823ec030000c5c172ff096003;
      expv[47] = 183'h1c1f43593dc1bc8910c5558c28756000c5c172ff617468;
      expv[48] = 183'h41e217a0adf4462be30ec83963c90000bed29f96048020;
      expv[49] = 183'h010a17a0adf4462be30ec83963c90000bed29f96040021;
      expv[50] = 183'h040f0abd53047374dd06af9857d0e000037cf88f0240e0;
      expv[51] = 183'h04270abd53047374dd06af9857d0e000037cf88f020023;
      expv[52] = 183'h04270abd53047374dd06af9857d0e000037cf88f02003b;
      expv[53] = 183'h04270abd53047374dd06af9857d0e000037cf88f020033;
      expv[54] = 183'h04270abd53047374dd06af9857d0e000037cf88f02002b;
      expv[55] = 183'h04270abd53047374dd06af9857d0e000037cf88f020021;
      expv[56] = 183'h04270abd53047374dd06af9857d0e000037cf88f02003b;
      expv[57] = 183'h4220e25b003079ce042331207bd5c0002bc298270e5701;
      expv[58] = 183'h011695b3319879ce04231173efb8e0002bc29827126001;
      expv[59] = 183'h590a8cc91b5e52de366e25b72e38c0002bc298272b2000;
      expv[60] = 183'h19ca8cc91b5e52de366e25b72e38c0002bc298270a0003;
      expv[61] = 183'h19ca8cc91b5e52de366e25b72e38c0002bc298270a0069;
      expv[62] = 183'h5cca1c92771e52de366a61ac907560008f2cfde30aa2eb;
      expv[63] = 183'h56e67ad333d2b02e996f272f7429a0008f2cfde3062021;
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
