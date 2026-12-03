// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 69;
  localparam OW = 69;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_fetch_fifo dut (
    .clk_i(clk),
    .rst_ni(in_vec[68:68]),
    .clear_i(in_vec[67:67]),
    .in_valid_i(in_vec[66:66]),
    .in_addr_i(in_vec[65:34]),
    .in_rdata_i(in_vec[33:2]),
    .in_err_i(in_vec[1:1]),
    .out_ready_i(in_vec[0:0]),
    .busy_o(out_vec[68:67]),
    .out_valid_o(out_vec[66:66]),
    .out_addr_o(out_vec[65:34]),
    .out_rdata_o(out_vec[33:2]),
    .out_err_o(out_vec[1:1]),
    .out_err_plus2_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 69'h0142cc6b0c383c2655;
    stim[1] = 69'h04ba81533e57331a9d;
    stim[2] = 69'h1a762e7badb834a379;
    stim[3] = 69'h1f1fb33dba669fb6cf;
    stim[4] = 69'h176a77e576c69e472b;
    stim[5] = 69'h18e6d12bbb97c2e0d0;
    stim[6] = 69'h12b3a051b8a4172740;
    stim[7] = 69'h1819bd1d1fc1eeaede;
    stim[8] = 69'h180a86ef3e28af91ee;
    stim[9] = 69'h1192fca781e68e801d;
    stim[10] = 69'h1ccddfe1c8fe1f2e39;
    stim[11] = 69'h16b878502d06cf5506;
    stim[12] = 69'h1e001ee088c4bd7355;
    stim[13] = 69'h1c400ed1b9e794ce50;
    stim[14] = 69'h1f97f775296fc05431;
    stim[15] = 69'h1d1721dadd1a543c25;
    stim[16] = 69'h19d21be0889f382175;
    stim[17] = 69'h1ff665ade05313db68;
    stim[18] = 69'h17d12b363e56791749;
    stim[19] = 69'h1f955a34526e4cd743;
    stim[20] = 69'h1b9c91e90776dd131b;
    stim[21] = 69'h19f09f86a370c20317;
    stim[22] = 69'h105ca32e155c7d7a8f;
    stim[23] = 69'h14d27982ab7dff7c2f;
    stim[24] = 69'h1e1563b32394c13a7d;
    stim[25] = 69'h1ec177dec22a0f7505;
    stim[26] = 69'h12dcff513963053dc2;
    stim[27] = 69'h1f41ce0d21d49b2053;
    stim[28] = 69'h172661561c1050b4c8;
    stim[29] = 69'h107d79c56572f73936;
    stim[30] = 69'h1a1b1b710a66c2be36;
    stim[31] = 69'h14e76b4a4392fb047e;
    stim[32] = 69'h1370a55d365c586b58;
    stim[33] = 69'h074410c6aa60b1b6a5;
    stim[34] = 69'h19158b52f1be101abd;
    stim[35] = 69'h1ecba3b035723b29cb;
    stim[36] = 69'h1fc98d5bbcc3b7ce1a;
    stim[37] = 69'h1ec592a057a8bf6681;
    stim[38] = 69'h1c6fd6787e04574f6b;
    stim[39] = 69'h1ec27a0b605b506d3f;
    stim[40] = 69'h11c61e5ad1147092f6;
    stim[41] = 69'h1d00dfb0337d28b468;
    stim[42] = 69'h113af6a6e930c61317;
    stim[43] = 69'h1eeaaf2d48d2d7847a;
    stim[44] = 69'h1663b55642e738d2a4;
    stim[45] = 69'h1ee6c1a5ad13f63159;
    stim[46] = 69'h1db4e6de3714c0787b;
    stim[47] = 69'h1f87ed8954d8d55e18;
    stim[48] = 69'h1146a8c9d236902b97;
    stim[49] = 69'h19265354ae1a36e475;
    stim[50] = 69'h10ff5504047176654f;
    stim[51] = 69'h1375138639901fb8f9;
    stim[52] = 69'h10c4c8d9886012c0ef;
    stim[53] = 69'h14459165796380df41;
    stim[54] = 69'h122118db3de78a5331;
    stim[55] = 69'h156ca0b4b73200b3ff;
    stim[56] = 69'h10edcd3ed2206e2e7f;
    stim[57] = 69'h1c380836706003e1d3;
    stim[58] = 69'h189415d1d277c03eaa;
    stim[59] = 69'h1f227d1b5ac6bdd6ec;
    stim[60] = 69'h1045bc756761cd07a0;
    stim[61] = 69'h1cfd2b1acb89044967;
    stim[62] = 69'h1eba8365b8715ffca3;
    stim[63] = 69'h1d24db83ffb830c3c7;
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
      expv[0] = 69'h0xxxxxxxxx383c2654;
      expv[1] = 69'h0xxxxxxxxx57331a9c;
      expv[2] = 69'h0xxxxxxxxxb834a378;
      expv[3] = 69'h02762e7babb6ce669e;
      expv[4] = 69'h031fb33dba472ac69e;
      expv[5] = 69'h031fb33dbae0d2c69e;
      expv[6] = 69'h00e6d12bbb2740a414;
      expv[7] = 69'h00e6d12bbaaedfc1ee;
      expv[8] = 69'h0019bd1d1b91ee28ae;
      expv[9] = 69'h000a86ef3a801de68c;
      expv[10] = 69'h000a86ef3b2e38fe1c;
      expv[11] = 69'h00cddfe1cb550506ce;
      expv[12] = 69'h04cddfe1c9735506ce;
      expv[13] = 69'h06001ee088ce51e794;
      expv[14] = 69'h04400ed1b854316fc0;
      expv[15] = 69'h0797f775283c251a54;
      expv[16] = 69'h011721dad821749f38;
      expv[17] = 69'h05d21be08bdb685310;
      expv[18] = 69'h07f665ade256791748;
      expv[19] = 69'h07f665ade8d7425679;
      expv[20] = 69'h03955a345376dd131a;
      expv[21] = 69'h039c91e90370c20316;
      expv[22] = 69'h01f09f86a15c7d7a8e;
      expv[23] = 69'h05f09f86a37dff7c2e;
      expv[24] = 69'h05f09f86b394c13a7c;
      expv[25] = 69'h061563b3222a0f7504;
      expv[26] = 69'h02c177dec163053dc2;
      expv[27] = 69'h06c177dec1d49b2052;
      expv[28] = 69'h0741ce0d201050b4c8;
      expv[29] = 69'h0741ce0d201050b4c8;
      expv[30] = 69'h0741ce0d201050b4c8;
      expv[31] = 69'h021b1b710b047f92fa;
      expv[32] = 69'h021b1b71086b5b92fa;
      expv[33] = 69'h061b1b7109b6a660b0;
      expv[34] = 69'h021b1b7111be101abc;
      expv[35] = 69'h05158b52f1723b29ca;
      expv[36] = 69'h06cba3b030c3b7ce1a;
      expv[37] = 69'h03c98d5bbb6683a8bc;
      expv[38] = 69'h06c592a05204574f6a;
      expv[39] = 69'h006fd678786d3c5b52;
      expv[40] = 69'h02c27a0b61147092f6;
      expv[41] = 69'h06c27a0b637d28b468;
      expv[42] = 69'h0100dfb03130c61316;
      expv[43] = 69'h0500dfb030d2d7847a;
      expv[44] = 69'h06eaaf2d48d2a6e738;
      expv[45] = 69'h06eaaf2d4a315ae738;
      expv[46] = 69'h02e6c1a5a8787b14c2;
      expv[47] = 69'h05b4e6de30d8d55e18;
      expv[48] = 69'h0387ed895236902b96;
      expv[49] = 69'h0387ed89521a36e474;
      expv[50] = 69'h01265354aa654c7176;
      expv[51] = 69'h01265354abb8f9901c;
      expv[52] = 69'h01265354aac0ec6012;
      expv[53] = 69'h05265354a8df416380;
      expv[54] = 69'h01265354b1e78a5330;
      expv[55] = 69'h05265354b33200b3fe;
      expv[56] = 69'h01265354c2206e2e7e;
      expv[57] = 69'h05265354c06003e1d2;
      expv[58] = 69'h003808367277c03eaa;
      expv[59] = 69'h049415d1d2c6bdd6ec;
      expv[60] = 69'h03227d1b5907a361cc;
      expv[61] = 69'h03227d1b5849678906;
      expv[62] = 69'h00fd2b1acbfca0715e;
      expv[63] = 69'h02ba8365b8c3c7b832;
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
