// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 108;
  localparam OW = 144;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  picorv32_axi_adapter dut (
    .clk(clk),
    .resetn(in_vec[107:107]),
    .mem_axi_awready(in_vec[106:106]),
    .mem_axi_wready(in_vec[105:105]),
    .mem_axi_bvalid(in_vec[104:104]),
    .mem_axi_arready(in_vec[103:103]),
    .mem_axi_rvalid(in_vec[102:102]),
    .mem_axi_rdata(in_vec[101:70]),
    .mem_valid(in_vec[69:69]),
    .mem_instr(in_vec[68:68]),
    .mem_addr(in_vec[67:36]),
    .mem_wdata(in_vec[35:4]),
    .mem_wstrb(in_vec[3:0]),
    .mem_axi_awvalid(out_vec[143:143]),
    .mem_axi_awaddr(out_vec[142:111]),
    .mem_axi_awprot(out_vec[110:108]),
    .mem_axi_wvalid(out_vec[107:107]),
    .mem_axi_wdata(out_vec[106:75]),
    .mem_axi_wstrb(out_vec[74:71]),
    .mem_axi_bready(out_vec[70:70]),
    .mem_axi_arvalid(out_vec[69:69]),
    .mem_axi_araddr(out_vec[68:37]),
    .mem_axi_arprot(out_vec[36:34]),
    .mem_axi_rready(out_vec[33:33]),
    .mem_ready(out_vec[32:32]),
    .mem_rdata(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 108'h7ddcf776d9a805568522aa54335;
    stim[1] = 108'h2f6444c62acface527bb208756d;
    stim[2] = 108'hc9f6d791a9884147072c7ba9f6e;
    stim[3] = 108'hfda3b868eca7d4b2a4d75165f8c;
    stim[4] = 108'hf93f3848a95f1e003afb27a6636;
    stim[5] = 108'hd6c7392f21d39f301e8e9af3c0f;
    stim[6] = 108'h9924f17f50c13a7fd02f6442dd8;
    stim[7] = 108'h934d24e65d49a1c42a7f0226fbb;
    stim[8] = 108'hd3f46dad3a7fb4ae060c20224bf;
    stim[9] = 108'hb216ff4f68d208d70f254f56b2b;
    stim[10] = 108'h8d566a81f81a55d88f1f2b11f6b;
    stim[11] = 108'hc59e250b76f93a15593a669d640;
    stim[12] = 108'hb3f0a17d58511cf4accfe46b69e;
    stim[13] = 108'hf97d603596ca697749786b5b395;
    stim[14] = 108'he3206bf4d2d93c9910a3b9d5101;
    stim[15] = 108'h950197c984657c3024e1d8f84f4;
    stim[16] = 108'h8fd7519aa1144d8a0c27b899fae;
    stim[17] = 108'h87ca1907d6464d0a8a29a872fd2;
    stim[18] = 108'he5ba3a51f5a2ac40fa66b27c6d1;
    stim[19] = 108'he439b13ce04c2c95fdbbd690a66;
    stim[20] = 108'hf0033afa621ffc9e32829bb802d;
    stim[21] = 108'ha53bb40588f9ed0f31d83b8cb0e;
    stim[22] = 108'hf68bae24250ac4d84897a47e0db;
    stim[23] = 108'hb83f5c8b299594282f6b88899a9;
    stim[24] = 108'hce73f513a7dbe922a74407fadcb;
    stim[25] = 108'h86b9cb6cf2b74dab83ff81a4067;
    stim[26] = 108'hcd9d8eeab77bc882225bd6e7b88;
    stim[27] = 108'hfc5a9bed516d0f54aa833ed30bc;
    stim[28] = 108'hac454740dbb189d01ec01bc70ee;
    stim[29] = 108'hfd9b495484b6d8b77ac47092a3d;
    stim[30] = 108'h83fd02bc5e410763cbeb99560ec;
    stim[31] = 108'hd5187340fa16ad55190adca3cf4;
    stim[32] = 108'hdd18603b5775b03a0f598018601;
    stim[33] = 108'hb4f8787f00968a2a275d40f793e;
    stim[34] = 108'he3c65841f5adb9a6a3de62ee812;
    stim[35] = 108'hfcdad5673a4594cf0a898de12eb;
    stim[36] = 108'hc8b52a842f2c8ce99dceb442e0c;
    stim[37] = 108'hb83d98933f6d8d61ac7647e2500;
    stim[38] = 108'hc2a148f9168c17cbdf71511ab15;
    stim[39] = 108'hf9d5b8405861a9cf03e3f57d0d1;
    stim[40] = 108'hefe88e757e9c0cc451ebd2441ff;
    stim[41] = 108'hbfb704dcb7c0d609486136d5d79;
    stim[42] = 108'hdee0700a8cfc34668f9937aba75;
    stim[43] = 108'had0025da9e21004515904bb13e2;
    stim[44] = 108'h8533fd39afc916fa2ef6c4d3b38;
    stim[45] = 108'hc075bcd968089d9bf9403caa0b7;
    stim[46] = 108'ha6fd68a8b72c78f6b34f9de0f5d;
    stim[47] = 108'hbdf50500690ee4924cae393448f;
    stim[48] = 108'h977194110655ccea0d5f117581b;
    stim[49] = 108'hb0f0fef074fa79742fd281b13eb;
    stim[50] = 108'hbab18d3f531ef5d5ee8a8fad08d;
    stim[51] = 108'hbf854c621db5e65691b5c63a0e1;
    stim[52] = 108'h9fd3b3790d9e6ca00c6a8a0094a;
    stim[53] = 108'hcbff24b21ddd9381c5112549360;
    stim[54] = 108'hd065986246e355e3eba24983142;
    stim[55] = 108'ha881f8b4eb18ce322160f13db57;
    stim[56] = 108'he0e636057e1b5cd573024f176d5;
    stim[57] = 108'he7fbecc73732578fbe5da4592e0;
    stim[58] = 108'he6904c415dcaee05efc73d5f30c;
    stim[59] = 108'ha7694b9764a2ee75717f2b7d45b;
    stim[60] = 108'hdf5203e3eb6b90ae07fb0498edc;
    stim[61] = 108'hb1bab637a91f174ea5b1c86916b;
    stim[62] = 108'hb1253d4c18faf5ba8445cab5454;
    stim[63] = 108'hf9b0883814222fcd10192f04b17;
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
      expv[0] = 144'h5402ab42811552a19a9500aad0b1773dddb6;
      expv[1] = 144'he7d672938xd9043ab6d9f59ca4e1d911318a;
      expv[2] = 144'h4420a3838163dd4fb7110828e0f07db5e46a;
      expv[3] = 144'h53ea595206ba8b2fc614fa96548168ee1a3b;
      expv[4] = 144'h2f8f001d07d93d331b0be3c007514fce122a;
      expv[5] = 144'h69cf980f0474d79e079a73e603d1b1ce4bc8;
      expv[6] = 144'h609d3fe8017b2216ec18274ffa01493c5fd4;
      expv[7] = 144'h24d0e21503f81137dd8934388551d3493997;
      expv[8] = 144'hbfda5703086101125fcff695c0c1fd1b6b4e;
      expv[9] = 144'h69046b87812a7ab5959a411ae1e185bfd3da;
      expv[10] = 144'h0d2aec4780f9588fb5834abb11e1559aa07e;
      expv[11] = 144'h7c9d0aac81d334eb203f2742ab23678942dd;
      expv[12] = 144'h288e7a56067f235b4f0a239e9581fc285f56;
      expv[13] = 144'he534bba48bc35ad9cad94d2ee9215f580d65;
      expv[14] = 144'h6c9e4c88051dcea880db27932200c81afd34;
      expv[15] = 144'h32be1812070ec7c27a0caf8604814065f261;
      expv[16] = 144'h0a26c506013dc4cfd70289b14191f5d466a8;
      expv[17] = 144'ha3268545094d4397e948c9a15141f28641f5;
      expv[18] = 144'h5156207d033593e3689455881f516e8e947d;
      expv[19] = 144'h26164afe85deb48533098592bfa10e6c4f38;
      expv[20] = 144'h8ffe4f190c14ddc016c3ff93c64100cebe98;
      expv[21] = 144'h7cf6879886c1dc65871f3da1e6214eed0162;
      expv[22] = 144'h05626c2404bd23f06d81589b0911a2eb8909;
      expv[23] = 144'h4aca1417835c444cd492b28505f10fd722ca;
      expv[24] = 144'hedf491538a203fd6e5db7d2454f19cfd44e9;
      expv[25] = 144'h5ba6d5c18ffc0d2033d6e9b57061ae72db3c;
      expv[26] = 144'hbde441110adeb73dc44f791044516763baad;
      expv[27] = 144'h3687aa550419f6985e0da1ea955116a6fb54;
      expv[28] = 144'hd8c4e80f0e00de387756313a03d11151d036;
      expv[29] = 144'h5b6c5bbd062384951e96db16ef4166d25521;
      expv[30] = 144'ha083b1e58f5ccab0764820ec7960ff40af17;
      expv[31] = 144'h8b56aa8c8856e51e7a42d5aaa321461cd03e;
      expv[32] = 144'h3ad81d078acc00c300ceb60741f146180ed5;
      expv[33] = 144'h4b45151382ea07bc9f12d14544e13e1e1fc0;
      expv[34] = 144'h56dcd35186f317740915b734d470f196107d;
      expv[35] = 144'ha2ca67850c4c6f0975c8b299e14136b559ce;
      expv[36] = 144'h164674ce8675a2170645919d33b02d4aa10b;
      expv[37] = 144'h36c6b0d603b23f12802db1ac35930f6624cf;
      expv[38] = 144'hc60be5ef8b8a88d58ad182f97be0a8523e45;
      expv[39] = 144'h30d4e781871fabe8688c3539e061756e1016;
      expv[40] = 144'hce0662288f5e9220ffd381988a21fa239d5f;
      expv[41] = 144'h606b04a40309b6aebcd81ac12911edc1372d;
      expv[42] = 144'h7e1a334784c9bd5d3a9f868cd1e1b81c02a3;
      expv[43] = 144'h9080228a8c825d89f1442008a2a1400976a7;
      expv[44] = 144'he48b7d1707b6269d9c5922df45d14cff4e6b;
      expv[45] = 144'h044ecdfc8201e5505b8113b37f201d6f365a;
      expv[46] = 144'h963c7b598a7cef07aec58f1ed671bf5a2a2d;
      expv[47] = 144'h077249260571c9a24781dc9249917d41401a;
      expv[48] = 144'haae675068af88bac0dcab99d41a1dc650441;
      expv[49] = 144'h7d3cba1786940d89f59f4f2e85e13c3fbc1d;
      expv[50] = 144'h8f7aeaf70c547d6846c3debabdd1ac634fd4;
      expv[51] = 144'h5af32b4885ae31d07096bccad231e1531887;
      expv[52] = 144'h4f36500603545004a513cd940191f4ecde43;
      expv[53] = 144'h6ec9c0e280892a49b01bb27038b0ffc92c87;
      expv[54] = 144'hf1aaf1f58d124c18a15c6abc7d6119661891;
      expv[55] = 144'h0c6719108b0789edabc319c64430207e2d3a;
      expv[56] = 144'h8dae6ab9881278bb6ac36b9aae60398d815f;
      expv[57] = 144'h192bc7df02ed22c970264af1f7d3fefb31cd;
      expv[58] = 144'h657702f78639eaf986195dc0bdf1a4131057;
      expv[59] = 144'h51773ab883f95bea2d945dceae21da52e5d9;
      expv[60] = 144'hb5c857038fd824c76e4d7215c0f1d480f8fa;
      expv[61] = 144'h0f8ba752858e4348b583e2e9d4b16ead8dea;
      expv[62] = 144'h7d7add42022e55aa2a1f5eb75081494f5306;
      expv[63] = 144'h1117e68800c978258b8445f9a2016c220e05;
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
