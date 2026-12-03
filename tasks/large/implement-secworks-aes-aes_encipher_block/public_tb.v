// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 291;
  localparam OW = 165;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  aes_encipher_block dut (
    .clk(clk),
    .reset_n(in_vec[290:290]),
    .next(in_vec[289:289]),
    .keylen(in_vec[288:288]),
    .round_key(in_vec[287:160]),
    .new_sboxw(in_vec[159:128]),
    .block(in_vec[127:0]),
    .round(out_vec[164:161]),
    .sboxw(out_vec[160:129]),
    .new_block(out_vec[128:1]),
    .ready(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 291'h3333175778f597c5f05115593367b387f0e469a2617afe3efc2eb3a5f47e497b8268aeb1b;
    stim[1] = 291'h3f7554682ff595fa8877e543867e719d3db7137dd4ebbe09c93a3bbf6eef3695fab518529;
    stim[2] = 291'h6799dbc0d5e28bbad2c8c02e5ba6a83989840466b4f7926bcd4eccaeffec01c5b999d6736;
    stim[3] = 291'h6e3dff2d8ddb19a9d73417092a2ee3cf06965b605130dc107c4d0b198a0f2c6711540a0f1;
    stim[4] = 291'h760e7016cc60b2217fda3a0a7aead7f94de928f99b11d07fd17c9084cff6b99ddfaba3f4a;
    stim[5] = 291'h533ac9bc303022e346ee1957b7b1099d0cf5e27e7e72a77836ad03638ebb12877e4e2f2c7;
    stim[6] = 291'h7053055f451e466e6f3808e1273ed79cb9bef4142a521372fd8d6e358474fa376908bbb3a;
    stim[7] = 291'h4d580f658d87e76758a6d139807c048515e7180ca684561d4904e286bb90dd6dc1e8e4c33;
    stim[8] = 291'h5c868bd8c183e74d72697d0e0f7bc3053edb045c36be4d7581b3dde89329f0079736d09a6;
    stim[9] = 291'h584dcf839559325224b470decd02e744849940485ff196635eaef90a08ea95a8ce025472a;
    stim[10] = 291'h6188c6fe19b6020bf711671e71b88ba33f04ca71816f05d64337595a2a7d7a86b6032de17;
    stim[11] = 291'h576fd588dc3ef1601153dc3def49ce5981eaf6cfaf59c0e2a7cdba08e472f279eb5ee4909;
    stim[12] = 291'h702ef6b705669ea97eb55074245f7342572bbb1618a1ba3b3b83a511a929be725db451982;
    stim[13] = 291'h7ec32ca3389d533c5d2b1b837167a5cbbaf63742772f3ffddfbf36e1fd3eef0c913e29082;
    stim[14] = 291'h69a5bcf91e9cfe742712558a8a30ac69edb21efb72af9ebae23dd95375d4238cc1d76928e;
    stim[15] = 291'h54f73e20ead1057d8a8ac8ae7e5ae2f1e863e0d8e7686ca708d6ed6c4d236b83273ed0831;
    stim[16] = 291'h70e99f1fae5c6df92df072b764242fc2924fa3a97f584fd20b072115e748068693eaa1211;
    stim[17] = 291'h58a607dcb88bd99598d033ac1ce6ca94df42c6396310dec559a08411cd639fd97d4347ff6;
    stim[18] = 291'h6da10719d9f7f773aafac0f28de3231d89d5b9db8ec6f1f6facb6809319a0a5cfe544797a;
    stim[19] = 291'h4165ed6ac194b8c0ce4be9f1aee6af9670dd540afd13c8759e1dca5b13ab894a2ad7462c9;
    stim[20] = 291'h51f70b8718dbb4f005b7bdcfbc8eaa81d8ab5d310ba0e84de933a85979b0503dc24aafc50;
    stim[21] = 291'h792bda81ee2f0984ace93d4a2485cb80aea4f60bd8adcdeb21f4aae6b03de38d2dabac209;
    stim[22] = 291'h62afecb7b980953a885654137cd9c9572864d7a95b80c15e795dbeb2ac583dcc925ec150c;
    stim[23] = 291'h5d6bd9af516e164442219991945e905726223a1d6c966e25cad780505c55fae449ec8781e;
    stim[24] = 291'h7561798ec2eb24d15af8eff5ea9ebc5a272c908072d3e3552f59dbb765e3979e785304499;
    stim[25] = 291'h72cad97ea2ca21a567342416f083bf8844f5f7bf553e77cf7af2a98a2d2c3738908ab88a6;
    stim[26] = 291'h5c48997d2cbbd45855554a4b39bc07ff6af112d6629c454491927a34b881ad86f421a918c;
    stim[27] = 291'h6ae15e9ee31006bc6b64285793c1b00718a06ffa7d6fa3f33487818db34eab0307aa23ae4;
    stim[28] = 291'h5d8cdc75df12d338deaf9775f269c5d8f2be6a0210c9ff86fd48cc22207a185f9b76005c1;
    stim[29] = 291'h67072c20a1f59d0d7fd56c929c53a9a485d7cea7e73cf7e15d555037c19e9caa541226764;
    stim[30] = 291'h779806b904580dd44542fed5f6f5f636825bc1b654108f5c90778528587a13add4e992815;
    stim[31] = 291'h46f41c9f59fd823c7f39ecd2a2b85b52124cd1153944340bf3f500ad9469433c5fe8d290e;
    stim[32] = 291'h4143d1eae77a49e47eb86715badede2f3c027ae98aee3e04c8cfe29ca9833f847a68c1c3e;
    stim[33] = 291'h1bb36c94eb60530eace9f5275ccf75939b0a812c65f251a1446c19877b38e0675ccc2dd96;
    stim[34] = 291'h590dc9d5d76ec6b98aa7b5535041615e28e680c3463bc3b394f95d5e6fdebecb3709f6bae;
    stim[35] = 291'h59ba81671a64807f4fc105e56ed61b3008a97de5ebc519be5abecba4cf5a84d7c03f106ab;
    stim[36] = 291'h4c1de1fb3155856024b5d392552f53c4cee55ab45a6c3bac38a1a21eb753c691f3c074e77;
    stim[37] = 291'h6df7ca6c8c1ea6450a9c40701673239aea874b8972c5b308ae75e43e2198ade40b5a75fa2;
    stim[38] = 291'h71fa3ff40f73c6fe38f06ac4a1e03258e47b25ab9008cf514833acb031956739f14fa583f;
    stim[39] = 291'h600ef7ebb39e19660e042a5a72de95d2bdfc44a2246193e0d2a4d4b3f9ec688d09265a72c;
    stim[40] = 291'h4d8cfcdd3abc5f811780975e553c1d3e4d9892cb8238daa5fa11d32478a4e5f3def8833ba;
    stim[41] = 291'h7908e2b1019941794e95df10e05ab4a45f392f2a94cfccf40d075d9a8fc5a28c34e2920db;
    stim[42] = 291'h6d00458f131c055eeb89109b9817784ecd1a1e60b1989ae57e4f527953ce480f7d4102592;
    stim[43] = 291'h4880df003faa9c8ebc007c303a0870c1d5eccc250b2d7c116ce73904b977e89f6ce038b08;
    stim[44] = 291'h591c58c3c95f9cabac396b605cc79ffeeaf7df9e5646aa0c3d2a0e0398129bf36ffa8df49;
    stim[45] = 291'h74a074468aef0310d2b2fbbcd1495f3a5c5fba44487a4bbad3da37a42d008eac3c3e78c5e;
    stim[46] = 291'h7504ca1813f68cfbe65d7170e2ef084f9aef19eab0afbeac034691d22d3b839e30abbc9db;
    stim[47] = 291'h1ecab5a636601cd67b10a3fde2ff51eb4e5c974d53a632255ac80864b55964d82161deea9;
    stim[48] = 291'h43a7f781cc30d99150602f3f26b99f4a64731be66770685c2c95cb0fa375ccf0bfe333a1e;
    stim[49] = 291'h722eacd796e4fcd3e122519d0b1899f15a8f5afb10606f9d9b42fd3a83a4c985de51b2502;
    stim[50] = 291'h4d0f59c613ba8ca454c8ca70424c376a6d3fe517b7aaff88f25f47fd72e11be23cc15222b;
    stim[51] = 291'h65fba5176f52945197e6c4db73e3b20e869bf7fe05c4a9bf3b2631598a16f55eadc9d97c3;
    stim[52] = 291'h72ab00686161838e7b614c2d93118812b4b4336f183c03a22dfe8aff5fa6d88d591acc310;
    stim[53] = 291'h69acb53dadef201efa86fb49091d663636bae8dc3c210e2d7a64215061539cfb0e7f00c3f;
    stim[54] = 291'h15d3afdd2ea8e6e93a8db5083df19841b72e31016f811cbf8b607b602a7f81a6a4d693880;
    stim[55] = 291'h727b9750058a2db4e7223cae85f3895bacaa8251c012e63834d17706c09a23a5a9b8b22b6;
    stim[56] = 291'h7419c1cf6d163442734a0203a2ad27c9b321b20dc8c664812a3a29bcfc6934f1f3d3ea73a;
    stim[57] = 291'h5ccfc2ec1b4a3271b6a11bcac82e65682c0ee32fe2cc60f52506c5a8c85d7c2e5952e6a25;
    stim[58] = 291'h6115ff2125eacd67fb06cb454f374788c54af7895198651dfc09c365bddf118651fbee09c;
    stim[59] = 291'h70e46f92c15771c4cebf7497f1ff70d4023aeeed3aed26c7898d9bc046d13d960bd9edcd0;
    stim[60] = 291'h77569f3d121e211ba2009ebb87d38daedf0ab784dad8f5aecdd28bcdbf992b59b60e40d9d;
    stim[61] = 291'h5d34392cd796fc799d5013c3b4bfaa6ed2299f62888992b30984f290317efacf3a7d23ce3;
    stim[62] = 291'h4643b671fc82cb28ccabcdce7610a76e34a32005edade5e5e2cf0dbfb93feb9d6d4d67684;
    stim[63] = 291'h7ec18051bc4d406da9d0ba6480173c159caf0199162181125f7000c1328056f020d5fc735;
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
      expv[0] = 165'h000000000000000000000000000000000000000001;
      expv[1] = 165'h000000000000000000000000000000000000000001;
      expv[2] = 165'h000000000000000000000000000000000000000001;
      expv[3] = 165'h000000000000000000000000000000000000000000;
      expv[4] = 165'h03e1a467bfe1a467be32c2560ba7676dc76f5d3802;
      expv[5] = 165'h0232c2560bbd251f3232c2560ba7676dc76f5d3802;
      expv[6] = 165'h03a7676dc7bd251f339ebc4fcfa7676dc76f5d3802;
      expv[7] = 165'h036f5d3803bd251f339ebc4fcf37de82856f5d3802;
      expv[8] = 165'h0200000001bd251f339ebc4fcf37de8284bce30194;
      expv[9] = 165'h040c07f4ca0c07f4cb5c6dffb7e1061afb07ece900;
      expv[10] = 165'h055c6dffb69328090b5c6dffb7e1061afb07ece900;
      expv[11] = 165'h05e1061afa9328090be0994e31e1061afb07ece900;
      expv[12] = 165'h0507ece9009328090be0994e303d5ed9f507ece900;
      expv[13] = 165'h04000000009328090be0994e303d5ed9f4e57762c2;
      expv[14] = 165'h074e6d68154e6d6815585b038249ac7b341067f5e2;
      expv[15] = 165'h07585b0383b643df6f585b038249ac7b341067f5e2;
      expv[16] = 165'h0649ac7b35b643df6f0c7c1b1c49ac7b341067f5e2;
      expv[17] = 165'h061067f5e3b643df6f0c7c1b1c49f4752e1067f5e2;
      expv[18] = 165'h0600000001b643df6f0c7c1b1c49f4752fe858c72c;
      expv[19] = 165'h0932de83b132de83b092081e8fe4e89701a808b98c;
      expv[20] = 165'h0892081e8e1baa815e92081e8fe4e89701a808b98c;
      expv[21] = 165'h09e4e897001baa815f156ba621e4e89701a808b98c;
      expv[22] = 165'h09a808b98c1baa815f156ba621d49ec17ba808b98c;
      expv[23] = 165'h08000000001baa815f156ba621d49ec17b0c9af52a;
      expv[24] = 165'h0bfbe88c0dfbe88c0c3ba97f62d5731c22b01a6f08;
      expv[25] = 165'h0a3ba97f62e592100e3ba97f62d5731c22b01a6f08;
      expv[26] = 165'h0ad5731c22e592100e9ebef7ead5731c22b01a6f08;
      expv[27] = 165'h0ab01a6f08e592100e9ebef7eb5e225accb01a6f08;
      expv[28] = 165'h0a00000000e592100e9ebef7eb5e225acd140dff4e;
      expv[29] = 165'h0cafa285d8afa285d948bb0378b16f9494e8e884e8;
      expv[30] = 165'h0d48bb0378baf9d4fd48bb0378b16f9494e8e884e8;
      expv[31] = 165'h0cb16f9494baf9d4fc4b7836cab16f9494e8e884e8;
      expv[32] = 165'h0ce8e884e8baf9d4fc4b7836ca499a22a6e8e884e8;
      expv[33] = 165'h000000000000000000000000000000000000000001;
      expv[34] = 165'h000000000000000000000000000000000000000001;
      expv[35] = 165'h000000000000000000000000000000000000000001;
      expv[36] = 165'h000000000000000000000000000000000000000001;
      expv[37] = 165'h000000000000000000000000000000000000000001;
      expv[38] = 165'h000000000000000000000000000000000000000000;
      expv[39] = 165'h023e5e14a83e5e14a8e80d49c12ca1bfaa15f2fb62;
      expv[40] = 165'h02e80d49c1bf889444e80d49c12ca1bfaa15f2fb62;
      expv[41] = 165'h032ca1bfabbf889445b31259712ca1bfaa15f2fb62;
      expv[42] = 165'h0215f2fb63bf889445b3125971e725e55215f2fb62;
      expv[43] = 165'h0200000001bf889445b3125971e725e553a343cc16;
      expv[44] = 165'h04a9ba8828a9ba882874b865566f97ad1b963143a8;
      expv[45] = 165'h0474b865575efbf3ca74b865566f97ad1b963143a8;
      expv[46] = 165'h046f97ad1b5efbf3cb8bf748886f97ad1b963143a8;
      expv[47] = 165'h000000000000000000000000000000000000000001;
      expv[48] = 165'h000000000000000000000000000000000000000001;
      expv[49] = 165'h000000000000000000000000000000000000000001;
      expv[50] = 165'h000000000000000000000000000000000000000000;
      expv[51] = 165'h0354b4c9dd54b4c9dc3cb96b24c53a324fd1aca91a;
      expv[52] = 165'h023cb96b24d37effc03cb96b24c53a324fd1aca91a;
      expv[53] = 165'h02c53a324ed37effc096866de2c53a324fd1aca91a;
      expv[54] = 165'h000000000000000000000000000000000000000001;
      expv[55] = 165'h000000000000000000000000000000000000000001;
      expv[56] = 165'h000000000000000000000000000000000000000000;
      expv[57] = 165'h039bf4a9c99bf4a9c8e583bfd1e466de4a2fd9b742;
      expv[58] = 165'h02e583bfd181dc65fce583bfd1e466de4a2fd9b742;
      expv[59] = 165'h03e466de4b81dc65fca95ef12be466de4a2fd9b742;
      expv[60] = 165'h022fd9b74381dc65fca95ef12a475ddda62fd9b742;
      expv[61] = 165'h020000000181dc65fca95ef12a475ddda7e156f09a;
      expv[62] = 165'h040345da9a0345da9b7c15a8a9a558e9ec652c4d9a;
      expv[63] = 165'h057c15a8a8946400bd7c15a8a9a558e9ec652c4d9a;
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
