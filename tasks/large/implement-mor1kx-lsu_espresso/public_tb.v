// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 109;
  localparam OW = 106;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_lsu_espresso dut (
    .clk(clk),
    .rst(in_vec[108:108]),
    .padv_fetch_i(in_vec[107:107]),
    .lsu_adr_i(in_vec[106:75]),
    .rfb_i(in_vec[74:43]),
    .op_lsu_load_i(in_vec[42:42]),
    .op_lsu_store_i(in_vec[41:41]),
    .lsu_length_i(in_vec[40:39]),
    .lsu_zext_i(in_vec[38:38]),
    .exception_taken_i(in_vec[37:37]),
    .du_restart_i(in_vec[36:36]),
    .stepping_i(in_vec[35:35]),
    .next_fetch_done_i(in_vec[34:34]),
    .dbus_err_i(in_vec[33:33]),
    .dbus_ack_i(in_vec[32:32]),
    .dbus_dat_i(in_vec[31:0]),
    .lsu_result_o(out_vec[105:74]),
    .lsu_valid_o(out_vec[73:73]),
    .lsu_except_dbus_o(out_vec[72:72]),
    .lsu_except_align_o(out_vec[71:71]),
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
    stim[0] = 109'h1bde47712bdbb749ee3814c3ef89;
    stim[1] = 109'h14067f793fd8cc178af33fda4c11;
    stim[2] = 109'h0a556e230ea2b7c4a1e2ecd0e979;
    stim[3] = 109'h1a4252fe1dd994d59885d1aa9d8a;
    stim[4] = 109'h0ded33a295bc9e92cc6cca2fbaa8;
    stim[5] = 109'h0a5c8f1f9234864c59caa47729ff;
    stim[6] = 109'h0189bef0844d42c98f720f0cf51c;
    stim[7] = 109'h04f17fb841d3fe1b085d1ad32298;
    stim[8] = 109'h0bf30e2d07b45978620954a2a001;
    stim[9] = 109'h06a845b0017c13efccf2caa5b352;
    stim[10] = 109'h0ce19ea6d598b729d9b89442b7b9;
    stim[11] = 109'h048a4452926f861ddd370164b129;
    stim[12] = 109'h052daf26541374818ba27b69e844;
    stim[13] = 109'h03771d813cca099e2c70864811c2;
    stim[14] = 109'h0f867db165c12858bf99b13054e7;
    stim[15] = 109'h0b91cd6de85299bbbc1bcf06f434;
    stim[16] = 109'h07f2a9d7cfe314a2237673332d51;
    stim[17] = 109'h083cefe4723649d807f4294b4e59;
    stim[18] = 109'h096bd55dc39aeb5a41322ef47541;
    stim[19] = 109'h00c7abee4703a1b542f0c4217cea;
    stim[20] = 109'h0f2e8e4e2e7c509850097d5e4acc;
    stim[21] = 109'h01258e397f5b3bc4e7957cbcbe6f;
    stim[22] = 109'h0f6f4ee6beb3b43d4b67b8c1cc0f;
    stim[23] = 109'h013485671d6e5eb452190a905202;
    stim[24] = 109'h1442a64d75ed27bfc333d0d03ffa;
    stim[25] = 109'h010770ff4cdf243191023c747955;
    stim[26] = 109'h0362f51b5cfdcec762ef83bf9677;
    stim[27] = 109'h0c6b057efecec5253cc4d84b03e7;
    stim[28] = 109'h0367c5a3f1e9ff0962fb157dc2fe;
    stim[29] = 109'h0ba62a8096f3b97a95556a4411f6;
    stim[30] = 109'h0a26eb39819d89785fa79d7ba9de;
    stim[31] = 109'h0b1dabcf109981905f6839fa8687;
    stim[32] = 109'h0f3b982b3899f0e7d3701471f5ed;
    stim[33] = 109'h03654381b1df7071743d94c6ea12;
    stim[34] = 109'h0a419de6c99a61f29d9e237405d8;
    stim[35] = 109'h04278c6bb15838442b99ea656a97;
    stim[36] = 109'h0c1cdfdd753f2ffa9e74b6201bc8;
    stim[37] = 109'h04a704843506a45a17d9cf07bda9;
    stim[38] = 109'h037a5a7f3e6e8e475663afad42d7;
    stim[39] = 109'h08bdd8bf937a5065fe972275013c;
    stim[40] = 109'h0b19a071f93be4ef573fdd031347;
    stim[41] = 109'h045704bcef9e174746ff101de81c;
    stim[42] = 109'h08fc9fdec947cc6550e63caeab63;
    stim[43] = 109'h0f3c25a4efde2cff9f78c77a7499;
    stim[44] = 109'h03598ccd6370eb9290070c933c96;
    stim[45] = 109'h0123effdeeb97f985c668f0d8815;
    stim[46] = 109'h077f5ecdf600a2a80aa905dc38a9;
    stim[47] = 109'h0ff8a612dcd2d5cb6c46ee94fef0;
    stim[48] = 109'h09365d4bf7649833417e4fb7579f;
    stim[49] = 109'h0d86f3c8f038564f373116a85745;
    stim[50] = 109'h07a2fc9746c90a5af075f50e73d0;
    stim[51] = 109'h02d9fb785d11cfcde3d2d8abe866;
    stim[52] = 109'h04cbbb8eeb02d15871da1f50455d;
    stim[53] = 109'h06cf312a85458f299fe765f22247;
    stim[54] = 109'h03d6120723d83611cf25799499e6;
    stim[55] = 109'h0f193801b5d4419897c0bd95826b;
    stim[56] = 109'h04b3e9d3c3df99b8cb50372001af;
    stim[57] = 109'h02c5119e052f9d2502f3242fae86;
    stim[58] = 109'h0579b0bd87e67b41bfc741dfbfee;
    stim[59] = 109'h0e1358982435de9431719fb22fa4;
    stim[60] = 109'h029d48b6d6daf46c1a9b047e1985;
    stim[61] = 109'h0efb0ac220c8fd4a46b1a96e5297;
    stim[62] = 109'h0baaf132cd81cb94a2aa38b22d3f;
    stim[63] = 109'h161072cefa970a4b3066943c0030;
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
      expv[0] = 106'hxxxxxxxxxxxxxxxxxxf4f4f4fxx;
      expv[1] = 106'h00000ff6b0000000060bc60bc72;
      expv[2] = 106'h3b343a5e7000000003515be253c;
      expv[3] = 106'h3ffff46aa24252fe1a6ace6accc;
      expv[4] = 106'h000000328000000005656565660;
      expv[5] = 106'h291dca7ff25c8f1f911a43262fc;
      expv[6] = 106'h03c33d473189bef08626a164c7e;
      expv[7] = 106'h00000006a189bef081858585860;
      expv[8] = 106'h0000001523f30e2d04303030322;
      expv[9] = 106'h000032a976a845b005f7e5f7e70;
      expv[10] = 106'h2510adee46a845b002cc5b94efc;
      expv[11] = 106'h00592c4a748a44529137c30eefc;
      expv[12] = 106'h3a110000348a44529609ba40c7e;
      expv[13] = 106'h00592c4a648a445293171717148;
      expv[14] = 106'h1539c000248a445296e0942c5fe;
      expv[15] = 106'h3ffffffd3391cd6deddddddddd0;
      expv[16] = 106'h0ccb544037f2a9d7cbf18a5113e;
      expv[17] = 106'h12d3964007f2a9d7cd1b24ec03e;
      expv[18] = 106'h3d1d5040316bd55dc1cd75ad23c;
      expv[19] = 106'h0000085f00c7abee44daa0daa32;
      expv[20] = 106'h0000001f60c7abee402828282a0;
      expv[21] = 106'h1f2f2f9be1258e397fad9de273e;
      expv[22] = 106'h03c0000031258e397b59da1ea7e;
      expv[23] = 106'h00000000a13485671e2a2a2a286;
      expv[24] = 106'h3e800000313485671af693dfe3e;
      expv[25] = 106'h0f1d1e5570000000026f9218cbc;
      expv[26] = 106'h1f2f2f9bf00000000363b363b32;
      expv[27] = 106'h1f2f2f9be46b057efa929e929cc;
      expv[28] = 106'h00003f803b67c5a3f784b384b0e;
      expv[29] = 106'h047d80002367c5a3f379dcbd4bc;
      expv[30] = 106'h2a7780003a26eb3984cec4bc2fe;
      expv[31] = 106'h0e7ea1a1c31dabcf104cc0c82fe;
      expv[32] = 106'h3d7b4000073b982b384cf873ebe;
      expv[33] = 106'h00000004a3654381b4b8b8b8b88;
      expv[34] = 106'h0176000032419de6cccd30f94fc;
      expv[35] = 106'h195aa5c034278c6bb4ac1c2217e;
      expv[36] = 106'h00000006d4278c6bb54d4d4d4ca;
      expv[37] = 106'h2f6a400024a704843683522d0be;
      expv[38] = 106'h00000010b4a7048437abababa8a;
      expv[39] = 106'h00000010b4a704843032fc32fce;
      expv[40] = 106'h04d1c0003319a071f89df277abe;
      expv[41] = 106'h00000700345704bceba3a3a3a32;
      expv[42] = 106'h00002baaf0fc9fdeca32aa32ab0;
      expv[43] = 106'h1e9d2640073c25a4ebef167fcfe;
      expv[44] = 106'h3fffffe4f3598ccd614949494a0;
      expv[45] = 106'h00000700373c25a4e82c2c2c2d0;
      expv[46] = 106'h00000700273c25a4e9540554072;
      expv[47] = 106'h00000700373c25a4e9b5b5b5b50;
      expv[48] = 106'h2dd5e7c031365d4bf3b24c19a3c;
      expv[49] = 106'h2a15d1402586f3c8f01c2b279be;
      expv[50] = 106'h0000001ce7a2fc97417979797a0;
      expv[51] = 106'h3a1980003586f3c8f688e7e6f3e;
      expv[52] = 106'h115740003586f3c8f18168ac3bc;
      expv[53] = 106'h0891c0003586f3c8f6a2c794cfe;
      expv[54] = 106'h0891c0002586f3c8f1ec1b08e7e;
      expv[55] = 106'h267980002586f3c8f2ea20cc4be;
      expv[56] = 106'h006bc00004b3e9d3c5efccdc67e;
      expv[57] = 106'h0000090bf4b3e9d3c6928292832;
      expv[58] = 106'h1077effbb4b3e9d3c7f33da0dfe;
      expv[59] = 106'h1077effbb4b3e9d3c21aef4a1bc;
      expv[60] = 106'h0000011fb29d48b6d6360e360ce;
      expv[61] = 106'h000014a5f29d48b6d6a522a520e;
      expv[62] = 106'h00000b4ff3aaf132c9ca51ca532;
      expv[63] = 106'h0000000f361072cef9999999984;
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
