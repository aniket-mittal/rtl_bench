// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 70;
  localparam OW = 40;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_int_controller dut (
    .clk(clk),
    .rst_n(in_vec[69:69]),
    .irq_i(in_vec[68:37]),
    .irq_sec_i(in_vec[36:36]),
    .mie_bypass_i(in_vec[35:4]),
    .m_ie_i(in_vec[3:3]),
    .u_ie_i(in_vec[2:2]),
    .current_priv_lvl_i(in_vec[1:0]),
    .irq_req_ctrl_o(out_vec[39:39]),
    .irq_sec_ctrl_o(out_vec[38:38]),
    .irq_id_ctrl_o(out_vec[37:33]),
    .irq_wu_ctrl_o(out_vec[32:32]),
    .mip_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 70'h0236d8ee074334f8c3;
    stim[1] = 70'h018672349003949c19;
    stim[2] = 70'h22909f063ecbe3ec91;
    stim[3] = 70'h2b37b29040b6e8e78f;
    stim[4] = 70'h27de29ff0894882dfc;
    stim[5] = 70'h39156d9157e5ea0f13;
    stim[6] = 70'h3cf447a6de6d8eec93;
    stim[7] = 70'h25b75787c562e04ab1;
    stim[8] = 70'h35324154aa9137eb8f;
    stim[9] = 70'h3c9cfd22ef2116ed8c;
    stim[10] = 70'h32dfd5ddd3dddc8c0a;
    stim[11] = 70'h26b7981053d49ee516;
    stim[12] = 70'h395563ed8e4a71ceb4;
    stim[13] = 70'h271b3f41e4c7026cfb;
    stim[14] = 70'h34099ab936ad48d71f;
    stim[15] = 70'h2e12102e675df511d9;
    stim[16] = 70'h32ebeca8891da3f508;
    stim[17] = 70'h237ae2d446f71fbae5;
    stim[18] = 70'h2cabf788de5b7f1d21;
    stim[19] = 70'h242ab17dfd3bb00eb7;
    stim[20] = 70'h3e88805513ebd2ba48;
    stim[21] = 70'h279349a66ac5793496;
    stim[22] = 70'h3b7306b96aadcf9b05;
    stim[23] = 70'h21dc1c9831d1fb17c8;
    stim[24] = 70'h32ac7eca949f6a664f;
    stim[25] = 70'h2d36fd5fe280e51127;
    stim[26] = 70'h24386b3cd1336014de;
    stim[27] = 70'h31421a74b1a5accbbf;
    stim[28] = 70'h237c9400844ed24a1a;
    stim[29] = 70'h214e8e986de2e5d0d1;
    stim[30] = 70'h3ac74eea8c3b02f4f4;
    stim[31] = 70'h20e2ac427d53ccd734;
    stim[32] = 70'h392157f14d067f8d04;
    stim[33] = 70'h33e4218b0d4a357894;
    stim[34] = 70'h36f13f429f0d823669;
    stim[35] = 70'h3393a8e37d8e6e535b;
    stim[36] = 70'h312befc5c70ff1b9e7;
    stim[37] = 70'h3228eb4642baf17d61;
    stim[38] = 70'h2d8d488522644ca953;
    stim[39] = 70'h2f3f911f5329976615;
    stim[40] = 70'h341e601b9dc76eafe7;
    stim[41] = 70'h39af85c8dc2aed9869;
    stim[42] = 70'h2ef6c7b9ad21b47582;
    stim[43] = 70'h2e82d1b0c9cb8187a0;
    stim[44] = 70'h2590b73ea7432aa9d4;
    stim[45] = 70'h30a1053c1ce24ef919;
    stim[46] = 70'h232c007526f2993ab9;
    stim[47] = 70'h2c04de6007b839a25d;
    stim[48] = 70'h25faedc513a8a2494b;
    stim[49] = 70'h2927cf26d66c85a2f2;
    stim[50] = 70'h2bd517b6f95d9a38e2;
    stim[51] = 70'h3f425d06cbae6722c3;
    stim[52] = 70'h3608b16ab70847df95;
    stim[53] = 70'h32b2d5c6ebf92bf2c2;
    stim[54] = 70'h2e263207bb981de59b;
    stim[55] = 70'h2cf20d1b90d18264f8;
    stim[56] = 70'h2025411c321ae556ff;
    stim[57] = 70'h2702be6513ddcf4c16;
    stim[58] = 70'h30bbbea4d9d31d041e;
    stim[59] = 70'h34316b92bca6ea99dd;
    stim[60] = 70'h246b7853b1cbee274a;
    stim[61] = 70'h2181aff9cf22a091f3;
    stim[62] = 70'h2eea06bf042b7bda5c;
    stim[63] = 70'h2ecb04a259515e825e;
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
      expv[0] = 40'h0f00000000;
      expv[1] = 40'h0f00000000;
      expv[2] = 40'h0f00000000;
      expv[3] = 40'he514840800;
      expv[4] = 40'hb759bd0080;
      expv[5] = 40'h3b3ef10888;
      expv[6] = 40'h7fc8ab0888;
      expv[7] = 40'h7de7a20800;
      expv[8] = 40'hbb2dba0808;
      expv[9] = 40'hbfa9920880;
      expv[10] = 40'hbbe4e70800;
      expv[11] = 40'h7996fe0888;
      expv[12] = 40'h7b35bc0080;
      expv[13] = 40'hbdcaab0808;
      expv[14] = 40'hbb38d90808;
      expv[15] = 40'hfba04c0088;
      expv[16] = 40'hb970900000;
      expv[17] = 40'h35975f0000;
      expv[18] = 40'h311bd70080;
      expv[19] = 40'h7d655f0800;
      expv[20] = 40'hfb21550888;
      expv[21] = 40'h7ff4440088;
      expv[22] = 40'h3b3c9a0800;
      expv[23] = 40'hb9db980088;
      expv[24] = 40'hf70ee00080;
      expv[25] = 40'h6395630000;
      expv[26] = 40'hb169b70888;
      expv[27] = 40'hed21c30880;
      expv[28] = 40'hcf8a100080;
      expv[29] = 40'h391be40000;
      expv[30] = 40'h330a740080;
      expv[31] = 40'h3fd63a0000;
      expv[32] = 40'h6507150000;
      expv[33] = 40'h3fc90a0888;
      expv[34] = 40'hbf9f210808;
      expv[35] = 40'hffb7890800;
      expv[36] = 40'h799c9d0008;
      expv[37] = 40'h37895f0808;
      expv[38] = 40'h2d91470800;
      expv[39] = 40'h3b6c6a0008;
      expv[40] = 40'h7d79fc0888;
      expv[41] = 40'hffa0f30088;
      expv[42] = 40'h7fcd7c0800;
      expv[43] = 40'h3977b60888;
      expv[44] = 40'h3d74160880;
      expv[45] = 40'hb72c850880;
      expv[46] = 40'hf585080880;
      expv[47] = 40'hb919600088;
      expv[48] = 40'hbb60260000;
      expv[49] = 40'h7b2fd70808;
      expv[50] = 40'h71493e0800;
      expv[51] = 40'h795ea80880;
      expv[52] = 40'h3dfa120800;
      expv[53] = 40'h7fb0450800;
      expv[54] = 40'hbf95960800;
      expv[55] = 40'hf171310008;
      expv[56] = 40'hfb67900888;
      expv[57] = 40'h71012a0880;
      expv[58] = 40'hf938150008;
      expv[59] = 40'hff85dd0000;
      expv[60] = 40'hefa18b0880;
      expv[61] = 40'h7b235b0088;
      expv[62] = 40'ha50c0d0888;
      expv[63] = 40'hb977500088;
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
