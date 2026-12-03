// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 382;
  localparam OW = 205;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_cpu_espresso dut (
    .clk(clk),
    .rst(in_vec[381:381]),
    .ibus_err_i(in_vec[380:380]),
    .ibus_ack_i(in_vec[379:379]),
    .ibus_dat_i(in_vec[378:347]),
    .dbus_err_i(in_vec[346:346]),
    .dbus_ack_i(in_vec[345:345]),
    .dbus_dat_i(in_vec[344:313]),
    .irq_i(in_vec[312:281]),
    .du_addr_i(in_vec[280:265]),
    .du_stb_i(in_vec[264:264]),
    .du_dat_i(in_vec[263:232]),
    .du_we_i(in_vec[231:231]),
    .du_stall_i(in_vec[230:230]),
    .spr_bus_dat_dmmu_i(in_vec[229:198]),
    .spr_bus_ack_dmmu_i(in_vec[197:197]),
    .spr_bus_dat_immu_i(in_vec[196:165]),
    .spr_bus_ack_immu_i(in_vec[164:164]),
    .spr_bus_dat_mac_i(in_vec[163:132]),
    .spr_bus_ack_mac_i(in_vec[131:131]),
    .spr_bus_dat_pmu_i(in_vec[130:99]),
    .spr_bus_ack_pmu_i(in_vec[98:98]),
    .spr_bus_dat_pcu_i(in_vec[97:66]),
    .spr_bus_ack_pcu_i(in_vec[65:65]),
    .spr_bus_dat_fpu_i(in_vec[64:33]),
    .spr_bus_ack_fpu_i(in_vec[32:32]),
    .multicore_coreid_i(in_vec[31:0]),
    .ibus_adr_o(out_vec[204:173]),
    .ibus_req_o(out_vec[172:172]),
    .ibus_burst_o(out_vec[171:171]),
    .dbus_adr_o(out_vec[170:139]),
    .dbus_dat_o(out_vec[138:107]),
    .dbus_req_o(out_vec[106:106]),
    .dbus_bsel_o(out_vec[105:102]),
    .dbus_we_o(out_vec[101:101]),
    .dbus_burst_o(out_vec[100:100]),
    .du_dat_o(out_vec[99:68]),
    .du_ack_o(out_vec[67:67]),
    .du_stall_o(out_vec[66:66]),
    .spr_bus_addr_o(out_vec[65:50]),
    .spr_bus_we_o(out_vec[49:49]),
    .spr_bus_stb_o(out_vec[48:48]),
    .spr_bus_dat_o(out_vec[47:16]),
    .spr_sr_o(out_vec[15:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 382'h2643f3d8be7a988348928c777dbb6f0da25b25b17dabde9f910b5c3cb8b6efe34356dfe21ffa74868e59505f024ee37d;
    stim[1] = 382'h2750ee7c1f1deeef377974d68611d281d15e18cc0ca81c69ca2c8f88080995905f2ab4d24557fd61f46c8eef9fb10cd1;
    stim[2] = 382'h0a7ad14bacead030549be5de405dfc5a0b2586d0308d729c10db58024541681654a2eca1dd97503a18ca159ac27a545a;
    stim[3] = 382'h0f68eb245adc7529796222b53b4530eab359e781a30677c78801bfa2db160aa9e9b61674e5634f47dd87c0d29915f43d;
    stim[4] = 382'h044a89a489e79bab8a828dbc64337992de5bf16e41bd8d177b8b3a5a792a812a9b4ede32590fd30386e7b05e5ccea1f3;
    stim[5] = 382'h1e762d7257fc1c891b3dc18098a979e19b6fc1643d314c99f1787a4e5c7d561332b23062184c0d78a266b9a894434879;
    stim[6] = 382'h1b6d6c939158aa9953db15b460cd7a1672037388a87d7f519874dbe661df74411c022589a72d1ba824eef03f3c26aceb;
    stim[7] = 382'h1ed89bf10383c4e3d4828dfeb637b0f44d4cf5a1a14458ff1c94bf836cf615b9b3263d18ab5a6204994f4f43d2c81843;
    stim[8] = 382'h17c079a6c3b8511dbace5a21ea0d9daf73f1a546603972f14f9c6693492e830c6a538504db3563f3d15fa26bc27b7b2e;
    stim[9] = 382'h17248d495d40a9130c281257b9203ad57e5e66d9dc4fb17c39f953b54f8d4e4247f8b1550e32e7d90efdeb6a9fa4ab38;
    stim[10] = 382'h03be7ed2c7675dff23dc253f54db383c5da25168ca4a87835f6fe479b7ca7532655ca6f58898d4b2aabfca7ca8a70f53;
    stim[11] = 382'h3cca9a0a242d64002c78e57cd2843184eb71362627e159814133fa2fe3d41c62d4d3b8804a070c44eda880b15c4e6465;
    stim[12] = 382'h13df3008621000ed69d6cfae2a33f265405d5da9eaa7a49ef127469c9a47fa7f8c7f2fe3fe4b6b5183144fb69b8461d4;
    stim[13] = 382'h13a678401493e2193c449dd1f453fb6d605575c047d082a7860b0dae364e257024567783818e023bae790d8dbfe38700;
    stim[14] = 382'h03022900b8db19ff38a9933a26bb39e48abcf4f1aaf0b9161e624b2391aee4bdef4d791c74251bc363ce53c5be754739;
    stim[15] = 382'h156a89b639595905f6056cd805bdea7ac93f381dd58ca5e0ff542600a3ac6b23c74eacef23be9ab434374cc9447a12b6;
    stim[16] = 382'h2057a1b2778b4048a73126c7da9cc5a320b9fc208dc580a02c7d13f1a2ce5f16420d7ef11205fe5b01cf8f6ae34f25cb;
    stim[17] = 382'h0ceceae6d01f3006bf58ddb98dfd89e8011b78d6eae5ee4e2c7a84c3e4273bc926cd82cc38e205bdaa71d7b96c81e5ba;
    stim[18] = 382'h07ccaa39ef9605ed7439970ac5086cf5ed17aed59090d24617a30c807682a26b63ed7eeab86c5a90d32d42e62b92868a;
    stim[19] = 382'h132ac3d9fc0ca179ce284a7359010dc5bb34fd45866821f58a9a49f1c566e4930c72fb2f0a3fcb4f334963f8c5a84a3f;
    stim[20] = 382'h17c9ac1a2daaf4eb26cf9ea560d8bfed0f95e2e7fabd520b5a6152ab1bace0b68fff78ef1c3ebfa4df6a080968ceb640;
    stim[21] = 382'h09d5f885ce3c41dbcfd955c6a57a3392e534daed212ca3bc498cea5fcea1881e0d1c064f6a02039d63261a46525b7140;
    stim[22] = 382'h016b3ddf6e982a3facfbd518a029cbe4741722906c2a9eac370e3d30ea4efcf0e814cacd7919d6ef0a5a57368ca7521b;
    stim[23] = 382'h01688cffd7fd6cf9c0e484fb1f6024f3d347cda2714c2e6e2eea0efe63b2bd4236083ba7dc118832c7e78c2219541a2a;
    stim[24] = 382'h09c27c9ddca068472d9761a02e98868c127db98c309618a43e4e666d3a8e225140e758b7ae48e484a08b97898cf06b90;
    stim[25] = 382'h114af86ac0ccefda96c869ac0c01d2f3652b28d3f5d245648a3755dbc4b469b99274cc87c5151bc77d7ed6c00437ef80;
    stim[26] = 382'h14b2202bdcb9d4c428a36a1715b1b3722d5816db4a0b98c1ffeeed0a4942020b9c2fc365c4ef174f9312eec81d6a4001;
    stim[27] = 382'h03dcc08b0c90d6f9c6d75cb444bd0f4b1148f94868202eb29592bb6b4b7c28ce886f5ee030e2904cc926d86b8411318a;
    stim[28] = 382'h0d43b98f26a74eddaf3d277e78e1a07c5407411416f7e7468305d4eea0b8e57a8051db50ae6b3f2e366eedb8c6f1e87e;
    stim[29] = 382'h153945908353d1e8b82ce58883a419bdcdfec259bba172ef0b5d6aa4d1fb756bb695089270ac9406fe3b64b8ac7c1907;
    stim[30] = 382'h0f9514a9b5e0849b9cbf344fdf385225d851ce76b9bbb5376a7272e9a6436e8305bb3f11f8e160b29a358ea07c5559e4;
    stim[31] = 382'h0176770851fc94d46cb4ee3ada2c62164d6b8fde8250ad9315ff4abf14f8242aa772b9452648f0918018a76e023c653c;
    stim[32] = 382'h19c198d81b5eccc2b0f69fd435c7561f1d72950f52fed1bbd7009557212ebe8afbdb2398e7e3de26e2e0a9d98d96545b;
    stim[33] = 382'h0b6a5b45fe06f066a6489ea23b6e9b91a85412f054346571444de50d1b5393595a73b13244e96032b60654f04b0eba7f;
    stim[34] = 382'h02cec477f0fd86b4b957ee5ad0223ec847d3e50134b1c478b8b78d63690c2e3fb66baf612c4b792d8be72109d924c07c;
    stim[35] = 382'h3269fcba717f753a5438803d4b4ad381e5b5bf11423712208568e94354d40882b9f3df0eba5837782367f674d5fef7ed;
    stim[36] = 382'h0e771dd7157be9fdffe1524ba199032fac6406573dbc4a4e178d9dc0b20fe4ff45f452ac4f7c3f29c0f55b2741c1ddac;
    stim[37] = 382'h0891ceb9fe02cf050fc3dc6c885ae08ff983faf62faf5cd1284dbe7da9d9bba17db893bee8342d78efbc0625398c8b9e;
    stim[38] = 382'h1e6c779fe5168a2bd69c05c51a4230c23b518c67b77382c194a4b8530661c206544f632eb3ff7e527812c4356401c93e;
    stim[39] = 382'h1f918bef2bc1485ad2e9cb4252e394dbe68e0e13e458942bf693080af209bcfd4a999b479aa4f6618858cb1bbe5e87b1;
    stim[40] = 382'h07f4fc3e68fad3153c160bf285cde606dd61add335af39da15bd83c9f2894f4f808fefb81674102f2e0b60e42a403889;
    stim[41] = 382'h1635985b7788aaeb52cbb3c86e36ab599afd815596fc1ffa351f5136de14759342ce6fe58b1a08a3182363600cea2178;
    stim[42] = 382'h18a383bafb13c2a5c805eabeafe8effbe6e489adbcb7dbfb3e59fa509976fa4bc51a33743d660084997c6b9a879850e9;
    stim[43] = 382'h093ad3e271750e90115f2576cabe4a5a7f6a2c0ebc077d42d1f9873b9d6efa829c14c8ad0f80c03ecbb965c4570274cf;
    stim[44] = 382'h052de6b668184aa6c887913e6ad95f16e6cd01e7f6ce3a211f9ac3df0e8921831c793f5f4fd62c031581fa7cd89d8d82;
    stim[45] = 382'h00a747e484fcd147db16b7631bb19006775d58d97f2b1075e7e1e61205f2a83a36343597073beceef103e49a6bc1654b;
    stim[46] = 382'h125eb9189053da5db57d712e69ba0d1dd327abbc59bcd3d0ed252f2b42cb4a48ee4c2449adab06ebdd64a8d8161d0929;
    stim[47] = 382'h03247b137c6faeb4e686cc5e9627b9f9b2d98b6fb861f4912659c392c01876ee8a7b53ec214ded8937004469bb217c3f;
    stim[48] = 382'h0121c054ace8457d3e80278b3177f603a590665bc592e79f95b92254415319c21365b6daa809836c9d4b590544b9b474;
    stim[49] = 382'h0e505f2fde9657cf71d30040201f1b83bc68c317553c76dbe85bf6166c037cef6825b65ba1048bc60100c7e9dffd661a;
    stim[50] = 382'h003f0956ac9840e39bd701e8f218c84b90e7097858226da8d7a626e6c34daa03f10ee4492aa2de7129e0beb40a7823ef;
    stim[51] = 382'h0a835d4247edcef8ec15e2d0e254d9eb0f32fedb97363df5b83121698ab19139c56c9887b1bf7555a799d28c86a7b4fa;
    stim[52] = 382'h1ec180d9cfe44bfa4ae39788ba7c5a1ce39b97e71da3df3b1fa687950e04e34de85b0c677b0d764b31a98b365e190557;
    stim[53] = 382'h0a7c3972e02acba27b3a0500282c8ebb2919267032fea9d09131fad2aa4cdf6857727b10ad01b5ec09159f7972697342;
    stim[54] = 382'h0d620b6f2efa4c58b5abe65d7e584bd6d20ca69c2b9e5bc85af5f8542d212e380c4283e6d9802239719b93ac4cf647d1;
    stim[55] = 382'h07fb80894c7e96c2bf7561aa88225c9cf2643ea6aebe0b15e657fdc708213242fb6023eb4ca7dbc8c01fd1bdb7b184e0;
    stim[56] = 382'h1bbc45aace0ca51443c161267a254b7c2bb23080b49a8ecbceab5d89299c9e1c15c5f49c1ad6c862e606f5c7815d9cd9;
    stim[57] = 382'h0967557e38d7727cd2108ff8073e33018015962dde9e57eff2d5987daaf41d4f4d7794953c287d2317c015a0a590f523;
    stim[58] = 382'h1d5c42f8890e16b74a37ae3877090ce58667023c284793dc6e0530f10add5ce77da214960d0cfb8dfd7909b5a26734df;
    stim[59] = 382'h19b4bc4c69de6f5167aa7ed7840bd2e6cb88091ab6178959e3680088b894b0d0f1c0bd7c7ed12db7e56f0bc295033350;
    stim[60] = 382'h16becf306098b6f61cba9334f25c6d3eaee967040073ae6bc56ff40857e8fe25d2e4c4c4eb39e9463ff9ff539e0110aa;
    stim[61] = 382'h131b1d56d771fc01e012b80af1fe0e9ee4dbeca731958438de50907c55f6e864e740aabea6a4d9b0b3efdc6d1d780c98;
    stim[62] = 382'h184046861de4e0af749f6407b6694b7e13a7f158037f28a86f203855b68fe1665a9b3b23d3f316ccdf4efeb39d1d1a44;
    stim[63] = 382'h0a687a02015b84270061a957b6fad4bf1a246bb789743fcc28ed301833a8f1919eb910d322bb3440c6e1bde90380ce7d;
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
      expv[0] = 205'hxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxxxxxxxxxx;
      expv[1] = 205'h00000020100000000000000003c0000000000000000000008001;
      expv[2] = 205'h00000020100000000000000003c0000000000000000000008001;
      expv[3] = 205'h00000020800000000000000003c0000000000000000000008001;
      expv[4] = 205'h00000021100000000000000003c0000000000000000000008001;
      expv[5] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[6] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[7] = 205'h000000401xxxxxxxxxxxxxxxxxe00000000xxxxxxxxxxxxx8001;
      expv[8] = 205'h000000401xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[9] = 205'h000000400xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[10] = 205'h000000401xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[11] = 205'h000000401xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[12] = 205'h00000020100000000000000003c0000000000000000000008001;
      expv[13] = 205'h00000020000000000000000003c0000000000000000000008001;
      expv[14] = 205'h00000020000000000000000003c0000000000000000000008001;
      expv[15] = 205'h00000040100000000000000003c0000000000000000000008001;
      expv[16] = 205'h00000040000000000000000003c0000000000000000000008001;
      expv[17] = 205'h00000020100000000000000003c0000000000000000000008001;
      expv[18] = 205'h00000020800000000000000003c0000000000000000000008001;
      expv[19] = 205'h00000020800000000000000003c0000000000000000000008001;
      expv[20] = 205'h00000040100000000000000003c0000000000000000000008001;
      expv[21] = 205'h00000040000000000000000003c0000000000000000000008001;
      expv[22] = 205'h00000000100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[23] = 205'h00000000900000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[24] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[25] = 205'h00000040900000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[26] = 205'h000000408xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[27] = 205'h00000040800000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[28] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[29] = 205'h00000040900000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[30] = 205'h000000408xxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[31] = 205'h00000041000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[32] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[33] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[34] = 205'h00000040800000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[35] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[36] = 205'h00000020100000000000000003c0000000000000000000008001;
      expv[37] = 205'h00000020800000000000000003c0000000000000000000008001;
      expv[38] = 205'h00000021000000000000000003c0000000000000000000008001;
      expv[39] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[40] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[41] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[42] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[43] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[44] = 205'hxxxxxxxxx00000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[45] = 205'hxxxxxxxxx00000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[46] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[47] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[48] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[49] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[50] = 205'h00000040900000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[51] = 205'h00000040900000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[52] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[53] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[54] = 205'hxxxxxxxxxxxxxxxxxxxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[55] = 205'hxxxxxxxxx00000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[56] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[57] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[58] = 205'h00000040800000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[59] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[60] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[61] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[62] = 205'h00000040100000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
      expv[63] = 205'h00000040000000000xxxxxxxxxc00000000xxxxxxxxxxxxx8001;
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
