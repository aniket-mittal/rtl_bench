// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 149;
  localparam OW = 75;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_opgroup_fmt_slice_B0DD3 dut (
    .clk_i(clk),
    .rst_ni(in_vec[148:148]),
    .operands_i(in_vec[147:20]),
    .is_boxed_i(in_vec[19:18]),
    .rnd_mode_i(in_vec[17:15]),
    .op_i(in_vec[14:11]),
    .op_mod_i(in_vec[10:10]),
    .vectorial_op_i(in_vec[9:9]),
    .tag_i(in_vec[8:8]),
    .simd_mask_i(in_vec[7:4]),
    .in_valid_i(in_vec[3:3]),
    .flush_i(in_vec[2:2]),
    .out_ready_i(in_vec[1:1]),
    .reg_ena_i(in_vec[0:0]),
    .in_ready_o(out_vec[74:74]),
    .result_o(out_vec[73:10]),
    .status_o(out_vec[9:5]),
    .extension_bit_o(out_vec[4:4]),
    .tag_o(out_vec[3:3]),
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
    stim[0] = 149'h02d36d1794eb98e5ddfe32a36c8a0ac13415e0;
    stim[1] = 149'h045c03a11932ea5951b65e3076222f58f93f53;
    stim[2] = 149'h10a688cb41027c1cb4ee440f45cfec065b2c2e;
    stim[3] = 149'h1cbc8960e1aceb37d53d525bd54a209ba9d447;
    stim[4] = 149'h123c24fd39ee74e63efef311d49468c11574c7;
    stim[5] = 149'h13b613d255f6f2bcf10a8112ab6c4ce1bc21a8;
    stim[6] = 149'h1df9fd7a439416157f6603d0ab49b60675c3a8;
    stim[7] = 149'h160a8dce01ca39345c60c6bbbbe565474a4fb9;
    stim[8] = 149'h18757170e83fa7cbdd29ee1b482c921e0041a6;
    stim[9] = 149'h1c555cbd9f44acf30edd8905c6b74d933bec3f;
    stim[10] = 149'h10c5e0c46b80e6ea2a35a14ba9f5600ce2c963;
    stim[11] = 149'h14b2e9cecf3554247a10523338b81bc21148c3;
    stim[12] = 149'h194f94e3fe02889a60194880a6bf4cc36c44d8;
    stim[13] = 149'h1ff6d848cfd07487025ae1b0850440dfb6017b;
    stim[14] = 149'h16e160a97cb47fd470ec174f4ed4eda5f0117b;
    stim[15] = 149'h1a7d8d38efcb99588719f3be8b85b00796cf4e;
    stim[16] = 149'h14253f85b8b29c81667eaf4869a30f540657d5;
    stim[17] = 149'h16f732ea0c00d179d4ada997c424f50bcdb7ab;
    stim[18] = 149'h16862ffd8e47b0b36fbd846b70524050ae8371;
    stim[19] = 149'h18e18c449c762e8b5528f416cb32330a391de4;
    stim[20] = 149'h11f6b2a080bbb6087927dd533331476e3a0e1d;
    stim[21] = 149'h1099f6d2b2a6c78ae0cd7b71b96a34a104f53a;
    stim[22] = 149'h17a74475f02b0d3d61c3c50043c79d96d4d1df;
    stim[23] = 149'h1bdcb70ec6ec5dca8869c47dfd77c8aa0a3a40;
    stim[24] = 149'h1e823c3d519dff2b22cb7e78534b534fb7085f;
    stim[25] = 149'h115803c4d2d239b27cdb4ff3ac5418121354d8;
    stim[26] = 149'h19050bc5d3724e8a4b9d4226e00d07099d228e;
    stim[27] = 149'h17413441688eb4ac219094394dfed1b09b4d2d;
    stim[28] = 149'h1a974ca232346a57e19fa6b379713bfe5dd2c8;
    stim[29] = 149'h136ee6cfdc91a8930988e812737e9d71d0c33c;
    stim[30] = 149'h1fe96c63403853f9678f4adba5efef835f4f49;
    stim[31] = 149'h1b31b5a45849e9be15b6bf77b26f64652ca16c;
    stim[32] = 149'h19a76bde8cfc75322b79d5a58a660ca564a2b0;
    stim[33] = 149'h15f68a1fe08e4f327c6a21068e3f309df7ccdb;
    stim[34] = 149'h13935ce7d10a1b676958d03f1f36adca85b6c0;
    stim[35] = 149'h106599433c6e6803e37d6b89c838c5016f1df0;
    stim[36] = 149'h19132fb5123258aca19d416d40dcd8fc8920e6;
    stim[37] = 149'h1cc5ea7fbc832aada6d9cd76a1de78ab0350df;
    stim[38] = 149'h1f7503805f980207d7fe53ad9bf8d20c5ea6e5;
    stim[39] = 149'h19e54c9e48ad5219a218f1d90ebd41551eddd0;
    stim[40] = 149'h1e59ffa943173afe927c691beb7fc45c427e0d;
    stim[41] = 149'h100d86f88dc4737af14dbc1449d1cc9d661b88;
    stim[42] = 149'h1e70020a25459dcca45a38afaab69bebc02582;
    stim[43] = 149'h178e1c46d632251c14269807a372e6660c261f;
    stim[44] = 149'h146a09470aef6e192555607bc22da3596dd970;
    stim[45] = 149'h15691c9893dd1f81bb9c1e92d528f90f1f5d01;
    stim[46] = 149'h1bf2403c170894b360d6493f662f655d0824b5;
    stim[47] = 149'h18e67337a481651aaed9e002eb45fff0b9a7ed;
    stim[48] = 149'h1d09d62ced8695df91c5657986c2bfa5d9d6a7;
    stim[49] = 149'h1137c2fb7f4bb779af0952476859878cd3596b;
    stim[50] = 149'h1e816c32980843be28f2d593af5cbddac80f76;
    stim[51] = 149'h1e1483367772334e28626b71b0590c807a8a1c;
    stim[52] = 149'h1e3a8b4b7621f948fdbed1c5686a913e33f587;
    stim[53] = 149'h143d7854d96439d9803e845e38b95b443443f0;
    stim[54] = 149'h14972020d7698f39aa8acea61296d63c32c379;
    stim[55] = 149'h15d71666385f6c25d6e0fe26ed5ee0513bb72b;
    stim[56] = 149'h1a9b764bcd9b393c44bf680902cc83f413f799;
    stim[57] = 149'h1e5b9e29fa568a2b6e3fa15f098e1f35c17c7c;
    stim[58] = 149'h1187f306dc4100e7a5cb8258176871f14f37d4;
    stim[59] = 149'h19a3231514f6e80fad93185114e5e8172db6e2;
    stim[60] = 149'h14187d5474810e342b4da68e0f899193fa391a;
    stim[61] = 149'h1cb9413faf3109672941895045e5493a327e14;
    stim[62] = 149'h19ad707dc59c938ef62866d8923d7b304046bd;
    stim[63] = 149'h1a535a0f8c9334a0e8af70f04705f03dd0198f;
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
      expv[0] = 75'h3fffffffffffffffc18;
      expv[1] = 75'h7fffffffffffffffc18;
      expv[2] = 75'h7fffffffffffe020416;
      expv[3] = 75'h7fffffffffffffffc10;
      expv[4] = 75'h7fffffffffffffffc10;
      expv[5] = 75'h3fffffffffffe02041e;
      expv[6] = 75'h202060206020602040e;
      expv[7] = 75'h000000001818181800e;
      expv[8] = 75'h4000000000000000008;
      expv[9] = 75'h7fffffffffffe0207f6;
      expv[10] = 75'h4000000000000080008;
      expv[11] = 75'h4000000000000080000;
      expv[12] = 75'h0000000000000000006;
      expv[13] = 75'h7fffffffffffe0207fe;
      expv[14] = 75'h7fffffffffffe0207fe;
      expv[15] = 75'h400000001090a09100e;
      expv[16] = 75'h3fffffffffffffffc18;
      expv[17] = 75'h52b6a65f1093d42f00e;
      expv[18] = 75'h3fffffffffffffffc18;
      expv[19] = 75'h3fffffffffffffffc18;
      expv[20] = 75'h20206020602060207f6;
      expv[21] = 75'h7fffffffffffe0207fe;
      expv[22] = 75'h7fffffffffffe0207fe;
      expv[23] = 75'h3fffffffffffffffc10;
      expv[24] = 75'h7fffffffffffe0207f6;
      expv[25] = 75'h3fffffffffffe0207f6;
      expv[26] = 75'h60206020602060207f6;
      expv[27] = 75'h000000000000008000e;
      expv[28] = 75'h20206020602060207f6;
      expv[29] = 75'h000000000000000020e;
      expv[30] = 75'h0000000010a090a080e;
      expv[31] = 75'h3fffffffffffe02041e;
      expv[32] = 75'h3fffffffffffffffc10;
      expv[33] = 75'h4000000000000010006;
      expv[34] = 75'h3fffffffffffffffc10;
      expv[35] = 75'h3fffffffffffffffc18;
      expv[36] = 75'h7fffffffffffffffc10;
      expv[37] = 75'h7fffffffffffe0207f6;
      expv[38] = 75'h3fffffffffffffffc10;
      expv[39] = 75'h3fffffffffffffffc18;
      expv[40] = 75'h2020602060206020416;
      expv[41] = 75'h20206020602060207fe;
      expv[42] = 75'h7fffffffffffffffc18;
      expv[43] = 75'h60206020602060207f6;
      expv[44] = 75'h3fffffffffffffffc18;
      expv[45] = 75'h3fffffffffffffffc18;
      expv[46] = 75'h3fffffffffffffffc10;
      expv[47] = 75'h20206020602060207fe;
      expv[48] = 75'h7fffffffffffffffc10;
      expv[49] = 75'h7fffffffffffe02041e;
      expv[50] = 75'h7fffffffffffffffc18;
      expv[51] = 75'h20206020602060207f6;
      expv[52] = 75'h7fffffffffffffffc18;
      expv[53] = 75'h0000000000000000008;
      expv[54] = 75'h202060206020602040e;
      expv[55] = 75'h602060206020602041e;
      expv[56] = 75'h20206020602060207fe;
      expv[57] = 75'h3fffffffffffe0207f6;
      expv[58] = 75'h3fffffffffffffffc18;
      expv[59] = 75'h7fffffffffffffffc10;
      expv[60] = 75'h7ffffffffffff8d081e;
      expv[61] = 75'h3fffffffffffffffc10;
      expv[62] = 75'h0000000000000000206;
      expv[63] = 75'h7fffffffffffe02041e;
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
