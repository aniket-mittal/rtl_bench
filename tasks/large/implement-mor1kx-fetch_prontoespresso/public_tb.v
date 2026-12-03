// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 161;
  localparam OW = 178;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_fetch_prontoespresso dut (
    .clk(clk),
    .rst(in_vec[160:160]),
    .ibus_err_i(in_vec[159:159]),
    .ibus_ack_i(in_vec[158:158]),
    .ibus_dat_i(in_vec[157:126]),
    .ic_enable(in_vec[125:125]),
    .padv_i(in_vec[124:124]),
    .branch_occur_i(in_vec[123:123]),
    .branch_dest_i(in_vec[122:91]),
    .ctrl_insn_done_i(in_vec[90:90]),
    .du_restart_i(in_vec[89:89]),
    .du_restart_pc_i(in_vec[88:57]),
    .fetch_take_exception_branch_i(in_vec[56:56]),
    .execute_waiting_i(in_vec[55:55]),
    .du_stall_i(in_vec[54:54]),
    .stepping_i(in_vec[53:53]),
    .flag_i(in_vec[52:52]),
    .flag_clear_i(in_vec[51:51]),
    .flag_set_i(in_vec[50:50]),
    .spr_bus_addr_i(in_vec[49:34]),
    .spr_bus_we_i(in_vec[33:33]),
    .spr_bus_stb_i(in_vec[32:32]),
    .spr_bus_dat_i(in_vec[31:0]),
    .ibus_adr_o(out_vec[177:146]),
    .ibus_req_o(out_vec[145:145]),
    .ibus_burst_o(out_vec[144:144]),
    .decode_insn_o(out_vec[143:112]),
    .fetched_pc_o(out_vec[111:80]),
    .fetch_ready_o(out_vec[79:79]),
    .fetch_rfa_adr_o(out_vec[78:74]),
    .fetch_rfb_adr_o(out_vec[73:69]),
    .fetch_rf_re_o(out_vec[68:68]),
    .pc_fetch_next_o(out_vec[67:36]),
    .decode_except_ibus_err_o(out_vec[35:35]),
    .fetch_sleep_o(out_vec[34:34]),
    .fetch_quick_branch_o(out_vec[33:33]),
    .spr_bus_dat_ic_o(out_vec[32:1]),
    .spr_bus_ack_ic_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 161'h1e914f4b87e50bf9a21d56e2ef053b4140b6d2212;
    stim[1] = 161'h1eb322edda133a227cb63b18acda3b69017a5cddb;
    stim[2] = 161'h0892ee5cc32ee0ae1868e8736831c4e9f4344ecce;
    stim[3] = 161'h014bbc9bf08f9c3b4dbeeed9633f1b3027af721b0;
    stim[4] = 161'h0d6d3bea2a724f41e436b5f0817c0165253e605d2;
    stim[5] = 161'h071bcc2734766ebc52a1d882ce7f4110f63f66041;
    stim[6] = 161'h0ee807318cb5dc8d951530427e517bc4933f41d57;
    stim[7] = 161'h0e184170c978354eaa6b8be5e32cf3d7b2247fc2e;
    stim[8] = 161'h067136cc8a00bbfc1d04f62ef963d186ca9f15f5d;
    stim[9] = 161'h05b6efa6cb4293f0ef31c182566dd1f73f554c89e;
    stim[10] = 161'h0312ff14122fa6bfb74939026ca6b7838704bb356;
    stim[11] = 161'h08df8e9a1f772f56cee113f509722578620f2a893;
    stim[12] = 161'h018c997291fd2b9a149dfb7b3c6db59f06e6a1cd1;
    stim[13] = 161'h02c773656e80663d3df53f7657e80d4aa9ca57348;
    stim[14] = 161'h0f22d6e61135d7636831d5bbd94a3af9bb2f8dc96;
    stim[15] = 161'h06d34758c4b85574a0890c135e174285285c51de4;
    stim[16] = 161'h08f20a78a75bc0c37af9e45b142e64f4ca178f30c;
    stim[17] = 161'h0211ea6bd99a21f504e65b7d419d7d865c3d5d722;
    stim[18] = 161'h0717462eb20bd59ba8fe8e4f7c5f1571402da3314;
    stim[19] = 161'h0238b6cf5f2b8f3a8612956ed138e5679d8a14bfe;
    stim[20] = 161'h08b110062279f53c9ea64195ebdb3adb78d22d6aa;
    stim[21] = 161'h0de0c37a3bfc963ae6e63e741f4701c8dda9545d9;
    stim[22] = 161'h0a2421fec55b7713510d16d61e2f1e6a9b9ad88d0;
    stim[23] = 161'h1defd5bf3b962acf81078dd90d42a6c4442cf83cf;
    stim[24] = 161'h0cab441c451d2adcf60b0cdae46579bbf8c344959;
    stim[25] = 161'h0b780a3049ebeda4f9d28fd8d5238183c3904bb02;
    stim[26] = 161'h039d3dd08c01509a945f1eacf2348f5f91fff4a7a;
    stim[27] = 161'h0b2669c497a9b2a96c99c9c0b841f90779c0dcba8;
    stim[28] = 161'h09a6591e0166eba6bbc67736813d1a66304953cb5;
    stim[29] = 161'h0c02f2fbc47c03865071579bb9f6864624a75e8d3;
    stim[30] = 161'h0ab249fd5b9f0bb1541597eb056e8dea5bfe5c22f;
    stim[31] = 161'h0dc02ca61fd627727ff2dc0e185daa2dcc412c54d;
    stim[32] = 161'h1d82b5b2fd803e9f22e00612668a9b418154fddd7;
    stim[33] = 161'h04f96b80f152675d95e5558295ed8c62d6938a724;
    stim[34] = 161'h0c3336f0b781db9f8630a7ea4becddb12070cd946;
    stim[35] = 161'h01291d0526d5d64f4334eb6222933fe1550e42006;
    stim[36] = 161'h0dcfbfa588480c88f99563f650384bec3a710dd0d;
    stim[37] = 161'h0c380764f31302a92c8d8b97ee91f08cb15708c18;
    stim[38] = 161'h0079c3eb2515f3d52d69c1d0f6b356597183dff2c;
    stim[39] = 161'h0e823f229e4209f8191df518aefdb2ef8585afd8d;
    stim[40] = 161'h0016ed47f14385099a2cce08bf1829b40ce224a23;
    stim[41] = 161'h08f6b0c06c6fd54d37453347bb680e02e16a4ca8f;
    stim[42] = 161'h0c44807a334f08550bd3adcc19ad8d272754be4eb;
    stim[43] = 161'h060aba4f23bceafa67752a935c997ee26f0d46f03;
    stim[44] = 161'h03067bdb1ab9ec1c882360ae675e4431fb2622b32;
    stim[45] = 161'h0382d6b4c52675a8fe56ac8513665e7f9b2cc97bd;
    stim[46] = 161'h0a2c712c70a530cd7a300ebce1fb3240d806e1ffa;
    stim[47] = 161'h02742262bc2ec5b9e12d1d53a9ef799a3ce8ea234;
    stim[48] = 161'h0e2b2d4d7acb60fde921bbe74a1eda706c19a6d66;
    stim[49] = 161'h0a796b309611315bfbc71fde54bf711a977af8f35;
    stim[50] = 161'h0bbfc19ad58bf563aeedf088957407e883c6f4912;
    stim[51] = 161'h0309307238608dab22f3376dbf27b156fa7d8053d;
    stim[52] = 161'h0d55b7ef0f1686e9510ec1340c9f5e2e49c8ae429;
    stim[53] = 161'h01d13ab4e7a760c1494431c4632c6761e40f963dd;
    stim[54] = 161'h0dd6a92bb8cfc64306031cd7cdce8627baf615937;
    stim[55] = 161'h00f0926405f425347a447b439119ec4fac0052f48;
    stim[56] = 161'h0096b24428c94091e4da14090bc168e8bc56ac752;
    stim[57] = 161'h0f343d327a2b6c0361f01ef8196f6713784281afe;
    stim[58] = 161'h05358f9cd5e76cb1e62ddf638c18408947228f8cc;
    stim[59] = 161'h06716073da48a9e5f0d6770d074f226703d9a9c3e;
    stim[60] = 161'h05e9501e5351ce1c42c0bc5e82963560d89b3727e;
    stim[61] = 161'h0a47abe6f94898721659ac5c924766430846d29f2;
    stim[62] = 161'h091486fb2cac51e028a27410a38303916eb38de23;
    stim[63] = 161'h0755e4b737058df82cab059672813469a48dba1d6;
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
      expv[0] = 178'hxxxxxxxxxxxxxxxxxxxxxxxxxcfxxxxxxxxxx00000001;
      expv[1] = 178'h0000004001400000000000100a2f00000104000000001;
      expv[2] = 178'h000000400140000000000010080000000104000000001;
      expv[3] = 178'h1770570c014000000000001000005dc15c34800000001;
      expv[4] = 178'h07ce1da6c1400000000000100bbe1f38769f000000001;
      expv[5] = 178'h2d6be102c1400000000000100cc3b5af840f000000001;
      expv[6] = 178'h2d6be103c14000000b5af840b872b5af8413000000001;
      expv[7] = 178'h1aee46ca814000000b5af840bc176bb91b2e000000001;
      expv[8] = 178'h1aee46cb8140000006bb91b2ab6d6bb91b32000000001;
      expv[9] = 178'h1aee46cc89c4db3226bb91b2eefb6bb91b36000000001;
      expv[10] = 178'h1aee46cd8140000006bb91b320006bb91b3a000000001;
      expv[11] = 178'h1aee46cd8140000006bb91b328006bb91b3a000000001;
      expv[12] = 178'h3b97ab674140000006bb91b32000ee5eada1000000001;
      expv[13] = 178'h3e95cd0a4140000006bb91b32000fa57342d000000001;
      expv[14] = 178'h00331e9ec140000006bb91b32d6f00cc7a7f000000001;
      expv[15] = 178'h00331e9fcc8b5b98400cc7a7bc7500cc7a83000000001;
      expv[16] = 178'h1c2aba5041400000000cc7a7b80070aae945000000001;
      expv[17] = 178'h33c8b62841400000000cc7a7b000cf22d8a5000000001;
      expv[18] = 178'h0d10fa8241400000000cc7a7bc633443ea0d000000001;
      expv[19] = 178'h0d10fa834140000003443ea090003443ea11000000001;
      expv[20] = 178'h15c79d430140000003443ea09800571e7510000000001;
      expv[21] = 178'h3cfa9e4f4140000003443ea09c37f3ea7941000000001;
      expv[22] = 178'h3e4b1d734140000003443ea09800f92c75d1000000001;
      expv[23] = 178'h3e4b1d734140000003443ea09d5bf92c75d1000000001;
      expv[24] = 178'h0000004021400000000000100c4100000104000000001;
      expv[25] = 178'h000000410140000000000010080000000108000000001;
      expv[26] = 178'h35f6d27cc1400000000000100000d7db49f7000000001;
      expv[27] = 178'h3e3d59e441400000000000100800f8f56795000000001;
      expv[28] = 178'h14d954b641400000000000100800536552dd000000001;
      expv[29] = 178'h0cee6d0241400000000000100f2e36acafcd000000001;
      expv[30] = 178'h0dab2bf341400000033b9b40980036acafd1000000001;
      expv[31] = 178'h0f85d8aa01400000033b9b409acb3e1762ac000000001;
      expv[32] = 178'h2b13b93fc1400000033b9b409b5bac4ee503000000001;
      expv[33] = 178'h0000004001400000000000100eb900000104000000001;
      expv[34] = 178'h0000004101400000000000100b6e0336f1b8000000001;
      expv[35] = 178'h00edcfc30140000000000010080003b73f10000000001;
      expv[36] = 178'h2aeb27a181400000000000100bfaabac9e8a000000001;
      expv[37] = 178'h2406447cc1400000000000100876882076e3800000001;
      expv[38] = 178'h09815496414000000000001008002605525d800000001;
      expv[39] = 178'h0af9ea9681400000000000100bf22be7aa5e800000001;
      expv[40] = 178'h3bea315dc1400000000000100000efa8c57b000000001;
      expv[41] = 178'h21c284cd01400000000000100800870a1338000000001;
      expv[42] = 178'h21c284cd01400000000000100806870a1338000000001;
      expv[43] = 178'h21c284ce014000000870a1334ba5870a133c000000001;
      expv[44] = 178'h1e757d33814000000870a133400079d5f4d2000000001;
      expv[45] = 178'h1cf60e44014000000870a133400073d83914000000001;
      expv[46] = 178'h1cf60e44014000000870a133480073d83914000000001;
      expv[47] = 178'h129866bd014000000870a13340004a619af8000000001;
      expv[48] = 178'h1a3aa753c14000000870a1334ad568ea9d53000000001;
      expv[49] = 178'h25b07ef4814000000870a133480096c1fbd6000000001;
      expv[50] = 178'h0e3fbca9414000000870a133480038fef2a9000000001;
      expv[51] = 178'h05fab1d7414000000870a133400017eac761000000001;
      expv[52] = 178'h266edb7e414000000870a1334b7f99bb6dfd000000001;
      expv[53] = 178'h266edb7f41400000099bb6df900099bb6e01000000001;
      expv[54] = 178'h13b060a481400000099bb6df9a934ec18296000000001;
      expv[55] = 178'h27e3218301400000099bb6df90009f8c8610000000001;
      expv[56] = 178'h3a129a3d01400000099bb6df9000e84a68f8000000001;
      expv[57] = 178'h24a048f241400000099bb6df9bd3928123cd000000001;
      expv[58] = 178'h24a048f3414000000928123c98f9928123d1000000001;
      expv[59] = 178'h33b658f3014000000928123c9e07ced963d0000000001;
      expv[60] = 178'h33b658f4014000000ced963ccd01ced963d4000000001;
      expv[61] = 178'h33b658f5014000000ced963d0800ced963d8000000001;
      expv[62] = 178'h33b658f5014000000ced963d0800ced963d8000000001;
      expv[63] = 178'h1628f014414000000ced963d0e4b58a3c055000000001;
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
