// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 203;
  localparam OW = 166;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_alu dut (
    .operator_i(in_vec[202:196]),
    .operand_a_i(in_vec[195:164]),
    .operand_b_i(in_vec[163:132]),
    .instr_first_cycle_i(in_vec[131:131]),
    .multdiv_operand_a_i(in_vec[130:98]),
    .multdiv_operand_b_i(in_vec[97:65]),
    .multdiv_sel_i(in_vec[64:64]),
    .imd_val_q_i(in_vec[63:0]),
    .imd_val_d_o(out_vec[165:102]),
    .imd_val_we_o(out_vec[101:100]),
    .adder_result_o(out_vec[99:68]),
    .adder_result_ext_o(out_vec[67:34]),
    .result_o(out_vec[33:2]),
    .comparison_result_o(out_vec[1:1]),
    .is_equal_result_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 203'h1ee74e2ee2deedb10dc7a13fbe5fec9064913c628a1db49ad6b;
    stim[1] = 203'h4af2b43a4a46ac14d15bf881883cb455793b8bf276248761688;
    stim[2] = 203'h2931262e4ab69b6185d145add7c5ebe8f38b17b8ba15f141028;
    stim[3] = 203'h76a0cf0b6eeacd8111e596a5ad3b13d1e5659d4637ac355441e;
    stim[4] = 203'h21d1b1d55e94003604cb0c9bf6ed4a3fd6ea899e319842b6fbb;
    stim[5] = 203'h66b1c50360b9c5ed07bce2e1533a6fa3609cf61494724e7f53f;
    stim[6] = 203'h38eff7a73df2050d55bf63ac0ea53ac1e5535863688abf2dd9b;
    stim[7] = 203'h3ef810f73aaabf74cc47bf9a92800da03d408ee81bdd0439631;
    stim[8] = 203'h6ac0c9e9f112caaf4a98530a9bf018c4b994aad406d1287b307;
    stim[9] = 203'h0bdced33ab1c2db03a408c0848bd38ef7497bfcf1e8932a910b;
    stim[10] = 203'h1607b538243af2052e645281121de46b9467d57dbe6d88d1e7c;
    stim[11] = 203'h49c9762af2c300fc10c4a4858b91a5267fa09f754930b6f577c;
    stim[12] = 203'h7bec1c1dd1f0da77d69b26662cd0d72360b09a85f645cc243c2;
    stim[13] = 203'h4199457c1bd4524f1fa1100c163a44441bc15c64e7ab41891d5;
    stim[14] = 203'h12906546c7bd54705f9b37672f43c5e259fbb9a7ecfc0a686ee;
    stim[15] = 203'h323e3107f0a81172ee8915334d6826f71ee2c1096b32ec1ffd3;
    stim[16] = 203'h66a4edecccfd15647e11befffd0b1b5ac6c25dda1c9e2133eed;
    stim[17] = 203'h1fb91cb00282fd88df8373627fe4c326a43d0584f76655d9e4f;
    stim[18] = 203'h111a18a20209a6c7eb3088c16a46cc6a688a5b7923dafe12743;
    stim[19] = 203'h11318ff9c63ee05a4adcdf0573a12dcf147eead75a4b0d71527;
    stim[20] = 203'h45c36cf51355d318a9f66cee0ff7c611ad6c6a3589637470472;
    stim[21] = 203'h408321a9fa00f6eb419bc69846d9a721257dbdd01cfe5d9e6b4;
    stim[22] = 203'h3aaae0eb86fc464c569b17a2bc97aff8900afcfe17e32989d63;
    stim[23] = 203'h318da58b7127cec5331200954411fed8cdb43cdca3af6d7d3b4;
    stim[24] = 203'h6252e7267dd757b21a8ec5a702355fa0eb818af77a6c6779b36;
    stim[25] = 203'h4678f8ff590f2514a4c1ba5836d39f47216b76c55bde0770dcf;
    stim[26] = 203'h0eac361c9db1933a9d72d9700011de992493ca0d87131b287bf;
    stim[27] = 203'h04dcd9b315cae98cd1e909533dc4e9ea17170e6b6a019971447;
    stim[28] = 203'h16fd628ce07719ba843f3b6bc496b41a9267ae7b8c545f69cce;
    stim[29] = 203'h7da391fd716d88d99958bd849daa22222dca5751b92e28e57e3;
    stim[30] = 203'h7e9608a996479606a01c5dee838de4f2e462e23ad12096c4c03;
    stim[31] = 203'h2a065db07f106b607cb1a00744dff284dfdcc7b994c52e1f07f;
    stim[32] = 203'h7861cc1fa65c98ecea5eccb7c91e583cfc37923be0f31ca4f62;
    stim[33] = 203'h66f680e066747cca511e5bf8cbcd7506ddde33d127f3e420bce;
    stim[34] = 203'h72574113b3cf5fcaef143d7e50a73cbb1fd63721a0186fb01d1;
    stim[35] = 203'h112e9fcc5a7d3997e458beae6a4568eb7fa887754e2ff1ac95b;
    stim[36] = 203'h470002dc133c8f35704a86a381120752d26573d3681684013a4;
    stim[37] = 203'h7918f43247d4ca5683f27e1439b03ee53452881721538af0af5;
    stim[38] = 203'h5ed95de8b7712112b1c49819885f121b69d0cb5b91e2489efd3;
    stim[39] = 203'h08390de32108478b03cc6cfd9113697bd816c8f64e801d4a658;
    stim[40] = 203'h7055d02b11413784eaa4872b496f50ff6a2aa1f05444e9e605d;
    stim[41] = 203'h0a51a4cabc4b89148094466b91775e9193b6e99bed18e674bf3;
    stim[42] = 203'h331cacda7e0fe95171809713565c55ace2333affd99210d9899;
    stim[43] = 203'h4ef833738e6c8a680066e1cc8157246daf252a43f585399017b;
    stim[44] = 203'h4819dd41442fe4be8c491074f2149f26434016be66d25d14dd1;
    stim[45] = 203'h55428d4125670833f7f06d000b4429803d8b0b9da85605bd766;
    stim[46] = 203'h7d2d2ba3d9404f2a222032315d4834be4804c3d35a0c96c5537;
    stim[47] = 203'h25d68a99e498b70070dd7ee6489cf3bfbe1cff8ced78197b5fd;
    stim[48] = 203'h35cbecf92e5fa95f77c7acf36b57fc8b40c8dd828529fe995f0;
    stim[49] = 203'h155e761fe71a1d92ea552a8b3ecc636713ace98c83e4d36abf5;
    stim[50] = 203'h1b7f7ae7277bc06ad2073334208b2cda374b8356c956eb7d64e;
    stim[51] = 203'h572423b723524a3dbe66934a042013af3bbaaf01c1372b2bfdc;
    stim[52] = 203'h62158325e60bd332249687610e9c9f1b273edd23e75c0d3e4f0;
    stim[53] = 203'h1c898bb0bca3b24a6afad9ab86b21ee0f80e65fafbd3068b540;
    stim[54] = 203'h7178d8d900c8278d70c06e0af007c31c27182302ba207795eba;
    stim[55] = 203'h7a08fecf5f90e810ad859edd5aeb072ef8c92b77f685b099649;
    stim[56] = 203'h12ef82450a453c4944e3826d09602362c51d6592673d4ace1a3;
    stim[57] = 203'h17b1ded50e6887eb827471e3b4398a024e5bd7523ec9dd01af8;
    stim[58] = 203'h54392b19fb27a641261f2b1b5aabe9b34012941a031ffaebfc3;
    stim[59] = 203'h1f9ae2a0119a6a805c71d1ed71892b5e626c2b84eb26decf271;
    stim[60] = 203'h7f16ac1962643029d14099e24065c485e0abafb29a2a936f668;
    stim[61] = 203'h03802c819c05cf3e52c9cb491ba98796b2622b4163e40817f30;
    stim[62] = 203'h6b7e34b429b62c4c860afea505ea2ac135a3f1871cbbd49457a;
    stim[63] = 203'h0a12ca2df3489b3af30ce13bf8e44a2d237d32cfb45a717cd16;
    for (c = 0; c < N; c = c + 1) begin
      in_vec = stim[c];
      #1 sample;
      #1;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 166'h39d38bb88000000000ef4c10e877a6087400000006;
      expv[1] = 166'h3cad0e92800000000aac258f4d5612c7a400000000;
      expv[2] = 166'h0c498b92800000000e7c18fcf73e0c7e7c00000004;
      expv[3] = 166'h2833c2db8000000008b9c8c7fc5ce463fc00000000;
      expv[4] = 166'h346c75578000000003db19f5a9ed8cfad346c7557a;
      expv[5] = 166'h2c7140d800000000063845028b1c22814000000000;
      expv[6] = 166'h3bfde9cf40000000013b25fb289d92fd9000000000;
      expv[7] = 166'h3e043dce800000000a2d06c06d1683603400000000;
      expv[8] = 166'h30327a7c400000000f109281d7884940ec00000000;
      expv[9] = 166'h373b4ceac0000000075fbce63bafde73180dced338;
      expv[10] = 166'h01ed4e090000000004a5c7576252e3abb52971d5d8;
      expv[11] = 166'h325d8abc8000000008c772702c63b9381400000000;
      expv[12] = 166'h3b07077440000000079a959dc3cd4acee000000000;
      expv[13] = 166'h26515f06c000000006d97cb3ab6cbe59d400000000;
      expv[14] = 166'h241951b1c00000000458657c622c32be3000000000;
      expv[15] = 166'h0f8c41fc000000000e6427ade73213d6f4f8c41fc0;
      expv[16] = 166'h293b7b33000000000a203514ad101a8a5400000000;
      expv[17] = 166'h2e472c0080000000099f35f904cf9afc82e472c00a;
      expv[18] = 166'h0686288080000000023bf69ed11dfb4f6c00000000;
      expv[19] = 166'h0c63fe718000000003e7547389f3aa39c400000000;
      expv[20] = 166'h30db3d44c0000000019400dbc8ca006de400000000;
      expv[21] = 166'h20c86a7e8000000009e29b5234f14da91800000000;
      expv[22] = 166'h2ab83ae1800000000a72737dcd3939bee400000000;
      expv[23] = 166'h236962dc4000000006bfc8dbe35fe46df63696adc4;
      expv[24] = 166'h14b9c99f4000000002a3ed897951f6c4bc00000000;
      expv[25] = 166'h1e3e3fd6400000000881e13fd440f09fec00000000;
      expv[26] = 166'h0561b0e4c000000002d2d44929696a2490f69b6fcc;
      expv[27] = 166'h37366cc5400000000e5ba4ed772dd276bf23260044;
      expv[28] = 166'h3f58a33800000000071ded444b8ef6a225c77b5110;
      expv[29] = 166'h28e47f5c400000000111ad70a888d6b85400000000;
      expv[30] = 166'h25822a65800000000dd9eb0366ecf581b400000000;
      expv[31] = 166'h01976c1fc00000000e30a220871851104400000044;
      expv[32] = 166'h187307e980000000036fa63829b7d31c1400000000;
      expv[33] = 166'h3da03819800000000728c0d0e39460687400000000;
      expv[34] = 166'h15d044ecc00000000c56de92062b6f490000000000;
      expv[35] = 166'h0ba7f316800000000abd9643e55ecb21f400000000;
      expv[36] = 166'h0000b704c000000003c9211831e4908c1c00000000;
      expv[37] = 166'h063d0c91c00000000a5f7bd44d2fbdea2000000000;
      expv[38] = 166'h36577a2dc000000000578a0b782bc505bc00000000;
      expv[39] = 166'h0e4378c8400000000e67fea82733ff54101c86f190;
      expv[40] = 166'h15740ac44000000009707affb4b83d7fdc00000000;
      expv[41] = 166'h146932af00000000006071d7183038eb8946932af0;
      expv[42] = 166'h072b369f8000000007284da3539426d1a872bb69f8;
      expv[43] = 166'h3e0cdce380000000064bddb8eb25eedc7400000000;
      expv[44] = 166'h0677505100000000049c1ffd024e0ffe8400000000;
      expv[45] = 166'h10a35049400000000a995751c54caba8e400000000;
      expv[46] = 166'h0b4ae8f64000000006d7acdfb36bd66fdc00000000;
      expv[47] = 166'h35a2a6790000000002ecccb89976665c480001c390;
      expv[48] = 166'h32fb3e4b8000000002b9658a595cb2c52c00000000;
      expv[49] = 166'h179d87f9c000000007893b2d13c49d968c00000000;
      expv[50] = 166'h1fdeb9c9c0000000003ba7c5581dd3e2a800000006;
      expv[51] = 166'h0908edc8c000000004d7550f6a6baa87b400000000;
      expv[52] = 166'h0560c9798000000009f8b2eb94fc5975cc00000000;
      expv[53] = 166'h2262ec2f000000000e5d9665272ecb329000000000;
      expv[54] = 166'h1e3636400000000009fe8867c4ff4433e000000000;
      expv[55] = 166'h023fb3d7c0000000099e6e00c4cf37006400000000;
      expv[56] = 166'h3be0914280000000047926526a3c93293400000000;
      expv[57] = 166'h2c77b543800000000cf0bd0a1e785e850b3c2f4284;
      expv[58] = 166'h0e4ac67ec00000000edfd03b576fe81da800000000;
      expv[59] = 166'h26b8a80440000000000781fb5803c0fdaa69aa0170;
      expv[60] = 166'h05ab06588000000007adc43333d6e2199c00000000;
      expv[61] = 166'h200b206700000000085fbbfee42fddff7617beff78;
      expv[62] = 166'h1f8d2d0a400000000346100af9a308057c00000000;
      expv[63] = 166'h04b28b7cc00000000aaeb2c7f5575963f916f98000;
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
