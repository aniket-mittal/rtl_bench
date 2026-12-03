// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 105;
  localparam OW = 67;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_prefetch_buffer dut (
    .clk(clk),
    .rst_n(in_vec[104:104]),
    .req_i(in_vec[103:103]),
    .branch_i(in_vec[102:102]),
    .branch_addr_i(in_vec[101:70]),
    .hwlp_jump_i(in_vec[69:69]),
    .hwlp_target_i(in_vec[68:37]),
    .fetch_ready_i(in_vec[36:36]),
    .instr_gnt_i(in_vec[35:35]),
    .instr_rdata_i(in_vec[34:3]),
    .instr_rvalid_i(in_vec[2:2]),
    .instr_err_i(in_vec[1:1]),
    .instr_err_pmp_i(in_vec[0:0]),
    .fetch_valid_o(out_vec[66:66]),
    .fetch_rdata_o(out_vec[65:34]),
    .instr_req_o(out_vec[33:33]),
    .instr_addr_o(out_vec[32:1]),
    .busy_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 105'h0594c76ccc887bc29034fdf1c9d;
    stim[1] = 105'h01b33fa8b6312ce3cf9cb172ceb;
    stim[2] = 105'h1108e5e1667e6f4b268d8674123;
    stim[3] = 105'h1057c56ff8d027285806ed57d38;
    stim[4] = 105'h16ae1219c341c4190ba0ea93174;
    stim[5] = 105'h1b7caa733a95eea4a7910c051ca;
    stim[6] = 105'h1cefbfc8ebf8a37327700ac26d4;
    stim[7] = 105'h1ca00079cda458034678095b85f;
    stim[8] = 105'h1508c3815c15fb3ca649b599b22;
    stim[9] = 105'h12eac41a706465b508911d602b4;
    stim[10] = 105'h1a5beaa833c115011a2de7274f6;
    stim[11] = 105'h1dc1c0530e305c6098b941ee11c;
    stim[12] = 105'h130ec8b21bb792f44a596501ae7;
    stim[13] = 105'h173c16bcadf59b3f7171867af67;
    stim[14] = 105'h1bbb24d5fc719e9546532b5522f;
    stim[15] = 105'h1d904cc03c34c9e103ca7e278fc;
    stim[16] = 105'h13c2f63a37a65330509e95bd545;
    stim[17] = 105'h125e48ec0f4a12ad86696c99780;
    stim[18] = 105'h12ca4ab6919efe76c9f7758f44d;
    stim[19] = 105'h1f97850dca6cb3114545335c035;
    stim[20] = 105'h1ea8c9f140783614852513cd52c;
    stim[21] = 105'h047a8b2ed86817b0075cccf7dfe;
    stim[22] = 105'h1d1bb9048c85162042a85402005;
    stim[23] = 105'h108071104a44b106756d7d4864b;
    stim[24] = 105'h1b0df28dcba0e23604f9010d01b;
    stim[25] = 105'h122a9e7ee7b5d19b8ccc5154eb3;
    stim[26] = 105'h178a90e2a1795b16b4179cfc997;
    stim[27] = 105'h19bd9b9fe49cb90c374570d8b8d;
    stim[28] = 105'h137ecf53f1138bc5e500bfda432;
    stim[29] = 105'h1d78e88429e5a691f9f069f9804;
    stim[30] = 105'h1494e1d12aae1f16ce0fe61435c;
    stim[31] = 105'h147c391eb813efaab6ba65c5812;
    stim[32] = 105'h13d75872ade778fa60cc60c7bbb;
    stim[33] = 105'h1e2bca3eb44a8cdc5c44caef724;
    stim[34] = 105'h1475acadf6a11c04a4d0cbac8c1;
    stim[35] = 105'h1638273e256dddd7337aa3111b7;
    stim[36] = 105'h1b96f2bda29e218112797636f22;
    stim[37] = 105'h17f8e06f95d168c9f7402b45943;
    stim[38] = 105'h1bcfdab0f715656614aa7e4d62f;
    stim[39] = 105'h1f03d889756992497a103cb2b7f;
    stim[40] = 105'h14fda7e2d6b5c6b8f0d68a684bd;
    stim[41] = 105'h138e543f52a9d90a4442202318d;
    stim[42] = 105'h1285634a30276ccf084242a4ac8;
    stim[43] = 105'h18199826619f698a373e02ae84e;
    stim[44] = 105'h193e2dc34e18aa42ddbb01820fb;
    stim[45] = 105'h1cbf69dd1885f85999c65232feb;
    stim[46] = 105'h1ae430387ef97594a778e03788d;
    stim[47] = 105'h134138fd7714bd6144d2c73c023;
    stim[48] = 105'h18dda27d4d0ea35c8a48e1c8368;
    stim[49] = 105'h16bd3845ef1ed168830b1fe5020;
    stim[50] = 105'h145a68bbb724c4d1d9e4201cb4c;
    stim[51] = 105'h1d416e9a27699f47b0483e6cc25;
    stim[52] = 105'h15f08d34ee2ce27091fd21fe44e;
    stim[53] = 105'h1f0a9a4f611d6916c1c4938ac6e;
    stim[54] = 105'h1515c8d89ba7e852dfb18d5d7f4;
    stim[55] = 105'h13f345efe2be2ab0bca26fc2f32;
    stim[56] = 105'h1286db129a4289f780c30e42744;
    stim[57] = 105'h17b42f3d61aa3f76871465be9aa;
    stim[58] = 105'h1f251dc718af2c5dc7100cf485d;
    stim[59] = 105'h131d936adf2c85897a63c6dfcb5;
    stim[60] = 105'h0802de65cbead71d84064d2cba1;
    stim[61] = 105'h1f696e25f6f0b32a553e9bf5652;
    stim[62] = 105'h1e5c61a8977825c676e7af142c5;
    stim[63] = 105'h1530752b09601bd459d416dd840;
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
      expv[0] = 67'h1a7ef8e4cca63b660;
      expv[1] = 67'h0e58b9674312ce3c8;
      expv[2] = 67'h06c33a0907e6f4b20;
      expv[3] = 67'h0376abe9c7e6f4b20;
      expv[4] = 67'h1075498b957090ce0;
      expv[5] = 67'h0886028e557090ce1;
      expv[6] = 67'h38056136877dfe471;
      expv[7] = 67'h3c04adc2c50003ce1;
      expv[8] = 67'h24daccd908461c0a9;
      expv[9] = 67'h088eb01588461c0a9;
      expv[10] = 67'h56f393a7a8461c0a9;
      expv[11] = 67'h16f393a7a8461c0a9;
      expv[12] = 67'h6cb280d70e0e02981;
      expv[13] = 67'h2cb280d719e0b5e51;
      expv[14] = 67'h2995aa9179e0b5e51;
      expv[15] = 67'h253f13c7f9e0b5e51;
      expv[16] = 67'h4f4adeaa0c8266018;
      expv[17] = 67'h4f4adeaa0c8266019;
      expv[18] = 67'h0f4adeaa0c8266019;
      expv[19] = 67'h2299ae019cbc286e1;
      expv[20] = 67'h1289e6a975464f8a1;
      expv[21] = 67'h2e667befc3d459768;
      expv[22] = 67'h142a010028ddc8241;
      expv[23] = 67'h36bea432444b10670;
      expv[24] = 67'h3c808680e44b10671;
      expv[25] = 67'h2628aa759b5d19b89;
      expv[26] = 67'h0bce7e4c9c5487151;
      expv[27] = 67'h62b86c5c7c5487151;
      expv[28] = 67'h005fed21bc5487150;
      expv[29] = 67'h3834fcc03c5487151;
      expv[30] = 67'h07f30a1ac4a70e891;
      expv[31] = 67'h1d32e2c083e1c8f59;
      expv[32] = 67'h263063ddc3e1c8f59;
      expv[33] = 67'h226577b9115e51f59;
      expv[34] = 67'h2865d64603ad656f9;
      expv[35] = 67'h3d51888d91c139f11;
      expv[36] = 67'h3cbb1b7931c139f11;
      expv[37] = 67'h2015a2ca31c139f11;
      expv[38] = 67'h153f26b171c139f11;
      expv[39] = 67'h081e595bf81ec44b9;
      expv[40] = 67'h2b453425f81ec44b8;
      expv[41] = 67'h6110118c47ed3f169;
      expv[42] = 67'h2110118c47ed3f169;
      expv[43] = 67'h2110118c47ed3f169;
      expv[44] = 67'h1d80c107e7ed3f169;
      expv[45] = 67'h2329197f45fb4ee89;
      expv[46] = 67'h3c701bc445fb4ee89;
      expv[47] = 67'h29639e0105fb4ee89;
      expv[48] = 67'h2470e41b65fb4ee89;
      expv[49] = 67'h058ff28125fb4ee89;
      expv[50] = 67'h32100e5a65fb4ee89;
      expv[51] = 67'h241f36612a0b74d11;
      expv[52] = 67'h3e90ff226a0b74d11;
      expv[53] = 67'h2249c5637854d27b1;
      expv[54] = 67'h18c6aebf88ae46c48;
      expv[55] = 67'h1137e17988ae46c49;
      expv[56] = 67'h6187213a08ae46c49;
      expv[57] = 67'h2187213a1da179eb1;
      expv[58] = 67'h08067a42d928ee389;
      expv[59] = 67'h31e36fe59928ee389;
      expv[60] = 67'h0326965d3ead71d81;
      expv[61] = 67'h1f4dfab2bb4b712f9;
      expv[62] = 67'h33d78a163b4b712f9;
      expv[63] = 67'h2a0b6ec20983a9580;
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
