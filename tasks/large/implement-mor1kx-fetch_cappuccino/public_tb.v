// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 225;
  localparam OW = 181;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_fetch_cappuccino dut (
    .clk(clk),
    .rst(in_vec[224:224]),
    .spr_bus_addr_i(in_vec[223:208]),
    .spr_bus_we_i(in_vec[207:207]),
    .spr_bus_stb_i(in_vec[206:206]),
    .spr_bus_dat_i(in_vec[205:174]),
    .ic_enable(in_vec[173:173]),
    .immu_enable_i(in_vec[172:172]),
    .supervisor_mode_i(in_vec[171:171]),
    .ibus_err_i(in_vec[170:170]),
    .ibus_ack_i(in_vec[169:169]),
    .ibus_dat_i(in_vec[168:137]),
    .padv_i(in_vec[136:136]),
    .padv_ctrl_i(in_vec[135:135]),
    .decode_branch_i(in_vec[134:134]),
    .decode_branch_target_i(in_vec[133:102]),
    .ctrl_branch_exception_i(in_vec[101:101]),
    .ctrl_branch_except_pc_i(in_vec[100:69]),
    .du_restart_i(in_vec[68:68]),
    .du_restart_pc_i(in_vec[67:36]),
    .decode_op_brcond_i(in_vec[35:35]),
    .branch_mispredict_i(in_vec[34:34]),
    .execute_mispredict_target_i(in_vec[33:2]),
    .pipeline_flush_i(in_vec[1:1]),
    .doing_rfe_i(in_vec[0:0]),
    .spr_bus_dat_ic_o(out_vec[180:149]),
    .spr_bus_ack_ic_o(out_vec[148:148]),
    .spr_bus_dat_immu_o(out_vec[147:116]),
    .spr_bus_ack_immu_o(out_vec[115:115]),
    .ic_hit_o(out_vec[114:114]),
    .ibus_req_o(out_vec[113:113]),
    .ibus_adr_o(out_vec[112:81]),
    .ibus_burst_o(out_vec[80:80]),
    .pc_decode_o(out_vec[79:48]),
    .decode_insn_o(out_vec[47:16]),
    .fetch_valid_o(out_vec[15:15]),
    .fetch_rfa_adr_o(out_vec[14:10]),
    .fetch_rfb_adr_o(out_vec[9:5]),
    .fetch_rf_adr_valid_o(out_vec[4:4]),
    .decode_except_ibus_err_o(out_vec[3:3]),
    .decode_except_itlb_miss_o(out_vec[2:2]),
    .decode_except_ipagefault_o(out_vec[1:1]),
    .fetch_exception_taken_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 225'h1f5f49469478ca0037693b82155d8f91db5f4f743856a43bc61780b6c;
    stim[1] = 225'h181825c7a12ec3fef467ef5b2b993af8912de5833bb95b1e31d8429ac;
    stim[2] = 225'h01bad38d6731162288a34203e4edf544c8cd49cab85600e3515f56c81;
    stim[3] = 225'h03549e5f7df5779446b1c6a32fec98974fa729de5fcc1af860dda605e;
    stim[4] = 225'h0c8d4c7726864b893564ee92b5e1c63de41af8d677ee7bc592089730a;
    stim[5] = 225'h0a33d8a84b7ed095562cdafcc69388e42d01ef581e248b6ca2ba6bc60;
    stim[6] = 225'h01422cb165aa9d7b7eea8afc0a7ee7986dab46d8232a99cdc42f5aca9;
    stim[7] = 225'h0714947ea67522ee0122de1e3b5167b9e543420a598950e0bfbd7f380;
    stim[8] = 225'h0abedb2b2af92a2c9cc262740463b73e4f91a9db4026ad6122554559e;
    stim[9] = 225'h040fe7608bcd512239cab8a86a4f0163e1bf2cb8e97c1934f059b666e;
    stim[10] = 225'h0899fffecee14c8428c19c0f4ce8147b0c483f061db893394b987c420;
    stim[11] = 225'h01979a55304ff7e27350125b14cbc2eaf8aef31f35a515682b36b1972;
    stim[12] = 225'h096860b3441860b8f8f20146b5d0bd07dffb0f1e388224b4a85c3d8d2;
    stim[13] = 225'h028cc3003d5eacf841539b9dff3f4d8963a381a586fd50a78999d753c;
    stim[14] = 225'h025f8f19074a73af70892bbac3af210102d5c33d877968f069a1b4159;
    stim[15] = 225'h0a77601724181794f468f50aa8d7ece5d5a047c419d55b01a7a3a8184;
    stim[16] = 225'h0227522e47f89dfaeeac482e1c33849dfc97d1ba0becc373b81b6bbb0;
    stim[17] = 225'h0372b11c57b8774271a1b2190c88fbc8751301029a32efeab6e8cad6b;
    stim[18] = 225'h08cbc15fc3e5054ea40af0241e327a19dad39eb35e5dbe0fbe549ada0;
    stim[19] = 225'h04590a57f0831fa299aba382d1734346bddb8dcf1d2bba2c72dc1fde7;
    stim[20] = 225'h0d6b03f349dfc188452d443df33b32d9b3aca9087e69569d428bd62d9;
    stim[21] = 225'h048cb09548545518a15257c919e67ef2cebe90874fd423966e0fae117;
    stim[22] = 225'h076f17f268fa59c712f99e4112743d06f096ddabda5c21250075e7cb6;
    stim[23] = 225'h0bf447dd1450d1f4499fc97dabccb760ef6c3d9d3fd4f54b0ba2b182c;
    stim[24] = 225'h09e0ee1ae0c3d88980b63901ca724dac3c784a67274777188db45a3c3;
    stim[25] = 225'h099064a62586f249497ff71ec4f0291e2b9595efbd8ba4ba00114739d;
    stim[26] = 225'h0faaabe516e191a5d75d8529d7a61d0b989a3d318e9927ae97f33f45b;
    stim[27] = 225'h0877bd788a5f4cd658c7441860e1d91ac39ef149bd0b14d4ca1d52217;
    stim[28] = 225'h085578b141c4ce14ac7364f4dcedc4b22cfe96aa6c548458058258b4b;
    stim[29] = 225'h0122d4b9ddfa1085aeba9ad2918974836ee62b1f490e5b6410ce373b7;
    stim[30] = 225'h02ff85a9eb97f26bf14d143ecbbdfc485bee1e48f56c65f46872ac686;
    stim[31] = 225'h0b1b521806cd387faf394900cead8cc41ecdc36b26f6b012bf70e4fcd;
    stim[32] = 225'h0373db5b72bfae5fef3389ced676f0bc7580deb869c5624d99b3d5e1e;
    stim[33] = 225'h00e75889ad2d5a4cf20ce615c435b57d9364dcbb8145aecfdc7e6c006;
    stim[34] = 225'h0a38f4392c954ab8a066012a252b6f476ba4c4123566e3aabb6ce5490;
    stim[35] = 225'h1181881f938f123e214a79edd1b450bb97be04dba4b2da0bd54504154;
    stim[36] = 225'h0359bf1baab9abb00800f6c69883962a81f1986dd854269ec48b78278;
    stim[37] = 225'h0fe4a953241b4dcc41b841049e4f605ce18aa1321420a0b1f31daef85;
    stim[38] = 225'h08147846d28f0d46d23becbfca7dd6fbef3ec035352d8288aaa5fe668;
    stim[39] = 225'h0c216d6b2c9c1ea3a7332d5f3d34deb3221135f89b124f637b997850f;
    stim[40] = 225'h0a48e3dfafdf750aa215b3c04514cd36aabd126d748583bde2d6372d8;
    stim[41] = 225'h0f77f0ba12a0f247459788a330ee8c560cc7202839fd507fb28ed6a2f;
    stim[42] = 225'h05d4ddecab707c75df9813a000cabb64fae10c75ad526b4a7e2c43b8e;
    stim[43] = 225'h0d981012701d47e7a0b923f12b30b9bf6bcb62ff3050bfda33e401a74;
    stim[44] = 225'h0cbe82cd1f14a706f10b8ae4c360ebdc4f18a5586bfb77762dda7f8bf;
    stim[45] = 225'h0fe3541e7d3143660b1f75050714da8c819198753c3a835817cc8e976;
    stim[46] = 225'h0663a7c71d2f233162f476237d06688baa4388949a15dd226850f66ac;
    stim[47] = 225'h0cba6b3139591af8a5e2670d413d55eb7d9a03e6d81f4630bad4c0f26;
    stim[48] = 225'h007ae62b2e01b2b91a1c9cd87023feb66aef19684e56982f7f276671f;
    stim[49] = 225'h01a8858c8d8e73d33b9e592e6935a8072aa97adaf79668dbf5149fcd8;
    stim[50] = 225'h03128b31547ef27cc98a16cfd87cd2bad4d076db9e02f39887d91b920;
    stim[51] = 225'h0b4da19175505e95d5c9777ee451210200ec5998fefc75f1ef7b84c86;
    stim[52] = 225'h0df5920b7fc7c3c105fab2d7cdcdee14d77dbcf1d716f182ee3cff4e5;
    stim[53] = 225'h0a310c0706346f4dde0eb38c3eebd39786addb76d386a69b42577c6ed;
    stim[54] = 225'h0cd9972b026950903d8752bf07665eec2302dfc335a3f7ca9592eac14;
    stim[55] = 225'h046042b818f488111cf0304060f295e4ed192b8d13110612eecc1359d;
    stim[56] = 225'h00be1c39fcf251fd89cb935b7e786e8d55eefd878b40f9e27fa13c883;
    stim[57] = 225'h00d0bbba0c5db7d139532a7f205fc8b14feac098b714c429492fee213;
    stim[58] = 225'h0db11c1d5ce9630db0c7c0d2904a9582464ee7bb69f956da8e62e0675;
    stim[59] = 225'h089747470f90b1204ab93457810c59b770e4991976e43d1d29e90a130;
    stim[60] = 225'h0e97a9dc0a360623d988f4ebbcf6b4f2d26772a762ebfdc5cbb12062e;
    stim[61] = 225'h0b4233cdbade824b05c4039b111ec5bcc75d04fca0abdde2b6704c985;
    stim[62] = 225'h081d426d74836ee658c43587e8a2cb4d714d8f7cf351c7d1e0b9a5beb;
    stim[63] = 225'h04cde2e4a116db77c688edcdfe14b7f7b725a682e7ff1e8a90e328787;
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
      expv[0] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx14000000xxx0;
      expv[2] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx14000000xxx0;
      expv[3] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx14000000xxx0;
      expv[4] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx14000000xxx0;
      expv[5] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx14000000xxx0;
      expv[6] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx140000004580;
      expv[7] = 181'h000000000xxxxxxxxxxxxxxxxxxxxxxxxx140000005d50;
      expv[8] = 181'h000000000xxxxxxxxxxxxxxxxx10bd6b2a14000000dd58;
      expv[9] = 181'h000000000xxxxxxxxxxxxxxxxx8ed459ee140000005d41;
      expv[10] = 181'h000000000xxxxxxxxxxxxxxxxx8ed459ee140000005d40;
      expv[11] = 181'h000000000xxxxxxxxxxxxxxxxx8ed459ee140000005d40;
      expv[12] = 181'h000000000xxxxxxxxxxxxxxxxx8ed459ee140000005d40;
      expv[13] = 181'h000000000xxxxxxxxxxxxxxxxx8ed459ee140000001e58;
      expv[14] = 181'h000000000xxxxxxxxxxxxxxxxx35a51568140000009e50;
      expv[15] = 181'h000000000xxxxxxxxxxxxxxxxx35a51568140000001e40;
      expv[16] = 181'h000000000xxxxxxxxxxxxxxxxx35a51568140000001e40;
      expv[17] = 181'h000000000xxxxxxxxxxxxxxxxx35a51568140000001e50;
      expv[18] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000001e48;
      expv[19] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000001e40;
      expv[20] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000001e40;
      expv[21] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000001e40;
      expv[22] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000002a40;
      expv[23] = 181'h000000000xxxxxxxxxxxxxxxxx877968f0140000005f30;
      expv[24] = 181'h000000000xxxxxxxxxxxxxxxxxda5c212514000000df20;
      expv[25] = 181'h000000000xxxxxxxxxxxxxxxxxda5c2125140000005f20;
      expv[26] = 181'h000000000xxxxxxxxx4e8eee30da5c2125140000000000;
      expv[27] = 181'h000000000xxxxxxxxx4e8eee30da5c2125140000006bb0;
      expv[28] = 181'h000000000xxxxxxxxx4e8eee308e9927ae140000006bb1;
      expv[29] = 181'h000000000xxxxxxxxx4e8eee30bd0b14d4140000006ba8;
      expv[30] = 181'h000000000xxxxxxxxx6e76e258bd0b14d4140000006ba0;
      expv[31] = 181'h000000000xxxxxxxxx6e76e258bd0b14d41400000029a0;
      expv[32] = 181'h000000000xxxxxxxxx6e76e258bd0b14d41400000029a0;
      expv[33] = 181'h000000000xxxxxxxxx6e76e258bd0b14d41400000029b8;
      expv[34] = 181'h000000000xxxxxxxxx6e76e25826f6b0121400000029a0;
      expv[35] = 181'h000000000xxxxxxxxx6e76e25826f6b0121400000029a8;
      expv[36] = 181'h000000000xxxxxxxxx6e76e25826f6b0121400000029a0;
      expv[37] = 181'h000000000xxxxxxxxx6e76e25826f6b0121400000029a0;
      expv[38] = 181'h000000000xxxxxxxxx6e76e25826f6b0121400000029b0;
      expv[39] = 181'h000000000xxxxxxxxx6e76e258cc76bbe114000000a9b1;
      expv[40] = 181'h000000000xxxxxxxxx6e76e258cc76bbe11400000029a8;
      expv[41] = 181'h000000000xxxxxxxxx6e76e258cc76bbe11400000029a0;
      expv[42] = 181'h000000000xxxxxxxxx6e76e258cc76bbe11400000029a0;
      expv[43] = 181'h000000000xxxxxxxxx6e76e258cc76bbe11400000029b0;
      expv[44] = 181'h000000000xxxxxxxxx6e76e258ad526b4a14000000a9a1;
      expv[45] = 181'h000000000xxxxxxxxx6e76e258ad526b4a1400000029a8;
      expv[46] = 181'h000000000xxxxxxxxx6e76e258ad526b4a1400000029a0;
      expv[47] = 181'h000000000xxxxxxxxx6e76e258ad526b4a1400000029a8;
      expv[48] = 181'h000000000xxxxxxxxx6e76e258ad526b4a1400000029b0;
      expv[49] = 181'h000000000xxxxxxxxx6e76e2583c3a83581400000029a9;
      expv[50] = 181'h000000000xxxxxxxxx6e76e2583c3a83581400000029a0;
      expv[51] = 181'h000000000xxxxxxxxx6e76e2583c3a83581400000029b0;
      expv[52] = 181'h000000000xxxxxxxxx6e76e2589e02f3981400000029a9;
      expv[53] = 181'h000000000xxxxxxxxxxxxxxxxx9e02f3981400000029a0;
      expv[54] = 181'h000000000xxxxxxxxxxxxxxxxx9e02f3981400000041d8;
      expv[55] = 181'h000000000xxxxxxxxxxxxxxxxxc356edbb14000000c1c0;
      expv[56] = 181'h000000000xxxxxxxxxxxxxxxxxc356edbb14000000c1c0;
      expv[57] = 181'h000000000xxxxxxxxxxxxxxxxxc356edbb140000000010;
      expv[58] = 181'h000000000xxxxxxxxxxxxxxxxx8b40f9e2140000002a78;
      expv[59] = 181'h000000000xxxxxxxxxxxxxxxxx24bfb88414000000aa61;
      expv[60] = 181'h000000000xxxxxxxxxxxxxxxxx24bfb884140000002a60;
      expv[61] = 181'h000000000xxxxxxxxxxxxxxxxx24bfb884140000003110;
      expv[62] = 181'h000000000xxxxxxxxxxxxxxxxx62ebfdc51ecc47a7b100;
      expv[63] = 181'h000000000xxxxxxxxxxxxxxxxx62ebfdc5140000003108;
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
