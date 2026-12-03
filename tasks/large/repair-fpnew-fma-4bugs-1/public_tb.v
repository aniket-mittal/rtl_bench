// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 115;
  localparam OW = 45;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_fma dut (
    .clk_i(clk),
    .rst_ni(in_vec[114:114]),
    .operands_i(in_vec[113:18]),
    .is_boxed_i(in_vec[17:15]),
    .rnd_mode_i(in_vec[14:12]),
    .op_i(in_vec[11:8]),
    .op_mod_i(in_vec[7:7]),
    .tag_i(in_vec[6:6]),
    .mask_i(in_vec[5:5]),
    .aux_i(in_vec[4:4]),
    .in_valid_i(in_vec[3:3]),
    .flush_i(in_vec[2:2]),
    .out_ready_i(in_vec[1:1]),
    .reg_ena_i(in_vec[0:0]),
    .in_ready_o(out_vec[44:44]),
    .result_o(out_vec[43:12]),
    .status_o(out_vec[11:7]),
    .extension_bit_o(out_vec[6:6]),
    .tag_o(out_vec[5:5]),
    .mask_o(out_vec[4:4]),
    .aux_o(out_vec[3:3]),
    .out_valid_o(out_vec[2:2]),
    .busy_o(out_vec[1:1]),
    .early_out_valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 115'h1000e424da8999ba6d9c66dc8291e;
    stim[1] = 115'h0488016de581e7fda7d6afe09cea1;
    stim[2] = 115'h421773ca54288da5c417565f86b6a;
    stim[3] = 115'h58c37a4a3f43da6ca1487368bf11e;
    stim[4] = 115'h3593201dcc92cbd2bfbd8c1216ae4;
    stim[5] = 115'h565ea77993327e9f0d077a1f6588f;
    stim[6] = 115'h7d694d1fb8928858d47206c0d224b;
    stim[7] = 115'h6aefc470784d89d29e968e79f5957;
    stim[8] = 115'h64e01a93043abd7b8ccaf59752e36;
    stim[9] = 115'h58c07aafa04397706f9a87a72fabb;
    stim[10] = 115'h78bbc33cea1eb3b05cb458a72575b;
    stim[11] = 115'h4924af713536b0f1ab6510b8b1d95;
    stim[12] = 115'h46f2416bb4ab5ef35a013e6e28592;
    stim[13] = 115'h6a09968131eb45ebf1b3f9d74b88e;
    stim[14] = 115'h5d1d55c777d0da0c307b3ddbd4c91;
    stim[15] = 115'h56f82802d2033068040cd4d8e8c3f;
    stim[16] = 115'h6033e1c70f4a8f80f657a90797fd8;
    stim[17] = 115'h6d0e0f8a8c4b8cd15742015c2d981;
    stim[18] = 115'h76fe0f4fd672b200c822eb22a1c7f;
    stim[19] = 115'h672c271dd1f4ce6280419acb126e0;
    stim[20] = 115'h7f1b025b2e9aab728c21f7025bf5b;
    stim[21] = 115'h41e16157cb3ff7a4155ca0295ebd9;
    stim[22] = 115'h41fd32fb1a90c0474d0a216285982;
    stim[23] = 115'h50ce2a2a1fcc3f4a53547fc1c2201;
    stim[24] = 115'h4e5f075a774b9208ad88fe1b91a1e;
    stim[25] = 115'h6a04832c0e8627731e80fbcddbd7b;
    stim[26] = 115'h5c80164b197ebb1b59d7f54330b5e;
    stim[27] = 115'h6b108b0aaced1533745fa8c33c575;
    stim[28] = 115'h45d671128cab18437d025cb9796e2;
    stim[29] = 115'h7dde94dd62fcfea04ba4e0b38e412;
    stim[30] = 115'h74a60c844f03d831f6151fb88f38d;
    stim[31] = 115'h6f6637493fe926feb11bed8602f74;
    stim[32] = 115'h68d95b536ccc42f807f97daa1d438;
    stim[33] = 115'h401d1761ce634668feb277b3469ce;
    stim[34] = 115'h69c97b2e18f7bf5a012283d0cd88e;
    stim[35] = 115'h7eabdcecedf2f7e4dafd3c48a5f91;
    stim[36] = 115'h64b7d96be886ab8623d840c450080;
    stim[37] = 115'h6a37eff3ed00937e07124cefac242;
    stim[38] = 115'h71460006fc7d5965f2f06dc67d160;
    stim[39] = 115'h523e9c094b90eae1fa837f45f752b;
    stim[40] = 115'h48f775dc0cd447684fbb6e46a836a;
    stim[41] = 115'h66df8d3fb546564ddb0b5633a475a;
    stim[42] = 115'h5e89c4ab66516320224fb37b4ba2a;
    stim[43] = 115'h4a08a6a72d3c02108f6733f64f3ed;
    stim[44] = 115'h590adf47e9c1b165e9a9393dcc801;
    stim[45] = 115'h7d4eaf2e7a53ad9b3138e100f8b10;
    stim[46] = 115'h5a131ab97d0bf090aee0862c76c74;
    stim[47] = 115'h578c5ed130a7a7ef5c0eb21c891ab;
    stim[48] = 115'h6151950b4978dd9a4b2551ae597e2;
    stim[49] = 115'h5fef2dafe0a315f053291600f83df;
    stim[50] = 115'h7d5bfeff03303c65bbd7aa0be1011;
    stim[51] = 115'h70eb42463fa4b24f185238127c4d8;
    stim[52] = 115'h450a1588941a7c9f7ad1db8d7bc52;
    stim[53] = 115'h48b2b361194d12fd1e754f406da3f;
    stim[54] = 115'h4cfab879f6768f5cb0c6e28f41fb2;
    stim[55] = 115'h6fcfc8fc4badc78b0b8f4c7525206;
    stim[56] = 115'h7acc0178fc655d8a9bcd476108b0b;
    stim[57] = 115'h65399b26e459e5362e6470dfe29cd;
    stim[58] = 115'h5288a0c2f2b4a9a018c7c9bc83d2b;
    stim[59] = 115'h59ccbb3c00f067d5d9b1a83f0733f;
    stim[60] = 115'h4bb1578f79d0cbe8dfbb4c5f65068;
    stim[61] = 115'h55334df8afc66a40eb7345da1bd4d;
    stim[62] = 115'h45030d94e6c92cc76a1673f66f734;
    stim[63] = 115'h6aba08859ab8939fc6fd8ae02043f;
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
      expv[0] = 45'h17fc0000084e;
      expv[1] = 45'h07fc00000850;
      expv[2] = 45'h17fc00000876;
      expv[3] = 45'h1630de9280ce;
      expv[4] = 45'h07fc00000870;
      expv[5] = 45'h17fc00000846;
      expv[6] = 45'h17fc00000066;
      expv[7] = 45'h17fc00000868;
      expv[8] = 45'h17fc00000858;
      expv[9] = 45'h17fc0000085e;
      expv[10] = 45'h17fc0000086e;
      expv[11] = 45'h07fc00000848;
      expv[12] = 45'h17fc00000848;
      expv[13] = 45'h17fc00000846;
      expv[14] = 45'h07fc00000848;
      expv[15] = 45'h17fc0000085e;
      expv[16] = 45'h07fc0000006e;
      expv[17] = 45'h07fc00000840;
      expv[18] = 45'h17fc0000087e;
      expv[19] = 45'h07fc00000870;
      expv[20] = 45'h17fc0000006e;
      expv[21] = 45'h07fc0000086e;
      expv[22] = 45'h17fc00000840;
      expv[23] = 45'h07fc00000040;
      expv[24] = 45'h17fc0000084e;
      expv[25] = 45'h17fc0000087e;
      expv[26] = 45'h17fc0000086e;
      expv[27] = 45'h07fc00000878;
      expv[28] = 45'h17fc00000870;
      expv[29] = 45'h17fc00000848;
      expv[30] = 45'h07fc00000046;
      expv[31] = 45'h07fc00000078;
      expv[32] = 45'h07fc0000085e;
      expv[33] = 45'h17fc00000866;
      expv[34] = 45'h17fc00000846;
      expv[35] = 45'h07fc00000048;
      expv[36] = 45'h07fc00000040;
      expv[37] = 45'h17fc00000060;
      expv[38] = 45'h0fe39b11b0f0;
      expv[39] = 45'h17fc00000856;
      expv[40] = 45'h17fc00000076;
      expv[41] = 45'h17fc0000086e;
      expv[42] = 45'h17fc00000856;
      expv[43] = 45'h07fc00000076;
      expv[44] = 45'h07fc00000840;
      expv[45] = 45'h07fc00000848;
      expv[46] = 45'h07fc00000878;
      expv[47] = 45'h17fc00000056;
      expv[48] = 45'h17fc00000870;
      expv[49] = 45'h18fb430ef0ee;
      expv[50] = 45'h07fc00000048;
      expv[51] = 45'h07fc0000086e;
      expv[52] = 45'h17fc00000868;
      expv[53] = 45'h17fc0000085e;
      expv[54] = 45'h17fc00000058;
      expv[55] = 45'h17fc00000040;
      expv[56] = 45'h17fc00000846;
      expv[57] = 45'h07fc00000866;
      expv[58] = 45'h17fc00000856;
      expv[59] = 45'h17fc0000005e;
      expv[60] = 45'h07fc00000076;
      expv[61] = 45'h07fc00000866;
      expv[62] = 45'h07fc00000858;
      expv[63] = 45'h17fc0000085e;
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
