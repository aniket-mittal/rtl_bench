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

  ibex_multdiv_slow dut (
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
    stim[0] = 210'h074464c784eb7fa93700331b9fb822238e7e7e87942b5d44dad32;
    stim[1] = 210'h18516c58b3b463b2148d10a69183bfa7efdb97603e95b860f9a3c;
    stim[2] = 210'h36f2a9c2454f731c86419f8d996ca34460ceea553242d05baf170;
    stim[3] = 210'h3515f8b6de06559fb6a74bfa686ccf3766b4fc7287c60df6cf010;
    stim[4] = 210'h3adca06133709179e19bbd3ae99febfb1b8e47ec34e08535ab39b;
    stim[5] = 210'h2e1377f315bd065ce0aaef4e360413aee48719c48e78a969a6e2d;
    stim[6] = 210'h2573156350a34dbf1db0c2fa56c5c9005a9c78eb0d307ce722c0c;
    stim[7] = 210'h2d04f3acb55fa94d75f0874437754e1185df8227c1c13e5fcda51;
    stim[8] = 210'h391fea1f976d3c70230c1c63a53a9f9bd69f0168b6b588c6e8ce7;
    stim[9] = 210'h26f48ca08266c989d7ac7d73f2b32cfd78b2135242d9e8da71991;
    stim[10] = 210'h0c9cf4bb36c3d10cf49c69c7ee7a2d056a3d36ecfd0977c46ca93;
    stim[11] = 210'h2ef0c340020649556c24334a263b93fe1731afade566955357e86;
    stim[12] = 210'h2534843d6987575331c109a35b137ad30fe5ad9675d8647862ecf;
    stim[13] = 210'h21f3d4ac1e90de22f6c261d4aafbb5f4e11b742c416c8189a5934;
    stim[14] = 210'h330045f7b92fcc75fae3cb5b2a5cbe91824dfc615a7f798d7e9d9;
    stim[15] = 210'h27bb73003c1eeef2996fbcfacdb45f5b61faf05d6934da57afe48;
    stim[16] = 210'h2c110842e8296a1166b3e148c057382204fc3a6bb7441accd3d00;
    stim[17] = 210'h2846257510fbfa6bebe480faa7c779160216bd222f552b656a614;
    stim[18] = 210'h2261b77b49ec2f47d4148e9d197ae541204b3b8085d1e6b64c81b;
    stim[19] = 210'h3661e9d5b68b22ec6709a17090ddfd819312b89cf2b6e0aed3225;
    stim[20] = 210'h2efcbe7e6839ed819ee316cffafe38396e438f492077791b632c8;
    stim[21] = 210'h30f08e3b92962fc9cc83a3e6ceebec10af81e30267a2a6b98c0a4;
    stim[22] = 210'h3d7db3bc2e60cf7f80857a24cd71fc5d7409a516465a846daab73;
    stim[23] = 210'h2f61dde458dbbce53870011a790b1f97583de451514a48d00e929;
    stim[24] = 210'h38332c3ca0b0584cb072ff024d864ef314fc01fc03af0d58827e6;
    stim[25] = 210'h296496fd2f6884a3f8edffd1fcc987970adad894346a076dd343f;
    stim[26] = 210'h252a13e66e75a512f1f5df97f6c226dc3c20759a37a6d4ae1c948;
    stim[27] = 210'h22e6265484a2f43b9a41831f68b6bf63f695254f8d34f0b716783;
    stim[28] = 210'h3cd85ea860e3537ac0439339c65e5a5bd49f3f0fc54d78b393cc0;
    stim[29] = 210'h3781faad521a520d3aa4baab342a59db740848e6e07dcefda3022;
    stim[30] = 210'h3eed34fa9f5c41076e9b8f22477ee78daef8dbd62c8670a68d25f;
    stim[31] = 210'h316cacbd8798fd5552377a697cf7960a671d43d9c376643d03ef6;
    stim[32] = 210'h3ab2ffc1cd7e77615ad57f0ad65626a84d6f69c078a57528c8b12;
    stim[33] = 210'h28eef0dfe5affd943947e46a2398f8808958e5a8bda0bb84ba8b5;
    stim[34] = 210'h38d94ded796ca041bd5fbd05841a1480fd903353f4894be6640f8;
    stim[35] = 210'h2fe2c6df47fb20a262127dec7d6f8198a5a5dde832ece65ab6773;
    stim[36] = 210'h2d3b3c43fb999f9696ce53def7f3acc3e681beeae05c5e51e72bf;
    stim[37] = 210'h2e572830e120f29c48e5dde3a32dbfb87055e632ac59703176e5a;
    stim[38] = 210'h327b35d01423f1c458c5104c1610fd20096daef1c3d6478393ee6;
    stim[39] = 210'h3eebdf4db00090d7e2b094f589701166517c4d0a6883dc28511c1;
    stim[40] = 210'h3430931d84e9be89153b43b8689165dd1840561d652e0ebcbe104;
    stim[41] = 210'h354166a284415bdc5afc7b42f4bfef1fdfebf90c115f4b16e5f72;
    stim[42] = 210'h326d7d856785e6701bb6e2cf7b4f7d42c8ce55dcfc3623c2dff57;
    stim[43] = 210'h2fb5a938fdc985ac62c2aa328e98a4aa8568ef6cd00f4db33b285;
    stim[44] = 210'h2d1736a3cc161fd085107e69ae893ec4dd8fb67904855a9381c43;
    stim[45] = 210'h2760d371404e78da614cfbc3367f38989429b20d89b6f00bce76a;
    stim[46] = 210'h3a224b7c967f001ede7d315604cc9a25e5d7e625698bff898a69a;
    stim[47] = 210'h3d617bd6ae24b98d9daf152cb18d5f6fd935e6fc34c1589f562a9;
    stim[48] = 210'h2c7ad64080eb52dc9f89aeed3fae25b9a7d2080837bcd3694d6b3;
    stim[49] = 210'h26777bce267e6624bd464c1910797b3f2a309b3d5c5e362280bb3;
    stim[50] = 210'h29605aa71aaebb0768edab2e301ad8f404b9c71991fdb5fc51b76;
    stim[51] = 210'h2b1743a69571838b90f47f08e4e24b76005873380945dc6c89fb2;
    stim[52] = 210'h35740be3908f16d67c1d782ac78466ddad3f4898bba1689f589ed;
    stim[53] = 210'h343d59ee92fe01700b6557dd674eb0fcecc18bb699e2b0a02189e;
    stim[54] = 210'h26d8489359060357f4f7c5e6294ac5586f763328b8e07f769ce58;
    stim[55] = 210'h26f9b1e7c8d67e4110ee8a2cfe0c5b93758358b55d9fb1cb9fa1d;
    stim[56] = 210'h2c2988896e4928262592746511dbbfa2a72f79a65d2ff52d76b3a;
    stim[57] = 210'h29d1313fbdb18cd798c41f81b75e14f1830156ac4bf7e20621f81;
    stim[58] = 210'h2d3fa1a5b1587ea4c0daa65233443d5950a8d498910c1edf94a88;
    stim[59] = 210'h3d806eb0534333b3d8f3057be0f7d48b78df2648ea689bd7ac600;
    stim[60] = 210'h24cd5eae0f29f6177daf01175489b6e1f7da753053f600d1c3711;
    stim[61] = 210'h314c70281df1e074600820c79e30904227e9a03249b4eb6cd7dc1;
    stim[62] = 210'h2f6890d71ee603fd54043e53297d4893eef5abfa0c689193910ea;
    stim[63] = 210'h388a566cfa962b9f83b741f1a1a8057f0c5827fa7e634a315c562;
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
      expv[0] = 169'h000000001a402b647bfffffffe75136b4ca0cc6e7ee;
      expv[1] = 169'h12ec07d2b8000000025d80fa566183e68f65d80fa56;
      expv[2] = 169'h1d4aa648580000000300000000416ebc5c667e3665a;
      expv[3] = 169'h1f1ca1f19c2338de69d2fe9a1a37db3c047d2fe9a1a;
      expv[4] = 169'h08fd869c14aa70915377a75d3214d6ace6f1fb0d382;
      expv[5] = 169'h033891cf1800000002bbd38d8025a69b8b6671239e2;
      expv[6] = 169'h1e3ac34c1f08ce379830be95b0739c8b03230be95b0;
      expv[7] = 169'h0089f0705f08ce379821d10ddc797f36946089f0704;
      expv[8] = 169'h005a2dad7f08ce379805a2dad6231ba339e05a2dad6;
      expv[9] = 169'h026a485b38000000018fae7e562369c66431f5cfcac;
      expv[10] = 169'h06dd9fa12800000003000000005f11b2a4edbb3f424;
      expv[11] = 169'h15f5bcacd800000002861a0010554d5fa1ebeb7959a;
      expv[12] = 169'h0b659d761e6daaa4f84268d6c411e18bb3a4268d6c4;
      expv[13] = 169'h1d0b105b3e6daaa4f9d0b105b20626964d298752abe;
      expv[14] = 169'h1f18569fde6daaa4f8f2d6ca966635fa766f2d6ca96;
      expv[15] = 169'h1c175a4d3e6daaa4fbef3eb36c695ebf923ef3eb36c;
      expv[16] = 169'h074d76e88800000000f85230146b334f406e9aedd10;
      expv[17] = 169'h17a445eaa800000002f488bd542d95a9856f488bd54;
      expv[18] = 169'h077010ba380000000123a7465e1ad93206b23a7465e;
      expv[19] = 169'h17139e56d800000002685c243602bb4c896685c2436;
      expv[20] = 169'h11e9240ee80000000062d9ff5e646d8cb263d2481dc;
      expv[21] = 169'h1c604cf458000000038c099e8a1ae630296e8f9b3ba;
      expv[22] = 169'h09459196bfcdb554995e89335c11b6aadce9459196a;
      expv[23] = 169'h191454529fcdb5549800469e4223403a4a791454528;
      expv[24] = 169'h003f8075e80000000007f00ebc356209f9e07f00ebc;
      expv[25] = 169'h16250d1a9fcdb5549b6250d1a81db74d0ff6250d1a8;
      expv[26] = 169'h1d668de9bfcdb5549977e5fdb252b87252377e5fdb0;
      expv[27] = 169'h04a9f1a698000000003063ed1642dc59e0a60c7da2c;
      expv[28] = 169'h07e1f8a9a800000000726738ca62ce4f306fc3f1534;
      expv[29] = 169'h1239b81f7fe6daaa492eaacd0a3bf68c08f2eaacd0a;
      expv[30] = 169'h1b7ac590c8eb40020371e448ee429a3497f6f58b218;
      expv[31] = 169'h10f670dd9ff36d55290f670dd810f40fbdfde9a5f3c;
      expv[32] = 169'h0d380f14a8eb400202afe15aca54a322c4fa701e294;
      expv[33] = 169'h1cb517b4180000000396a2f6826e12ea2d796a2f682;
      expv[34] = 169'h066a7e912800000000cd4fd2242f99903e6cd4fd224;
      expv[35] = 169'h177a0cbb3ff9b6aa989f7b1f5a196ad9dcf77a0cbb2;
      expv[36] = 169'h0fbab8171ff9b6aa99f75702e279479cafefbab8170;
      expv[37] = 169'h1cc6558b28000000017778e8ca40c5db96f98cab164;
      expv[38] = 169'h15de387ac9d6800401441305841e0e4fb9f44130584;
      expv[39] = 169'h09a14d107bad000802129eb12e70a1447073429a20e;
      expv[40] = 169'h0ac3aca5c800000002d0ee1a243af2f8416d0ee1a24;
      expv[41] = 169'h1e430457dfff9b6aab1ed0bd2c2c5b97dcf1ed0bd2e;
      expv[42] = 169'h0abb9f86cf5a041001b8b3ded20f0b7fd5fb8b3ded2;
      expv[43] = 169'h1bdb3403dfffcdb558aa8ca3a636cceca17bdb3403c;
      expv[44] = 169'h0d9e41215fffcdb5581f9a6ba26a4e0710ed9e41214;
      expv[45] = 169'h0c83626dbfffcdb559906c4db4402f39dab3ef0cd9e;
      expv[46] = 169'h1cc4ad3178000000034c5581327e2629a6f9895a62e;
      expv[47] = 169'h19bf0d305fffe6daabc54b2c60627d58aa79bf0d304;
      expv[48] = 169'h010106f795681360026bbb4fea4da535ace2020def2;
      expv[49] = 169'h1367ab8bc8000000019306441e588a02ecb9306441e;
      expv[50] = 169'h11c6647f7ffff36d5b1c6647f657f146ddf1c6647f6;
      expv[51] = 169'h1cce02517ffff36d591fc2393a71b227ecfcce02516;
      expv[52] = 169'h12262ee85ffff36d5b5e0ab1e2227d627b75e0ab1e0;
      expv[53] = 169'h1176d33c580000000155f759d242808627f55f759d2;
      expv[54] = 169'h0665171c0da04d9802f8bcc5287dda73963f1798a52;
      expv[55] = 169'h0b16abb3fda04d9801d1459fc0472e7e873a28b3f82;
      expv[56] = 169'h0f34cba5fda04d98009d19447654b5dacefe69974be;
      expv[57] = 169'h15ab12fdfffffcdb595ab12fde081887e075ab12fde;
      expv[58] = 169'h152624431ffffcdb5aa9948cd07b7e52a2752624430;
      expv[59] = 169'h09923a9a3ffffcdb58c15ef83c6f5eb18069923a9a2;
      expv[60] = 169'h0ea60a7ec800000001e022ea9003470dc43c045d522;
      expv[61] = 169'h080c926d3ffffcdb5a80c926d22db35f7060831e78c;
      expv[62] = 169'h0afe831a3ffffcdb590f94ca5c464e443aeafe831a2;
      expv[63] = 169'h04ff4fcc68000000009fe9f98c28c57158e9fe9f98c;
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
