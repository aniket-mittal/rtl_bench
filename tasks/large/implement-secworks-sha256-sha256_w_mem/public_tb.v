// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 521;
  localparam OW = 32;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  sha256_w_mem dut (
    .clk(clk),
    .reset_n(in_vec[520:520]),
    .block(in_vec[519:8]),
    .round(in_vec[7:2]),
    .init(in_vec[1:1]),
    .next(in_vec[0:0]),
    .w(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 521'h0b814ee9cac4b3612236052802d6d3a3633a55745600a0a9d5ebc1efb517d647369340bfc64a039f966c6a6775783cf897a7520855bbc915eb1f053332c006c9f6e;
    stim[1] = 521'h0755207d7877b46451bf89655642d7e030b9e13124c414f52844bf04d3bcd5954f18891c4bd4601e4abbe0ba00dc8c7b9b66c814aed3b890561b9584f8fc031df92;
    stim[2] = 521'h1752569cc3cd5489c5ff3bcc55eb8389f485803ae94b13045411dbbd8f0634f1c543e349198797bd0a832f1b7e94303b2d8b6e01702420df6b2f2a3f8bb132765af;
    stim[3] = 521'h1fe92e240d199c60be50dd85315ba451c7d4edaf9904a90b8e62c938e423fd34260de3c296a3c75d022ef9e358e1168de8e7b20dfcce86ab79e7ea3ca71c393cfd6;
    stim[4] = 521'h1e9addac011f91ea8b60ec2598ad094ec8b4e0b12c2749aeb7cdc642f764761a33d11734235a47e860a86c019ce0530de4c197bc386a7de7887dfa29fba52f7f163;
    stim[5] = 521'h126a4f71a357b789de43412f499a97419db1c2449807abffa4cbd0bcc6fb9b2a76092459d5243886edbe09847c651c6d4d7f86459ec893f86161d460d2fc74d2a8f;
    stim[6] = 521'h1460146826494473badd665f8498d0f7d24d1dbdfed56fdd64c5fc473d8a838bb71c8a064e389c6d9fe1bee518409dbaf555b19dcc33e90716dc93aefd65a7736dc;
    stim[7] = 521'h1bf3a0926c1fc2abbb28d89775aa8842b1dfdf6f343167e5161b263c89934a73efcdab24f386654b4e9a2f7ff57ea2dda2e322daf58068b8c487681b3d4f79bb5f4;
    stim[8] = 521'h193885cabb7dba8a6d2b384f41211f8b4f195ca260d3b20fe6724c2da0b2ea40ff43bf46a48e5f9ed4420c05e95092ed974d1155632c58b83fe1bf07d82a592c333;
    stim[9] = 521'h103ead9af592c0027654e486426766acea96cd1eac7eb0ff80fc1f581f39f5d7811548c03c0273fe51a44e5660d55f4db3981de742012e3126196ea2bcb0e80d2ba;
    stim[10] = 521'h1ae59b4e906ee129bb22d4a03c579f8245020b2f3f42ab202801b586bb54fb8be19d5eddb7db240a50d7190de56a9c2a2fadd2a9ef0f84241acbe32f0bbe1d675c1;
    stim[11] = 521'h1eb658a171c1618818467f87206074ca33389707335c3300db53a9c449116f3040ac8765b6c9f995dd54ca229a2e81d74292e284694822ee7749c9beeeed6d84adf;
    stim[12] = 521'h1da401cdf569123c553a3e5e92ae193eecc4615cffaea7071eead0d3fb9f83dc9f325313a8b740a92f52e5125a5c825ad1f590e07f92144dbf66ec8d478c454d8a4;
    stim[13] = 521'h063dc56af295c0d82cc1f85caa50816b8c8bad9349182652a2f5e9e660668484a52b0faecee8182c561ad90324355c2a0900507cf3f8af56ba796062d915fa0777c;
    stim[14] = 521'h1eb092aa3024d840147690fa1e0af39df67b749eec1415d41bafff2a2c60222cfc8dbfe93a176b6fa7eb7bc76a639049232812341c7dbe059cce62718760bdd5227;
    stim[15] = 521'h15043f89b5bee69c2abb4c4470b87eab88c4a6669b856fd04fd7a498c3741be403c5a011e88b205d6f883a10e61e86daf694a866a3b54e63f98d8e0d9fab0031efc;
    stim[16] = 521'h120c2a3e7496cea3e6ca0c0d923ba969669d2c9e4444d31672ab0b380453b382ca6f685776c37bd64afa7cbbbd7b3c78a33a4e5b1bfaba13419d203820e4f204c6d;
    stim[17] = 521'h1ff7e4fae7bc7eff216a4175dbf7547dfc6c6e67a05ef9d96c2c595a45004ac661736e14e0a4d8f05c9465afd5faf49448b8bb73d445921bfb976e322cc9c0abbbf;
    stim[18] = 521'h1250c3e45bef07b7da31edfd3b692673f11a300beb7c900e8a509b96a29181255222783f6114b2afbd732d9df27d8749260d8ac8ed55ecc14c46136bb515a760fe0;
    stim[19] = 521'h187a3fefa8fbe55708305557a6244d0f688151eb42c6c8a5d5dbb78da878e82a8493b336784cba865cdce12028e81c05ea513bcab3b59184af53c8f99d6106451d8;
    stim[20] = 521'h16bdddc37e7e85e3b179222ef4fc4b108fb619cf84d41a1479a7d6b3d801ae51dfadbd9fc5060f0f2f9988a25250c49c3aa40fdf1c459107b92d1f25dc76810c09a;
    stim[21] = 521'h110f65bca5b9090999e2fbe24aed2eb1f8c3cc414ec5ab4ba725364235a6f3c83cc1adedfb8774be0766171d55a1f10d1b4294cebe35532739d7a78f14b3073b1ca;
    stim[22] = 521'h12b15aa735a33a60dff52d52ef04571415e1be3240f023eb30186a57c735094638ab6771f1dd30013819c8bde4874c1367f02b2049a55deb6e7b0b4687ca11ecea4;
    stim[23] = 521'h137ecb430fbef1830fc4044150918786fcd25716690c81e65bc4b82b70f544e67f9e44bff6f17287a0fe5f14928a9dac6f003a8b899541f6ff864c958d6841fc872;
    stim[24] = 521'h1c51a3ca7900babc855591070e649f2b04192501e3721e79e3b5158b961e6a4b0bca6d9cbe5f2cbfa92627de331a6a8b55d1dfbf6633892c7edbf20d0f1c32ccee5;
    stim[25] = 521'h18403f0c57a1e4d90318ea225c6b03ab5e0a63f671c558f1505739b78072ea5286af2aaf1f466a62776e7d251fcf4a56bc60d35c0f29f7fefbd6e5d09e063b0c9e8;
    stim[26] = 521'h18cc2baa722918fd2ec775bbdcb91847a22e591a8bac65e2962fe0b00d761c336cb4f261d701423e72da4948a23c4195e134f00ad32f970ec171c92c5aa74753c07;
    stim[27] = 521'h1d3ea4f47ab259ff8f19952f53eb909ec2fc65c84b84251a56727df65fd892fbf66ce8e88444a02c3ec0385aa210a241ed73852b7b04994348939362c0627b7a5b5;
    stim[28] = 521'h1647301fc59bdf2f5ec4ba458ef742b788efea5fafcb2c1e037efa6600ed0d7f2cf387f32870927e7229f13e6e516bafad16cd2875c1a2666a992201c206ac24abd;
    stim[29] = 521'h13c1b2ee6a37775d11c15539a8d62eaa04a234c600ec04f8ea3079a7d1534333af0a8c5f6c020564f3c26abf628f277bff01765c9ec9ce6cad5d5eb5b15dca92fd1;
    stim[30] = 521'h1fa52e78f5b42a428f33121ae50d5dd2716075c9cd1a026fbe0aa8311bfeadeb16cb2c66b149540b53e5b6cad3e402838110b4134837ded10a9ba0f3765a601bd0f;
    stim[31] = 521'h12fd429aecec68689c7614a2649e2feb7f4a03ea2617bd07a4c3e73edb68f82dbbfb7af893d622893167bbbb878708ebd13a15d0339a077eda990a97d609367f789;
    stim[32] = 521'h1a2396b6d85a4797cd4eafc5824fb9fd128c439138d64205305c02068db714d759af1ff7a0582e25976191ee95b775819d5c5ff15db291671de567613f2629ac87d;
    stim[33] = 521'h169dbf6764e94d6291975f619ff1244307f57ae74cdd8be4f445753f9a28f72011f69e64740b099d7958fbcc779379cafc943153720f67b184a12099b1e41167de6;
    stim[34] = 521'h19516a69c302738031193cd8112b9416a4ba872c02961b6daf6bcd7ed759e9fdbb43102812e0932b812903364685913048cb11e117e6f55a8be106fadd3ed8edd1c;
    stim[35] = 521'h13223813ccd1ca6ddf8cd53ff061f5ac7169f380f5e9692e48d97540345d27c86d1484b40ce82450395563388a28e69e4a9973f3c6751aaaa038cfd7c99ce357a19;
    stim[36] = 521'h1ea51e7c0c7f4dafdf3b1d1c43b52418fd5abefa943960e8996d5bc9d97e0c5e07924e6c1db0d98c5b86daa79b681adbfb31e2a42c36fcc1e350214e9df7ff6024e;
    stim[37] = 521'h13469d7732dda54fa9fa9b5867acb3623c49465833ad0abb9047d8a66bf23676b30b77c17ec0a39399faa7d55259e664fe06b3e9e6d667069f2dd4a649980d87aac;
    stim[38] = 521'h1c809c14c0e8291053ccdc811238bb00a1a81161ce5a99653e0aa00b7a77723fb7610091090b797b4cb8ed31ee8bc345a6078a7b4c7be2b77049a08a7dc3b73a9a7;
    stim[39] = 521'h1fd1e8693df3ddc6f63480cc7853f370ff5e3eae6bb8bb5f238248c13fbb1e2eaec69af69efd880614310fe366678fc407507ce3c86c5e0ecf7a5d3a733d3dee08d;
    stim[40] = 521'h1fb2be07e92c760891c815e9260c7baa4543d930197bc4af0fabde0df98ae88e5c44bfb23e36932e9afcd2172e86843d012802fb1d2aed79a329feea761cc2cee5a;
    stim[41] = 521'h1921ebaa396aa699b290dc4a75c67e54aaf66031e23fb376a9f53d76f63363838eabf0d70c4ee6294ebecba9813879aeb3a53e564a3e8756ff3e7916b9683f575f3;
    stim[42] = 521'h109749b4b112e7585eb9d5974ac5bc70bfe379c0ffc54950f3c6c4aea8e063ee0216f7de8c89db78a2029f1c356599c011c38b0cf2f9e472f147d2a6b8313bf1593;
    stim[43] = 521'h1bc181fb2296fa29ae816277e2c39e8ee1c703300f5d1be826347eab1580bb3c1abd89a373be2c7d4e33a7aabf945a1bc2fe8a219493e22a776949b6bdd82cbcdd6;
    stim[44] = 521'h1c9ae3cba0982a65e0a72360daaebbaeee64228573de07d24ca29cf6bba1130497f2548a148a5f9a4b12a46157c03182a2e58ed8ae0ffafc3e3c80c78ccc15ec07e;
    stim[45] = 521'h1229ba74b4f6d67eb72fbd9ff239642d4bf5e9d3a39b8dc5521f3bcef264abad37546fbee73f1ffaba4d903181877dadc0db6212846502747e524b34120fe0629c3;
    stim[46] = 521'h1688c2a7612972e66dc225d445a4b93ec2c8717b18ff2a9f275c1810031b957050e9dae34f9475fe1ae7bda8dc5b751579efc00de4966a425a89e25828ab0d0473f;
    stim[47] = 521'h121af9c23ca42b4eee3c887176967701a3fb5b194085021fffeaa792541615b7b87a86368ed6ec40401352de4f4cc3347f05813a841520998101ce59634c2ffae28;
    stim[48] = 521'h1797022f30e717e1000ae6d579236c1b4acedbe4fda3c83cb7ef08c2d010472d37f4ba41d50e28fbfe75d466ad7981fe7131da6f0f9aefc448c785168d97ae10961;
    stim[49] = 521'h13415e36af5162c3eab0aedb815b9f3a2bd093cdb1210183ba49244e86f3bdd6657a33bdbca576bb12574b97ac7cc7c8465d0c98a55cd7c30502e01dadb2615219c;
    stim[50] = 521'h1303a1eb525bbe4736bbca1995815470935adfa8f71b7c6ac69ece983abd1efd44ab873d9e30505dd655d0338e6bee9f012b46c156813ba8b8c6e1eed467a822c90;
    stim[51] = 521'h169e3320127016bc48dc5047f7abc455a241abe370dc5db00b02ca9bb964bf53c0e5f2eae91ff1b3e04936288d84b5ad8ec6a0ab445bfaac7df7cac52106c8a34d3;
    stim[52] = 521'h1b369a4415f4baa10d75b043eb2b9402b6e90bf9200c514d35657ac95ee2fe14ad8f7c6faf60b9ea24d67114a7c6438740ee8561c940f942bd703fc380ba70ff3cc;
    stim[53] = 521'h15b6ed35a8fcd13d04820d6f8474499b0bed9f11ef6a116e9d815c92756e7f581bfbfda8193e0076962e2481dc04270ef40cb98237f3b05f1ad724d8511c2d6a432;
    stim[54] = 521'h10a950c4db421e0f8cccd2c637cafebee9b0ee892fb60611f23b46658c9895a7b2aaf89d215ab98c6b1197337e516a03b1da0824beb4b6188944b29535c491e475c;
    stim[55] = 521'h176bc0fc36346858b9015573bb66cdee910440f06f3ba52b3d66af27c8673086a9217ac40595bf7e04b678ef4668b5548612d8b231bb7297227752933dac358fc5e;
    stim[56] = 521'h1edaafe0cb316e3ffb6f8a01fdc4a25fd5e4a0e6a4e8cdddb4a2501164430523602732c4a902b6e6163f187e93d91c1a43481f7d358fc643e1a20ee5135216a6ea5;
    stim[57] = 521'h12420f1a73e3a14d110df86cb8934f0739d28234d72c5649c19f1530e8f01d620acb6542c80d7ccfb20dd07e609df0fe6e90be54b76ca631d4b9a7edb422457ee24;
    stim[58] = 521'h1f680e2ce9dea7437c8770ed1b9eaf42a88319497ca3eeb531598295d687b116425b0b491029fbc6936ae9f7f5daf2e2a3b7a023adb5f588532bb8fed1d77125743;
    stim[59] = 521'h1d91bf383b66c444677a83bbed07cdf0a39603dd034aadc5275faad24c21ce807dacd4c41d04b2ed97a5040b0a8b7cfcbf874ae4d2563b3c81005880e09cb219d1c;
    stim[60] = 521'h109858c11b7b428ca03080e120361cb650665b6346dfda2549a4ee3d6b2e90772d7344328f85d21d0ae8ee666d5bf3a092f17287f16fc6dc61f61bf9a0e7e518bc4;
    stim[61] = 521'h109c8f22f435ff61d10eb3c30c0697958fd0dca3afa5fbdb37c8a873edda3438916fd318e9affe948d9cea22c5e6666b57bbe928aba6dce3f232b4c5076c414dcb6;
    stim[62] = 521'h1a369d1d56b23b2f05bea5ed81b332fedc05661d5befe34382864f5c8c7d09330b2c792ca8a42c6d0d70fb78d01f6548b863a98fb528caa279119b27e10e720d9f7;
    stim[63] = 521'h1c5f775f0422aef52f810e9476dd70e33b54d22729114614fff0ab7898deeb9fe574c676a71d134fd8e71da6646938ebcb6ba22fc8a8119f65eca9070f0527bbe51;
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
      expv[0] = 32'h00000000;
      expv[1] = 32'h00000000;
      expv[2] = 32'h00000000;
      expv[3] = 32'h00000000;
      expv[4] = 32'h6a9dda93;
      expv[5] = 32'h7d8ae476;
      expv[6] = 32'h74fbf9e3;
      expv[7] = 32'h74fbf9e3;
      expv[8] = 32'h9e7ea3ca;
      expv[9] = 32'h143a8c7d;
      expv[10] = 32'hb1f8e126;
      expv[11] = 32'h5a2d31a2;
      expv[12] = 32'he171d64b;
      expv[13] = 32'h00000000;
      expv[14] = 32'h00000000;
      expv[15] = 32'hc729931e;
      expv[16] = 32'hc729931e;
      expv[17] = 32'h1fafd9db;
      expv[18] = 32'h5722c6ab;
      expv[19] = 32'h5722c6ab;
      expv[20] = 32'h5722c6ab;
      expv[21] = 32'h003cbef8;
      expv[22] = 32'h5a92b10c;
      expv[23] = 32'h5a92b10c;
      expv[24] = 32'h5d435a83;
      expv[25] = 32'hbd73d128;
      expv[26] = 32'hfc404415;
      expv[27] = 32'h9bfa6718;
      expv[28] = 32'hb50300a2;
      expv[29] = 32'h1d80b699;
      expv[30] = 32'h62fe0b00;
      expv[31] = 32'h48143eca;
      expv[32] = 32'h667a8376;
      expv[33] = 32'hfe127618;
      expv[34] = 32'ha28f7201;
      expv[35] = 32'h445753f9;
      expv[36] = 32'h5f3eb9e2;
      expv[37] = 32'he4128040;
      expv[38] = 32'he4128040;
      expv[39] = 32'h6a39d69a;
      expv[40] = 32'h43c40c14;
      expv[41] = 32'hc27ff2af;
      expv[42] = 32'h4694c01e;
      expv[43] = 32'hb68c88fe;
      expv[44] = 32'hb099f991;
      expv[45] = 32'h2e94a9e3;
      expv[46] = 32'h2e94a9e3;
      expv[47] = 32'hae7bda8d;
      expv[48] = 32'h3e1d0061;
      expv[49] = 32'h3889d947;
      expv[50] = 32'h3889d947;
      expv[51] = 32'h3889d947;
      expv[52] = 32'hf913e1f0;
      expv[53] = 32'ha89e2582;
      expv[54] = 32'h52ba35f5;
      expv[55] = 32'h52ba35f5;
      expv[56] = 32'hbd9ab72c;
      expv[57] = 32'h4b678ef4;
      expv[58] = 32'ha6f1bfba;
      expv[59] = 32'h595bf7e0;
      expv[60] = 32'hf6188c51;
      expv[61] = 32'hf6188c51;
      expv[62] = 32'h43ddcc92;
      expv[63] = 32'h534752cc;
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
