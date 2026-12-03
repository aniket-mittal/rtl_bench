// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 107;
  localparam OW = 110;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_bus_if_wb32 dut (
    .clk(clk),
    .rst(in_vec[106:106]),
    .cpu_adr_i(in_vec[105:74]),
    .cpu_dat_i(in_vec[73:42]),
    .cpu_req_i(in_vec[41:41]),
    .cpu_bsel_i(in_vec[40:37]),
    .cpu_we_i(in_vec[36:36]),
    .cpu_burst_i(in_vec[35:35]),
    .wbm_err_i(in_vec[34:34]),
    .wbm_ack_i(in_vec[33:33]),
    .wbm_dat_i(in_vec[32:1]),
    .wbm_rty_i(in_vec[0:0]),
    .cpu_err_o(out_vec[109:109]),
    .cpu_ack_o(out_vec[108:108]),
    .cpu_dat_o(out_vec[107:76]),
    .wbm_adr_o(out_vec[75:44]),
    .wbm_stb_o(out_vec[43:43]),
    .wbm_cyc_o(out_vec[42:42]),
    .wbm_sel_o(out_vec[41:38]),
    .wbm_we_o(out_vec[37:37]),
    .wbm_cti_o(out_vec[36:34]),
    .wbm_bte_o(out_vec[33:32]),
    .wbm_dat_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 107'h541ed42ef6989206d53816b4d01;
    stim[1] = 107'h73d31590cb1f5973e0aecea4a1e;
    stim[2] = 107'h7dee77bc94c386ad8b71aef8393;
    stim[3] = 107'h25dc78fbff7eb636bc4f59c855d;
    stim[4] = 107'h26aefbda06f4e704c99260f93d3;
    stim[5] = 107'h0ee427c2cba9e4bc395562a325d;
    stim[6] = 107'h00b8e8797f84bba6146b4b7fef8;
    stim[7] = 107'h0749b77c29fc915321504e4aa0d;
    stim[8] = 107'h0823b33127da1ec6378f6b0126c;
    stim[9] = 107'h2269ca036f2443a288b2d1d7c07;
    stim[10] = 107'h3b21524073cd7380ee5e1375a68;
    stim[11] = 107'h03c46f38af3ce117435560efb15;
    stim[12] = 107'h22c83ddd2215c33a8365e26424f;
    stim[13] = 107'h22ca4330b73cf11c4214af06735;
    stim[14] = 107'h0d0ed4419cf06ca7558244a94ed;
    stim[15] = 107'h016aa1981191c79c1ec074a7021;
    stim[16] = 107'h074e02ba060c7cd7cdd3e038739;
    stim[17] = 107'h17c92d6efd83254ccebdf30995a;
    stim[18] = 107'h085de9f3cecb463247919187c80;
    stim[19] = 107'h2128dcc3a32309e537d89c773f2;
    stim[20] = 107'h124b62c7f5c043b9c5ae70fad21;
    stim[21] = 107'h1730de73b635359512e7211cd61;
    stim[22] = 107'h2c7cc30e64089d8b17014ed453e;
    stim[23] = 107'h38283c277ff0839e62bbf1e797e;
    stim[24] = 107'h096b5865ba877937639523c32b5;
    stim[25] = 107'h02a76ded98df19160f351b15e82;
    stim[26] = 107'h4e70e49eed624c3c8f719aedafc;
    stim[27] = 107'h0e99263fedc95ae13b95374df44;
    stim[28] = 107'h31f8f88c089b37130df9f606f49;
    stim[29] = 107'h3ee5ab6becd8ba6588840c0fd53;
    stim[30] = 107'h25b3638452c0173906ae780f684;
    stim[31] = 107'h3aeba52a15db444727810e5d8d4;
    stim[32] = 107'h2419781d9011553f7583ab2de04;
    stim[33] = 107'h19280d2303b337ef05e2b4f5fe3;
    stim[34] = 107'h276581463c2c4d5f33a3e09a65b;
    stim[35] = 107'h01efdade2b3b09b87710ae89db5;
    stim[36] = 107'h00f3287882bcdf2df1306d28c79;
    stim[37] = 107'h0794e33f60a406cfe0ea6721852;
    stim[38] = 107'h133bbafe07f3ef7c318974eb982;
    stim[39] = 107'h0793542a6fc0d7f5394e079e833;
    stim[40] = 107'h1a0e9c661f45f4177eb2407836a;
    stim[41] = 107'h146ddddef582335d4669a77a944;
    stim[42] = 107'h28378f6d2a29a90d5f138af8a49;
    stim[43] = 107'h0ccd37b6832b72a9e7389800ed8;
    stim[44] = 107'h35f268e02c7512ccbcacf66ba97;
    stim[45] = 107'h21e496932c8bc5311b3abb19365;
    stim[46] = 107'h018dcba79b9cc57d17cdc587d67;
    stim[47] = 107'h15a46753d66dd1291a437afef4b;
    stim[48] = 107'h1182ec7c1069d43adb0c640fdb3;
    stim[49] = 107'h38ce188d1cfb01733410ccaa57a;
    stim[50] = 107'h199fce4a4e314784019dcd209b9;
    stim[51] = 107'h199ec4fca552eed4d0bb3aed30b;
    stim[52] = 107'h390332b9ca01131f76c531ee987;
    stim[53] = 107'h320d9b5f0db4acd74a954d9c343;
    stim[54] = 107'h33fd0117637775c5da660c12b38;
    stim[55] = 107'h2323d1feabb09221ba11577efd8;
    stim[56] = 107'h11acbfa12ce4ed4518d690a30e4;
    stim[57] = 107'h184a86a965e7b0a986e9114f37e;
    stim[58] = 107'h1c6fd07d64243cd921b15df5f0a;
    stim[59] = 107'h1375c4df3e2034d9ea94655eea3;
    stim[60] = 107'h0f924f334db0fc2a1014b39e250;
    stim[61] = 107'h2cc223b015ca0ec645b3ddf0ff8;
    stim[62] = 107'h231d197d9b1bcad52699598bc80;
    stim[63] = 107'h29a00d9791a518bfa2908bd53fe;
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
      expv[0] = 110'h1c0b5a680507b50bb2a0da62481b;
      expv[1] = 110'h17675250fcf4c56434002c7d65cf;
      expv[2] = 110'h38d77c1c9f7b9def2160530e1ab6;
      expv[3] = 110'h27ace42ae9771e3ef780fdfad8da;
      expv[4] = 110'h09307c9e99abbef681201bd39c13;
      expv[5] = 110'h2ab15192e3b909f0bf202ea792f0;
      expv[6] = 110'h35a5bff7c02e3a1e5280fe12ee98;
      expv[7] = 110'h2827255061d26ddf0420a7f2454c;
      expv[8] = 110'h07b580936208eccc46e09f687b18;
      expv[9] = 110'h1968ebe0389a7280d100bc910e8a;
      expv[10] = 110'h2f09bad34ec8549015c0cf35ce03;
      expv[11] = 110'h2ab077d8a0f11bce2060bcf3845d;
      expv[12] = 110'h32f1321278b20f77406088570cea;
      expv[13] = 110'h0a578339a8b290cc2040dcf3c471;
      expv[14] = 110'h012254a76343b51062a073c1b29d;
      expv[15] = 110'h203a5381005aa86603c046471e70;
      expv[16] = 110'h29f01c39c1d380ae81a01831f35f;
      expv[17] = 110'h1ef984cad5f24b5bb1c0f60c9533;
      expv[18] = 110'h08c8c3e402177a7cf0e03b2d18c9;
      expv[19] = 110'h2c4e3b9f984a3730eee08c8c2794;
      expv[20] = 110'h17387d690492d8b1f0a0d7010ee7;
      expv[21] = 110'h33908e6b05cc379ce240d8d4d654;
      expv[22] = 110'h00a76a29fb1f30c392e09022762c;
      expv[23] = 110'h1df8f3cbfe0a0f09dc40ffc20e79;
      expv[24] = 110'h0a91e195a25ad6196460ea1de4dd;
      expv[25] = 110'h1a8d8af410a9db7b61e0637c6458;
      expv[26] = 110'h38cd76d7e39c3927b1e0b58930f2;
      expv[27] = 110'h0a9ba6fa23a6498ff760b7256b84;
      expv[28] = 110'h3cfb037a4c7e3e2301a0226cdc4c;
      expv[29] = 110'h020607ea9fb96adaf100b362e996;
      expv[30] = 110'h173c07b4296cd8e110c04b005ce4;
      expv[31] = 110'h00872ec6aebae94a84e0576d111c;
      expv[32] = 110'h01d596f029065e076ea0404554fd;
      expv[33] = 110'h315a7aff164a0348c0a00eccdfbc;
      expv[34] = 110'h11f04d32d9d960518660f0b1357c;
      expv[35] = 110'h085744eda07bf6b786e0acec26e1;
      expv[36] = 110'h18369463c03cca1e2e200af37cb7;
      expv[37] = 110'h353390c291e538cfd40082901b3f;
      expv[38] = 110'h04ba75cc14ceeebf86201fcfbdf0;
      expv[39] = 110'h2703cf4191e4d50a9f20bf035fd4;
      expv[40] = 110'h19203c1b5683a71987c07d17d05d;
      expv[41] = 110'h34d3bd4a251b7777b0c0d608cd75;
      expv[42] = 110'h09c57c524a0de3db43e0a8a6a435;
      expv[43] = 110'h1c4c0076c3334dedace00cadcaa7;
      expv[44] = 110'h167b35d4bd7c9a380780b1d44b32;
      expv[45] = 110'h1d5d8c9b287925a4c360b22f14c4;
      expv[46] = 110'h26e2c3eb306372e9e2e06e7315f4;
      expv[47] = 110'h21bd7f7a556919d4f34059b744a4;
      expv[48] = 110'h063207ed9460bb1f036041a750eb;
      expv[49] = 110'h0866552bde3386234e8073ec05cc;
      expv[50] = 110'h0ee6904dc667f392902038c51e10;
      expv[51] = 110'h1d9d76985667b13f2200954bbb53;
      expv[52] = 110'h2298f74c3e40ccae76c028044c7d;
      expv[53] = 110'h0aa6ce1a1c8366d7c14036d2b35d;
      expv[54] = 110'h33060959ccff4045d3408dddd717;
      expv[55] = 110'h08abbf7ec8c8f47fa740aec24886;
      expv[56] = 110'h2b485187246b2fe84300b393b514;
      expv[57] = 110'h3488a79bf612a1aa50c0979ec2a6;
      expv[58] = 110'h18aefaf8571bf41f54209090f364;
      expv[59] = 110'h0a32af7514dd7137c540f880d367;
      expv[60] = 110'h0a59cf1283e493ccd20036c3f0a8;
      expv[61] = 110'h19eef87fcb3088ec00a057283b19;
      expv[62] = 110'h0cacc5e408c7465f64c06c6f2b54;
      expv[63] = 110'h0845ea9ffa680365ec40469462fe;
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
