// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 77;
  localparam OW = 33;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_alu_div dut (
    .Clk_CI(clk),
    .Rst_RBI(in_vec[76:76]),
    .OpA_DI(in_vec[75:44]),
    .OpB_DI(in_vec[43:12]),
    .OpBShift_DI(in_vec[11:6]),
    .OpBIsZero_SI(in_vec[5:5]),
    .OpBSign_SI(in_vec[4:4]),
    .OpCode_SI(in_vec[3:2]),
    .InVld_SI(in_vec[1:1]),
    .OutRdy_SI(in_vec[0:0]),
    .OutVld_SO(out_vec[32:32]),
    .Res_DO(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 77'h1d3a3265e2f7fbf08a6d;
    stim[1] = 77'h1431d5f59e2ae42315c8;
    stim[2] = 77'h021077be4b7e6d399482;
    stim[3] = 77'h059544f99b7e50d9ad9c;
    stim[4] = 77'h0016cde35d41562aac61;
    stim[5] = 77'h07844e14e6147057a0f3;
    stim[6] = 77'h0b20749e75806161b97a;
    stim[7] = 77'h007049c2327378f67fb5;
    stim[8] = 77'h0df4a2db04aa08c159c1;
    stim[9] = 77'h08de1e23ca77335f11f7;
    stim[10] = 77'h056fce212329799fea66;
    stim[11] = 77'h02badcfc2e79dee71f46;
    stim[12] = 77'h019803f1c159b779aafd;
    stim[13] = 77'h09b845f4a7d45b49684a;
    stim[14] = 77'h07293093bc736bb624a1;
    stim[15] = 77'h021c3669b16ae6595145;
    stim[16] = 77'h06bddc1d39b84a66c661;
    stim[17] = 77'h01eb5d924a4dd5efd6ba;
    stim[18] = 77'h09480e0152eec626cfc9;
    stim[19] = 77'h006c26ac382966ac3e33;
    stim[20] = 77'h096241b0addca7202dfc;
    stim[21] = 77'h07211434a07937ced869;
    stim[22] = 77'h0ac41f69248f47672bbc;
    stim[23] = 77'h0b682d905954c072c3a6;
    stim[24] = 77'h0bfdf0a897f580bcaf35;
    stim[25] = 77'h083934a3e0d1678e09c6;
    stim[26] = 77'h18affa672eedf81d4140;
    stim[27] = 77'h01fc1a9a5d392f34d962;
    stim[28] = 77'h058f32e4604592ced0e2;
    stim[29] = 77'h04b2742ec7ee63a6f1a6;
    stim[30] = 77'h0c9a406861e3eec3a1b7;
    stim[31] = 77'h03179be97a3f36011cae;
    stim[32] = 77'h05edf5f1baab5882acce;
    stim[33] = 77'h05b90042f20a069d3015;
    stim[34] = 77'h02acb6c23da4bb081a66;
    stim[35] = 77'h0707445ae121b12e241e;
    stim[36] = 77'h093f8bfc77fbaa7d23e1;
    stim[37] = 77'h02cbfe8f707684a5d199;
    stim[38] = 77'h0f3319cac026e6010782;
    stim[39] = 77'h06b43031d5dcaf5a60e9;
    stim[40] = 77'h04dbbeef0240fb6db1db;
    stim[41] = 77'h0227ffb41c26a1c4f9b1;
    stim[42] = 77'h09638e182ceb41d27e26;
    stim[43] = 77'h01daa99c638f139b74e6;
    stim[44] = 77'h04677704da9c15acaeeb;
    stim[45] = 77'h00e596529d383fab9996;
    stim[46] = 77'h07edc2fcb6f97c328328;
    stim[47] = 77'h0c6c7d619e1d232c6d2f;
    stim[48] = 77'h0bb3537e2bf0ba68a26a;
    stim[49] = 77'h025975df72907e975343;
    stim[50] = 77'h0c266b8842f7c76193b8;
    stim[51] = 77'h0bce056d47d25c8b51e9;
    stim[52] = 77'h04e8049db1cc8e47928a;
    stim[53] = 77'h022cb0add478b9e4f3aa;
    stim[54] = 77'h07188160cff8aa4d6292;
    stim[55] = 77'h048292648bc9c28c8328;
    stim[56] = 77'h0c6c087ea944c466cd0e;
    stim[57] = 77'h0997b1a87beb4190bb6d;
    stim[58] = 77'h0729ac3ea8ec3968662c;
    stim[59] = 77'h0d5d4c806f8eae31733d;
    stim[60] = 77'h0eb8d7b35216eb5b498f;
    stim[61] = 77'h092d539adf8c633ca809;
    stim[62] = 77'h0c32b6b3b42b5a960e82;
    stim[63] = 77'h088221ac4e8c98a4431e;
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
      expv[0] = 33'h100000000;
      expv[1] = 33'h100000000;
      expv[2] = 33'h000000000;
      expv[3] = 33'h100000000;
      expv[4] = 33'h100000000;
      expv[5] = 33'h000000000;
      expv[6] = 33'h000000000;
      expv[7] = 33'h100000000;
      expv[8] = 33'h100000000;
      expv[9] = 33'h000000000;
      expv[10] = 33'h000000000;
      expv[11] = 33'h000000000;
      expv[12] = 33'h100000000;
      expv[13] = 33'h000000000;
      expv[14] = 33'h100000000;
      expv[15] = 33'h100000000;
      expv[16] = 33'h100000000;
      expv[17] = 33'h000000000;
      expv[18] = 33'h100000000;
      expv[19] = 33'h000000000;
      expv[20] = 33'h100000000;
      expv[21] = 33'h100000000;
      expv[22] = 33'h100000000;
      expv[23] = 33'h000000000;
      expv[24] = 33'h100000000;
      expv[25] = 33'h000000000;
      expv[26] = 33'h100000000;
      expv[27] = 33'h000000000;
      expv[28] = 33'h000000000;
      expv[29] = 33'h000000000;
      expv[30] = 33'h000000000;
      expv[31] = 33'h000000000;
      expv[32] = 33'h000000000;
      expv[33] = 33'h100000000;
      expv[34] = 33'h000000000;
      expv[35] = 33'h000000000;
      expv[36] = 33'h100000000;
      expv[37] = 33'h100000000;
      expv[38] = 33'h000000000;
      expv[39] = 33'h100000000;
      expv[40] = 33'h000000000;
      expv[41] = 33'h100000000;
      expv[42] = 33'h000000000;
      expv[43] = 33'h000000000;
      expv[44] = 33'h000000000;
      expv[45] = 33'h000000000;
      expv[46] = 33'h100000000;
      expv[47] = 33'h000000000;
      expv[48] = 33'h000000000;
      expv[49] = 33'h000000000;
      expv[50] = 33'h100000000;
      expv[51] = 33'h100000000;
      expv[52] = 33'h000000000;
      expv[53] = 33'h000000000;
      expv[54] = 33'h000000000;
      expv[55] = 33'h100000000;
      expv[56] = 33'h000000000;
      expv[57] = 33'h100000000;
      expv[58] = 33'h100000000;
      expv[59] = 33'h100000000;
      expv[60] = 33'h000000000;
      expv[61] = 33'h100000000;
      expv[62] = 33'h000000000;
      expv[63] = 33'h000000000;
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
