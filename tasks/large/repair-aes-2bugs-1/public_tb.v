// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 389;
  localparam OW = 130;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  aes_core dut (
    .clk(clk),
    .reset_n(in_vec[388:388]),
    .encdec(in_vec[387:387]),
    .init(in_vec[386:386]),
    .next(in_vec[385:385]),
    .key(in_vec[384:129]),
    .keylen(in_vec[128:128]),
    .block(in_vec[127:0]),
    .ready(out_vec[129:129]),
    .result(out_vec[128:1]),
    .result_valid(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 389'h00621231e81a45999002282d063c5f87d5dc012043fb6caaa8cef0e8094d9fcab8dbec8d4f740c9eadeb1e6d7b46a036d2;
    stim[1] = 389'h0ea8b61c567333d88bed80a2f6c4f693fa3020ad1ec6c0b2cca15c92813a9ff8ca9e9ef87fa9babb6a948a7b2d01deb94a;
    stim[2] = 389'h10a37ebc2bcceea015a6c48a8d9692d784c929b2db58ed9aec395afc5606fea0730c52d0a96f554a3a92e2b85c715a4406;
    stim[3] = 389'h1306b9231340343d1e8124c9c57ef316f1a3469566b759e09ac48f9dd5cf03d9834bafdaa68fb896fc00c11abfa7feff25;
    stim[4] = 389'h1b6b6758ec781ab6f9e5048763520b42e271963cb9407de61602d63a5ecde5bd15efd8101d528ad0365dcd759eb4e93728;
    stim[5] = 389'h1c669bf0ef0ea1c8a58ecfc545f426daedd769b10bb8084fad8792b6b714acbcf615c0ffc1f42bcb9a25cf2fb74a6f6b63;
    stim[6] = 389'h1508670fbbb7cb8de8182755544068f96914a7268b3b9616d1dfac5c4d5b2a6de7cf5d48c0f067fa067159943289093afe;
    stim[7] = 389'h17ca83d9b30f9c2d9d26a4436c5c70fe484c9d1e7e7b66261459b0c4a361ade2589b2cce1ad72af93a9eff0bae09067862;
    stim[8] = 389'h16ea34cb68c9313d1af0af7593b26d03fe49aab52650fdf79981e32ae544f6d226ef8e0a35d19d7e51dab90bfec1c7b578;
    stim[9] = 389'h192c995de1288cd93bba38719413b968c53794044d31a4abd8f732f1fd4e2af1f2e732b94907601e56fad6def10251b384;
    stim[10] = 389'h105708a4b947fb8c4634d4fc431ee066e461c27d6d211a1dd729248952d9875c8ea2e7bfa569eed5d2d09a514c91f4a2aa;
    stim[11] = 389'h1b6ba058b06dcf2bddcde794706ef1dde88cc44dd30b39a33215c22642797d9c43d420421ca456962d80d5df47af528e7c;
    stim[12] = 389'h193cb64d062c048064ee17b513312f4ca01103a216019a2aed1e24da72f32b7795d6a16ad4199f16edfdbcf75031f85df6;
    stim[13] = 389'h18a3517102ed86955fa2468b9da49fc0f28537744fefdbe520367f1177c73667c06055b896b9d6f9169a3f2cffa4c3faee;
    stim[14] = 389'h17d8bbbbfb8226b8d0464ed7c0b55083bd63a84b0b2df7e70c506fbb08f51074ede65bba00216f7901a3498cbfa165e4ac;
    stim[15] = 389'h1bd9c3897d3a9c26ba47877a65b3b3bd391ff6a1483da8fe7f592d8a2a78d1351aca5f01751a9180ca9299d6965ceb2633;
    stim[16] = 389'h1ea22860443ee24a0ed5a06c3a48dbe79fe036b1c3b57a926455e0a0ab084df724f0569166be0102f0fc5b190e0bbb06c7;
    stim[17] = 389'h1a143c05caf451eae5294129813ef6f246ddbb87f4cef7483fe9b6f89077cb296292a4a0c00b1cfa5b5838b11b8b349b8f;
    stim[18] = 389'h10eba500898664370777e58fcb3cd9e58d55ce64fbec928501b6def14cc0e8ed4420d8a97f79da8a0414963c0c0dc6f088;
    stim[19] = 389'h1d76510d2f41e5731fdff7f32c0e3ec2b3022db458d18eae968ccb533b2079aaae878e35b88c2e95e64c5ae21552d832a3;
    stim[20] = 389'h14be64f94462cc981e8faa9e9c994bf2272d40e6ef5d3f9eb394ead1a11ddddfea89bfaaafb4a0a03b09ad24ce4a274b06;
    stim[21] = 389'h1b5b834ab3d0efcfd203a3e6b239689c085d82af38385c1c7bd8d2eebb9c3fd1b3b4a07157b9332f2f8b04fd44b3646cea;
    stim[22] = 389'h1f8991bd98d43f26059b81c14dcd0ec00ac251eed310b0c43fb96cf9cfc1d95336f9f9be6607e20a71b939e030840c4ab9;
    stim[23] = 389'h1e0a904932b8ba9f5e3b305f27778ee43eb8f9348988baf26c7e8cddfbe55cfe98d22b1e10e6205782ab9709f74e1d32dd;
    stim[24] = 389'h1674f7baf64080346e5bec579bf3cd149c34ece08aaf7c239897db327ef5c06908612aa7b5fee8f70b633e22f73447d94b;
    stim[25] = 389'h143c37c967ea5789424ab07b49bf09bbf5029aec6499c597a92645f33c6d5d442a3c58eb71444008919fd7b6e3cdf2f0f5;
    stim[26] = 389'h1f4fe5126aaee45feae386e73c130333b37b996566b4ef80fd3129f1adb1ef3702d132ae2746baeaa7659a393346f8eef9;
    stim[27] = 389'h14e5ba85f43b38fef8f44dfce4b347ff81eef5fb1671eb2a7da7cba6df187a77081e48a975d80b20910b96c04cd75f5e34;
    stim[28] = 389'h19222adbd7fa8d05a227c15b11e9c018642dba69989ca5639e11bd49a8bebe8a869700dba542ed122a9f2736122748dda9;
    stim[29] = 389'h1a7cfa7967fe8aad0f745e1697ceb0e2328198d8dc2ffcef72125792647a6b485ee3fb3f31f372587df7dfb11a6ebca0b8;
    stim[30] = 389'h1f68bbbac1496f733547c389bd5d96ece5b5651a12583c7c70f8207307821d7bdc8e7051fac8c9f2d0a4697fbbf82b1feb;
    stim[31] = 389'h1d0d0ee7e58726bcc15e23d6a110eca1730bbebc07d05c54bf5baa40d09bec0dd019c6697ae801dba7afab44e1bf0ce006;
    stim[32] = 389'h14944ffe6d2aa4f73fdca348d6341e4f6c004eb6e898a2dce69e92e4c0fa131bd50e77bd1fb1d5f06340a705eaed47fd83;
    stim[33] = 389'h18f0e8841c64fa7eff1467d2173dbc7370fb522ad937207a20a0128a30f7f9c3c157cd96bcee36dda8cd731d85bd185bdc;
    stim[34] = 389'h1dcf59e435f9d3a5ffcbf6f075e4270ff467386bb9139b388a7a20ce066dcb5ebb99910cccebbe2aa0fdbfc1c5f443d5bc;
    stim[35] = 389'h14db0818aec6c8bedaac880c3c0bec8b93fedbac3aecd4096403f671fa4b58127e2cdb3c6f98fec5c36322c5abf84e8b32;
    stim[36] = 389'h1a90fddea7a649b234e5d45b99a4b8a63eea3261279bb5ed77174c6a25c2da500ec73e93c2a4be92e0e91200fc624275f2;
    stim[37] = 389'h164c6421387f226635dc02eb501749dc4d3a877ea70ef99b5af3686b4467cb67d02ce50192cfd9cbd1f88839a5283b4ccc;
    stim[38] = 389'h135c3d9b8df97faa1d845803145bf019ecb3b817cc018338a9fc22ce1f269e3f01df29cf8a71ec4a95208131f81b404934;
    stim[39] = 389'h1e0890112798f2f5b48d798de323da9ae24bb4a8b89f94ca780f668c36bd9e66ef4a33088e226ac2afa5a7bfd94e65d33d;
    stim[40] = 389'h1b1559f3fd3207deca176dba24241a3023bd80aef6f2a2c0044de92b4fe8e560066c4e36907deaa6a53f1a48c30487f31f;
    stim[41] = 389'h130054d03396422d6ac8edd4f5f077f4a0fd41a683eff691b65353d3d583017dcd40934366fa6f4a7cd6e105061b2c1340;
    stim[42] = 389'h1678e1fa402c5f9b99a9d90f2a2ec276033d53988d6deb06f655af1ada82b4b96fd79e450edd158e2725c0cfe081952ba7;
    stim[43] = 389'h10a0a8bb86e0d7984b61abcce3999f1c06295898d750f152766ae6417e9e6dc687cd0d8f522869fa11571bb66e0b2c5944;
    stim[44] = 389'h187eb087e854442c3dfdac2379eeaacef9d3cdc233713f52476929e405169931712cb91b1ab99d1bb4f34adb4455b08285;
    stim[45] = 389'h16e7a30f393d100c97a26da2116971bd58ba64d174a8cea052ec80d307c49a42f74ec25b6f135adace9b9001d0d11922d3;
    stim[46] = 389'h1991024995531fd5c20b81f96b0767aaaad6cf2e728a52be0961730114d615b41d88b9a51e706e25e830996bca4186fb83;
    stim[47] = 389'h170295263e4728876fec92619b122c9f0c280d64e9b32f2c1afb47dbfcb8387278b85c19e74d3d025197a7befba61d9092;
    stim[48] = 389'h1cd79dbde6b0c63bd75e4c32b153ebb5e134496f37a7d43b68fcd0ad84570b0c57bd2d9334b68bcfdd934fec50a3209a1c;
    stim[49] = 389'h16d27401da62ab8744a98c26ef589553725b1fb55ad5df19c6eb58b25bd430187fcdd6b6ebf50b58114e542b8775f94dde;
    stim[50] = 389'h19558a3e5a8baab88c5475c2a89be063d853e1f1c7ffad03e6bc89d8cf2b3ceefb375b6069ae1dac10fd8cf88b41116e28;
    stim[51] = 389'h161373e75855f861125ad61855eaeae885fb7e89e44324713afbe012ee76a42c5ee89455a4d81fcfe74a623e303ef86be9;
    stim[52] = 389'h1d09c9054d90cd63036f9d319859d73082be22c5ee2e04381834c1f6c0990e0423ba53fdb9d93781cdec6d4088a7c2ba34;
    stim[53] = 389'h1d30a9947e4027ee3a9e343d43cef807e1b1960bc614de00a0c544a8c587d7d26e14b83bacbba28cc28e92f9e6750a0a1a;
    stim[54] = 389'h1f4bddf57d08d0012a663f68425df27adeb8587fe954ba12ac1c92368933121e3ffe71f16b0dde383108bdb60ac2fff8a1;
    stim[55] = 389'h1fa9000873a35c6ef09bb72ffec077064a706ea51f7bd439ec891908703f5a9953f69352ed2d5996bed4ed716af76a5557;
    stim[56] = 389'h180d48a6d94f503b4792353b50496fa83c1c3ab7c92fb4e5406179d71adc22d09f732d96899822bcb3fccbed9aab16e614;
    stim[57] = 389'h11f4baf0ed4f530879ffec7d19b59c8dc8967db55e79a183000b829d152bc96cda3de5d7b576eb7c6181ea6670a0951bf6;
    stim[58] = 389'h15fa09c2389fcc6a2c7e53edb1051e38ef4b2fb6b024a7ac584883481ed9142e4d01cbcd7d4a75ca4f7a4bd2593e1eb46a;
    stim[59] = 389'h1519a7699ab12996496cf8fbb33018efd1ec2f3c79539dd4eb825355a3ab748cfef75a21227c9c0b4362fa58b94c183a2d;
    stim[60] = 389'h10c3681d90dd3c1d774c22ab0e106ebf27266dcf3b17d6de44df41860f1cfbb28202e3ef1050fef662c33680b7c1200b7a;
    stim[61] = 389'h166db72c5a655df78c328d9fb7d2e98bccb7005c81bf40bc2d87c78d618e50c14fa31bfacb43f37f89f564f90d687c0a49;
    stim[62] = 389'h1173fff3c649f4c4988f73b5879fc5b2441a1ea48a5d496c713b5215b04f80b0f8e57c5c516d9cc537682c0e3db4a8e596;
    stim[63] = 389'h1e0cb3d77e63a004c353e0036361b1f7c19de650f23fa25ecb58c047d00249f1043d4c75adb93d6ecc3d88d9d08b4ad721;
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
      expv[0] = 130'h200000000000000000000000000000000;
      expv[1] = 130'h200000000000000000000000000000000;
      expv[2] = 130'h200000000000000000000000000000000;
      expv[3] = 130'h200000000000000000000000000000000;
      expv[4] = 130'h000000000000000000000000000000000;
      expv[5] = 130'h200000000000000000000000000000001;
      expv[6] = 130'h0c3d67e48a5b06f3cbb142051699ba03a;
      expv[7] = 130'h0c3d67e48905b65bebb142051699ba03a;
      expv[8] = 130'h0c3d67e48905b65bf1b9ef9dd699ba03a;
      expv[9] = 130'h0c6c6c6c6c6c6c6c6620fa46c94ded6c6;
      expv[10] = 130'h1f79e3c073d5dd6e6be4e42e4cccec34e;
      expv[11] = 130'h0788a662bc7bebe57afb190d934c19466;
      expv[12] = 130'h1bef775f9c7bebe57afb190d934c19466;
      expv[13] = 130'h1bef775f91fe9613dafb190d934c19466;
      expv[14] = 130'h0c6bfd3abbf7c791f087af63da615b112;
      expv[15] = 130'h1bef775f91fe9613c649715e826f46688;
      expv[16] = 130'h02e637ea210624dd44c07d1b5bcc7e1a4;
      expv[17] = 130'h1705d5ffe10624dd44c07d1b5bcc7e1a4;
      expv[18] = 130'h06c174afc3a48093e8c26e6e3e4b7f178;
      expv[19] = 130'h1705d5fffc8f22cd90522c1c5bcc7e1a4;
      expv[20] = 130'h20e3a39f873a4c0efe5687a33ae08c482;
      expv[21] = 130'h0c410782bc9055e46e87bc4f7320d7af4;
      expv[22] = 130'h10522c1c5c9055e46e87bc4f7320d7af4;
      expv[23] = 130'h10522c1c50522c1c4e87bc4f7320d7af4;
      expv[24] = 130'h071bd88aab6ff2004098d171c1a6157f0;
      expv[25] = 130'h1dc76126e833bb268c68cdf281d935e34;
      expv[26] = 130'h128d0abbde5b6c9be5b3f61e49326291e;
      expv[27] = 130'h132928165f0ebca50c68cdf281d935e34;
      expv[28] = 130'h022d3d7b53f42561c5b3f61e49326291e;
      expv[29] = 130'h022d3d7b53f42561d89ec64449326291e;
      expv[30] = 130'h022d3d7b53f42561d89ec644462d2853e;
      expv[31] = 130'h0777e451254a68fb880568ac97c9ac704;
      expv[32] = 130'h0a030e7508e6855218ac754fbd6a2a5e2;
      expv[33] = 130'h0e81ed815bde8c5c280568ac97c9ac704;
      expv[34] = 130'h2e81ed815bde8c5c3bde8c5c37c9ac704;
      expv[35] = 130'h07a1dbf373040f0ec947ddd3f5b7bbcb2;
      expv[36] = 130'h0dd4b076b15e3e44992753e3bfe431d0c;
      expv[37] = 130'h117afdfd1c4a9821e947ddd3f5b7bbcb2;
      expv[38] = 130'h117afdfd1c4a9821eb9a332dd5b7bbcb2;
      expv[39] = 130'h1bde8c5c36a95db80a2f9882bfe431d0c;
      expv[40] = 130'h1bde8c5c36a95db80a2f9882befe10eca;
      expv[41] = 130'h0562262007ac8bbc4ea8c3d983a26e3d6;
      expv[42] = 130'h05622620117191a76ea8c3d983a26e3d6;
      expv[43] = 130'h05622620117191a767f31d24e3a26e3d6;
      expv[44] = 130'h1a1dfc9026ce3c6a0da10f74a49b216be;
      expv[45] = 130'h07dd8d88c709fd9acddc45069f8d78558;
      expv[46] = 130'h08f53782808afb76df359beeefb61290e;
      expv[47] = 130'h1a3077130ed250694ddc45069f8d78558;
      expv[48] = 130'h053dfb8d196409a77f359beeefb61290e;
      expv[49] = 130'h1a3077130ed2506948a77dc50aa0b5154;
      expv[50] = 130'h053dfb8d196409a76c6e2557c1c4e413c;
      expv[51] = 130'h071a5f700898696afec656b5852b0ba6e;
      expv[52] = 130'h16cced28e7cd938b8e8cbfe4f13866240;
      expv[53] = 130'h36cced28f6cced28ee8cbfe4f13866240;
      expv[54] = 130'h16cced28f6cced28f6cced28f13866240;
      expv[55] = 130'h16cced28f6cced28f6cced28f6cced28e;
      expv[56] = 130'h02d77979c34df58438acacced53a15e10;
      expv[57] = 130'h09ed90b67ca20076d14b86f733c26997e;
      expv[58] = 130'h09ed90b67ca20076d9f4f65b73c26997e;
      expv[59] = 130'h09ed90b67ca20076d9f4f65b7bf04bbe8;
      expv[60] = 130'h085313aeb422856929a85c7165d3d623e;
      expv[61] = 130'h1edc4ea7f422856929a85c7165d3d623e;
      expv[62] = 130'h1edc4ea7fe33617489a85c7165d3d623e;
      expv[63] = 130'h196399af0f8561508b095653685c9b67e;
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
