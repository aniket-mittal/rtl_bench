// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 259;
  localparam OW = 133;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  aes_decipher_block dut (
    .clk(clk),
    .reset_n(in_vec[258:258]),
    .next(in_vec[257:257]),
    .keylen(in_vec[256:256]),
    .round_key(in_vec[255:128]),
    .block(in_vec[127:0]),
    .round(out_vec[132:129]),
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
    stim[0] = 259'h01eff47d758eadbc11da703c0ec01acacc7eeb7cd82bea4a5770f441c8ec4c754;
    stim[1] = 259'h11298d0aa4bc8433cfca898b86404d631e967d1178763b7a90b59dd0131886b07;
    stim[2] = 259'h77ae33546cd53d7d48a85c7b4e6bc64b1b9835b71ff55ccc4f97ab3f8295a3476;
    stim[3] = 259'h43ce20c528392df2146361843565155284ffc7e5265d1128029f43b531e4dcbb0;
    stim[4] = 259'h4b9ded89b1016a2133daa5fe67f3bf661a4afc19350767ecee80e8cc845d2aca1;
    stim[5] = 259'h6d2b8eafb0b3149e457f7fed806cbf573f6ad27d20cfba6aa9e1474366f0c7053;
    stim[6] = 259'h4dc9f5dc0a6f1f325275ddddc1e4920bf85a93bf8c4f621981ad6c32cb5eb4a4c;
    stim[7] = 259'h40dff5ae2e1347c406a93560f78a50ff09c52b76b1018eecd57a038da8b6f0810;
    stim[8] = 259'h56eff03fb4aebf1e6e481908c26979611bc368455f17b62cbb456e27b137c4e58;
    stim[9] = 259'h431a36bb451a9025990a07649e52e953d7f38368fc26c754a8b62d8d3f8505e41;
    stim[10] = 259'h5c7fe1cb4b96d481a92a70da4d37e44860965c79a72898cb10cd0e4eca409bdeb;
    stim[11] = 259'h771828096ea769a2a52b4b61a856dd53da3ee796d6e7c33e5a607113970220dbf;
    stim[12] = 259'h7c25cf7a064fbc61f917dd342cf9682325c4dfeaef7214b2a852afc727b910628;
    stim[13] = 259'h5463f9240c62ff70347ca3f2f30b6aac85bfb249c573abf4178e317d63522e365;
    stim[14] = 259'h7f4890c2f93cec595820e2e3ef0316f59b8193a7477bb683ea80384ea7c86329c;
    stim[15] = 259'h5027d8c3ea3185726d10e3904327bb8cb958b93fe05741ea179a1c9f2cc06f1f8;
    stim[16] = 259'h43a1330601b970b725d537a938abf6fe013beefe222b84158a907ba19e65ae2d9;
    stim[17] = 259'h7644c441f0c1dca5a703978af22376a4e63804ca98121f25fca89fa198dc14908;
    stim[18] = 259'h678c5d379989f9be470e29d07fe426e0494b74a91a627200d7b56bee037de53ed;
    stim[19] = 259'h58a5ee5e5dcf4dfa78b41df853b14ef1e840c09104c9589e8b037133617f4a45c;
    stim[20] = 259'h572d353fc75238bf76e8e06472308ca453d44116c40597ad7768232d714d02bb6;
    stim[21] = 259'h6b3e42508f582de7f4405c00c1e699bf34f0c0b7af496c83a9fe9975f7b3dbb10;
    stim[22] = 259'h7096450a78204662670268cb2686b91970ccdc3be2cc377637c5bf07969f41ea0;
    stim[23] = 259'h6892d577208b9223c729ee604253828db72b10b72324a681d3ab76265cb419dc3;
    stim[24] = 259'h561603de84a364078c0be9218c39a285d821746445a2ffd36d794449e84405411;
    stim[25] = 259'h4097bd3d702fefd756b9e8239de2bbf2a50af84465fe7594f2c7a00733ce3b899;
    stim[26] = 259'h538ccfedd591d04fead6898e7e963284f5bd2dc98a6139f467920d54bc4348893;
    stim[27] = 259'h78b7f6dbcac3a68d6b23bb273596f845a2411b73704f437dea59793f15da1d804;
    stim[28] = 259'h7b0ce6d7c1901a603797e1661f5a22c20806b6b91d30fea7de4ee76fff557e842;
    stim[29] = 259'h48428b52660a168cc73fb094cdceae69b6103a8f2eef5e632e1315e0b34bab6b5;
    stim[30] = 259'h5ebf5466c0031d3dc6c2701955d73ce3b734e3e93c2d744d365c598fee37c7e2f;
    stim[31] = 259'h63b1717ad4336a81d36b4c325ef7aae8eebdaa410c85b6dfe9016640d04326698;
    stim[32] = 259'h637e49b794f69d2b2ce9f45c709ebad94d53bb1193375666d37ee7e60a4d5ac84;
    stim[33] = 259'h63df7f5faaf169e8ad8d4ba6a7039387fc6f6dfbc99a7c709ac2d5c01b2053190;
    stim[34] = 259'h4e57e8fe263cb13b8538e120b3aa0dd3b5d6e7707f352ee5b274987fc41ae5e35;
    stim[35] = 259'h5324d81d4a562127758df40af2ba4f74deb9b3ac81ae5b5414f7825ee8f9dd147;
    stim[36] = 259'h548e0dce8b920022714397ffeee98db966b5117caaf8fb5896c540040f5771e65;
    stim[37] = 259'h5920858c9e7662de6d1848f8ff0be00eb9a2d42da0b5fa0849ba7541a6fe1a5dc;
    stim[38] = 259'h6901108eeb4a06632a683d81f4448269f493f7328b8696e254724fa85ccbdfd79;
    stim[39] = 259'h7ef66b5e82745a88768f0db9d643a9ed664f60da500797f1690d62a2c1f7c3800;
    stim[40] = 259'h4664503b2d4190b7428610444b563d0167306b15d0b1add96e658b16b85aefb0d;
    stim[41] = 259'h5584efe85db87b0520fbdf4e8c583e8707afbf1fc47dd5e06dad3aea33f8416cc;
    stim[42] = 259'h5bba674cf384336481d046ffdec2e4f0f2f9f68da6954c93289437be8d723b24c;
    stim[43] = 259'h5b1ffc8f035fd6fff8be8440462d0adb82d78445a7ef597d7cba3e342119b8039;
    stim[44] = 259'h56641b66509d7c218a37a91f16bf0fb5fc71fbc53906a2f3c8600cbaf1eeb0181;
    stim[45] = 259'h5b14aea47a5ccceaae8700041a89137c2cfd67ecca34fe3d631cab5d63081e93b;
    stim[46] = 259'h5d51e11ebfd2a95b7a0991994ed044a59c918322cf6d3f79201401024ab0fcf51;
    stim[47] = 259'h762523787f6ae0b6c2da8d67a61e049f206ac054810f4b78355678f6038f2c53f;
    stim[48] = 259'h59367c24ee5d2b2c917d039ab3df985039170fc1f14894f8d5eaec1a297f8fedc;
    stim[49] = 259'h744a8e61e2153cc54c4cb586d1408afc6f37f924e379bff131250108d5314be63;
    stim[50] = 259'h6a4b80591df934e0d5f602b45937f7dc5decae0ff72edf4ba49e653f1a2c6acda;
    stim[51] = 259'h6b6d38aa33bef658b7374fd49f431d9c96abce0a349e26f906d4472ad367b245d;
    stim[52] = 259'h6e0a61f05618c68f01290c67448fb9f191e8a827ae811f863f74b62c9555d0f20;
    stim[53] = 259'h6d3f4e518790bc3f97f4e4dfe6f19ff2e3dfcf1124c2ed7702a5f2f609dba136b;
    stim[54] = 259'h680b2c59c1554b5249f4bcebd5c2f031064192daf714117ffcc631d286c89d708;
    stim[55] = 259'h744ac298b53ce565f61edcfff8ed12c23e22b373af1944eed8ec790687e788095;
    stim[56] = 259'h5ac879eaf586e282624804b94346f6afa597ccee043fcacf2f592be9eff68068c;
    stim[57] = 259'h6171d9a59626a6e1af9bd4da8994c9e7758a2c67eff7fefc45281e355ef5ab583;
    stim[58] = 259'h551cb00ff3b45f91ae02370527f3614a9cb908e90715ca10699348d1ed5b6c8b1;
    stim[59] = 259'h5c7fb6e3d5705e66c0e1debfa61456dd1e2f4b30522dad0d5bfdb404a5e511039;
    stim[60] = 259'h5644924bcb3ba595aa5d0de20c7ee7b2ad759a2273dd134d3acd7cece2b03ace0;
    stim[61] = 259'h72d0e89adfe4d76122e5c415ff7c391758719e106f3193b1b8bc95274788fcf17;
    stim[62] = 259'h49897704edb456172ea43db702f2898f2066f64e16a0532ed3b52bf3e7acfc8f5;
    stim[63] = 259'h7541756258157fc5b4bbe5a50976dc06ff2db12a6650dd99c74121e9fceb569de;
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
      expv[0] = 133'h0000000000000000000000000000000001;
      expv[1] = 133'h0000000000000000000000000000000001;
      expv[2] = 133'h0000000000000000000000000000000001;
      expv[3] = 133'h1c00000000000000000000000000000000;
      expv[4] = 133'h1ce6384743cc3d3c20de86e53091859a00;
      expv[5] = 133'h1d1f8865e3cc3d3c20de86e53091859a00;
      expv[6] = 133'h1d1f8865e3ebd3bef8de86e53091859a00;
      expv[7] = 133'h1d1f8865e3ebd3bef80cc83dc491859a00;
      expv[8] = 133'h1b1f8865e3ebd3bef80cc83dc5a95100a4;
      expv[9] = 133'h1b1764c18fda866bd3b29b05cbf56edd56;
      expv[10] = 133'h1b9c7d2063da866bd3b29b05cbf56edd56;
      expv[11] = 133'h1b9c7d2062a6c9b3d7b29b05cbf56edd56;
      expv[12] = 133'h1b9c7d2062a6c9b3d7caca2255f56edd56;
      expv[13] = 133'h199c7d2062a6c9b3d7caca225428408a1c;
      expv[14] = 133'h19e820e6e0616f278767c722daea4b7650;
      expv[15] = 133'h1974f91fa0616f278767c722daea4b7650;
      expv[16] = 133'h1974f91fa01040446767c722daea4b7650;
      expv[17] = 133'h1974f91fa010404466969b5966ea4b7650;
      expv[18] = 133'h1774f91fa010404466969b59667f85fddc;
      expv[19] = 133'h17d1d7233a2b75868972eee3efc8fb7d5a;
      expv[20] = 133'h17907958ea2b75868972eee3efc8fb7d5a;
      expv[21] = 133'h17907958ea5f80670d72eee3efc8fb7d5a;
      expv[22] = 133'h17907958ea5f80670db604584dc8fb7d5a;
      expv[23] = 133'h15907958ea5f80670db604584d5c26b430;
      expv[24] = 133'h15091bf34cbe7ab71c7728fa8f012330d0;
      expv[25] = 133'h149f68d38abe7ab71c7728fa8f012330d0;
      expv[26] = 133'h149f68d38b0916afcc7728fa8f012330d0;
      expv[27] = 133'h149f68d38b0916afcc93ce262d012330d0;
      expv[28] = 133'h129f68d38b0916afcc93ce262c7559c5ee;
      expv[29] = 133'h13993cd9520689746be9808fd820ecd3ee;
      expv[30] = 133'h124fbf716e0689746be9808fd820ecd3ee;
      expv[31] = 133'h124fbf716fab0d81b3e9808fd820ecd3ee;
      expv[32] = 133'h124fbf716fab0d81b3743e2d0620ecd3ee;
      expv[33] = 133'h104fbf716fab0d81b3743e2d06f81fc84c;
      expv[34] = 133'h1100ddfd7d77a92143e75166c84a8095aa;
      expv[35] = 133'h10748a18b577a92143e75166c84a8095aa;
      expv[36] = 133'h10748a18b5fc332de3e75166c84a8095aa;
      expv[37] = 133'h10748a18b5fc332de2fcde97184a8095aa;
      expv[38] = 133'h0e748a18b5fc332de2fcde971984e4b96a;
      expv[39] = 133'h0f966e5747e6a394da1085f3c9eaf5a45a;
      expv[40] = 133'h0eb36416e3e6a394da1085f3c9eaf5a45a;
      expv[41] = 133'h0eb36416e2fce021661085f3c9eaf5a45a;
      expv[42] = 133'h0eb36416e2fce021677fecd35deaf5a45a;
      expv[43] = 133'h0cb36416e2fce021677fecd35cef7afff4;
      expv[44] = 133'h0d16bbdcee219263b36c8eeb727a59aba0;
      expv[45] = 133'h0d9d1b3204219263b36c8eeb727a59aba0;
      expv[46] = 133'h0d9d1b3204f8245dcb6c8eeb727a59aba0;
      expv[47] = 133'h0d9d1b3204f8245dcaf22c7fb67a59aba0;
      expv[48] = 133'h0b9d1b3204f8245dcaf22c7fb716856ac0;
      expv[49] = 133'h0bcec64a41bfd441add40b740e358e262e;
      expv[50] = 133'h0b600184a9bfd441add40b740e358e262e;
      expv[51] = 133'h0b600184a9df76a895d40b740e358e262e;
      expv[52] = 133'h0b600184a9df76a895766d8070358e262e;
      expv[53] = 133'h09600184a9df76a895766d80708663050e;
      expv[54] = 133'h08017455cf998536052dc14f00e2939332;
      expv[55] = 133'h08a5812b61998536052dc14f00e2939332;
      expv[56] = 133'h08a5812b604f51d0d52dc14f00e2939332;
      expv[57] = 133'h08a5812b604f51d0d46b411274e2939332;
      expv[58] = 133'h06a5812b604f51d0d46b411274594825f2;
      expv[59] = 133'h06cb8fab2d5a7f4c5ad86098618ca73788;
      expv[60] = 133'h0778636a6b5a7f4c5ad86098618ca73788;
      expv[61] = 133'h0778636a6a304b8bf4d86098618ca73788;
      expv[62] = 133'h0778636a6a304b8bf57010ba118ca73788;
      expv[63] = 133'h0578636a6a304b8bf57010ba118ea1d110;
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
