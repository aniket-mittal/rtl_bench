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
    stim[0] = 115'h2e4df071adc79ca6e283a10a70bc4;
    stim[1] = 115'h3cd2bdc8bfc057547db5f0b68f98b;
    stim[2] = 115'h6d472e0534488d17f51ca4f248b95;
    stim[3] = 115'h62ea8abf2c4d3fe5de58f31155018;
    stim[4] = 115'h75c1187f4484b3cfb5a3b13f31e7c;
    stim[5] = 115'h6f2eb58fee0094715314e0de92185;
    stim[6] = 115'h781c1c76a595bc6f88019487096eb;
    stim[7] = 115'h590294b8a7574488edd01a1ed0cb9;
    stim[8] = 115'h46cba36aed8fa5b2ff9fe1bff1d54;
    stim[9] = 115'h5269b4419d547168fb3d78bb7c0e5;
    stim[10] = 115'h602d9eaa00a3a700a4d6b57b3f5cc;
    stim[11] = 115'h57d1d94a0370c3fee79fea761b40c;
    stim[12] = 115'h6aef4254a4cd779248486027af654;
    stim[13] = 115'h5872eff83852bd928dd2de61e40e8;
    stim[14] = 115'h7d175e1d04523f02181fcd06dc481;
    stim[15] = 115'h4135ce2f57d00efa22ce65199b23d;
    stim[16] = 115'h5c91530f37d29b09304a8891b344d;
    stim[17] = 115'h60bacb53f19086583023af0ba7581;
    stim[18] = 115'h7205e9df86abfb7a409be481fe1de;
    stim[19] = 115'h72c4c69aa554ddbd5572e7f48c20e;
    stim[20] = 115'h6ebc3fff6bee328411de55fd65339;
    stim[21] = 115'h7083bc54bb022ecc2262fca22829a;
    stim[22] = 115'h770660f32fe621c58c388995dab97;
    stim[23] = 115'h7e88bfea414ff18b52759ffac9b36;
    stim[24] = 115'h745babe4db14987d26422774c8367;
    stim[25] = 115'h616ade3d2f83a87581ac32e9cea55;
    stim[26] = 115'h7f0fddbce3158913c75b5d718023d;
    stim[27] = 115'h51af07423aafb837a18256f09ab6f;
    stim[28] = 115'h66f087173ec6a559f7dd8d209a35f;
    stim[29] = 115'h7c2d889c5bb2ed6495e74279490fd;
    stim[30] = 115'h74710c6d344669b9d82f1ca127088;
    stim[31] = 115'h422eaf6e34701754e106499ac7098;
    stim[32] = 115'h7e4266b4ad95f4ed331a47d5817d7;
    stim[33] = 115'h555b4bdd6fa6e29a3d17c81f91dd3;
    stim[34] = 115'h6d5cfa7eca0948bdf33918bad6d0d;
    stim[35] = 115'h6724c5679503d449779444181a886;
    stim[36] = 115'h5f4fc8b9c6280aad014f4a281b05c;
    stim[37] = 115'h5b45534b28af4708fc297c4f3f590;
    stim[38] = 115'h70a6396968eb2553f62cc14d4d748;
    stim[39] = 115'h7cf8ae874cb6669a6334268b3566a;
    stim[40] = 115'h483d7be5df6b6947c2ebef6b2fd43;
    stim[41] = 115'h70de05592af604d4d5557cb016d59;
    stim[42] = 115'h55ec542b7765c0715edb83a2a165f;
    stim[43] = 115'h4de89252a1a812b1e56924d90d8e7;
    stim[44] = 115'h7af925f48d5b0420791ea84a0d6ba;
    stim[45] = 115'h6df702760b9e244bfe6e06ed957f3;
    stim[46] = 115'h7589ddcb136fc9b125013ae2a19fa;
    stim[47] = 115'h5c4d92c1ac120cd4e07bb54828401;
    stim[48] = 115'h70491255a30faa094a4c3981dced7;
    stim[49] = 115'h65336233b4329cf9a22ec586420c4;
    stim[50] = 115'h4b2eef44d211057cc51af9dba023d;
    stim[51] = 115'h44dbf453ad3450968897c5f11c3bf;
    stim[52] = 115'h5249e317bc25768b0552201c911e1;
    stim[53] = 115'h5e75e0a9515c4e6008bbb1e14d5a5;
    stim[54] = 115'h7e90492fec0e31c31817cef89960e;
    stim[55] = 115'h58f07163a8e4426f3ae88ac9ba540;
    stim[56] = 115'h42e2812f8a088b7e06126bbbc77dc;
    stim[57] = 115'h49adfd25ae80df760fbfd98a5c3ce;
    stim[58] = 115'h09b44a865ad605fb382bf34d19ffb;
    stim[59] = 115'h6e6119494b55fd32e9afcbf3cb967;
    stim[60] = 115'h4aed73c6c4cc672b3ba50c7c3b176;
    stim[61] = 115'h57cfe3070795b251e70fbceb880f3;
    stim[62] = 115'h6a287d0c6c176ffafe5044153a172;
    stim[63] = 115'h74e648cc401882733dec370b810b2;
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
      expv[0] = 45'h07fc00000860;
      expv[1] = 45'h17fc00000846;
      expv[2] = 45'h07fc00000848;
      expv[3] = 45'h07fc0000004e;
      expv[4] = 45'h07fc0000087e;
      expv[5] = 45'h07fc00000040;
      expv[6] = 45'h17fc00000876;
      expv[7] = 45'h07fc0000085e;
      expv[8] = 45'h07fc00000868;
      expv[9] = 45'h0ff8000002f0;
      expv[10] = 45'h07fc00000866;
      expv[11] = 45'h07fc00000846;
      expv[12] = 45'h07fc00000868;
      expv[13] = 45'h07fc00000076;
      expv[14] = 45'h07fc00000840;
      expv[15] = 45'h07fc0000005e;
      expv[16] = 45'h07fc00000866;
      expv[17] = 45'h07fc00000840;
      expv[18] = 45'h14817a77e0ee;
      expv[19] = 45'h17fc00000046;
      expv[20] = 45'h07fc0000005e;
      expv[21] = 45'h17fc0000004e;
      expv[22] = 45'h17fc00000848;
      expv[23] = 45'h17fc00000858;
      expv[24] = 45'h17fc00000070;
      expv[25] = 45'h07fc00000868;
      expv[26] = 45'h07fc0000005e;
      expv[27] = 45'h17fc00000876;
      expv[28] = 45'h17f7fffff2ee;
      expv[29] = 45'h07fc0000007e;
      expv[30] = 45'h07fc00000046;
      expv[31] = 45'h07fc0000004e;
      expv[32] = 45'h17fc00000868;
      expv[33] = 45'h17fc00000868;
      expv[34] = 45'h07fc00000846;
      expv[35] = 45'h17fc00000840;
      expv[36] = 45'h07fc0000006e;
      expv[37] = 45'h07fc00000848;
      expv[38] = 45'h07fc00000866;
      expv[39] = 45'h17fc00000876;
      expv[40] = 45'h17fc00000860;
      expv[41] = 45'h07fc0000086e;
      expv[42] = 45'h17fc0000086e;
      expv[43] = 45'h17fc00000870;
      expv[44] = 45'h17fc0000085e;
      expv[45] = 45'h17fc00000878;
      expv[46] = 45'h17fc0000087e;
      expv[47] = 45'h07fc00000840;
      expv[48] = 45'h17fc00000868;
      expv[49] = 45'h07fc00000060;
      expv[50] = 45'h07fc0000005e;
      expv[51] = 45'h197b65c3a0de;
      expv[52] = 45'h07fc00000070;
      expv[53] = 45'h07fc00000850;
      expv[54] = 45'h17fc00000846;
      expv[55] = 45'h07fc00000860;
      expv[56] = 45'h07fc0000086e;
      expv[57] = 45'h1b9832ed30e6;
      expv[58] = 45'h17fc0000007e;
      expv[59] = 45'h17fc00000870;
      expv[60] = 45'h1424da2720f8;
      expv[61] = 45'h17fc00000078;
      expv[62] = 45'h1ea273bd50f8;
      expv[63] = 45'h17fc00000058;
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
