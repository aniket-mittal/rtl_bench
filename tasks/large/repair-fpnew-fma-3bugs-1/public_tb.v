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
    stim[0] = 115'h2cadf41ed991faa6e3c84ef957a56;
    stim[1] = 115'h19463646fe7687e61de4702a52ff4;
    stim[2] = 115'h659534fa34af3f248077d832b354a;
    stim[3] = 115'h5e20ec0b7671b4f157ee16013916b;
    stim[4] = 115'h6ab7378f89a6f0eb94827d94cdf33;
    stim[5] = 115'h5ecaf84ce421648d394756b13c1cf;
    stim[6] = 115'h5cb5f50cd1b39afd2b0fa8fb17c77;
    stim[7] = 115'h5be3cb8eb20450e5375938a7e1273;
    stim[8] = 115'h73bc36253a12cbf31b5d21cc71a5b;
    stim[9] = 115'h40a74ba01f9d66d66e43247c2af3c;
    stim[10] = 115'h518217d0d7fa3111d1ff183c7acda;
    stim[11] = 115'h6ea5e969adb115e19d0bf16da1d9c;
    stim[12] = 115'h7849dca9f3cba45c65ba19b877a09;
    stim[13] = 115'h5acfffd12601cf4c1617d6d97d7fa;
    stim[14] = 115'h5594978bbafc56725afbe40c0a365;
    stim[15] = 115'h621766bd1c07f65867f42550d4cb4;
    stim[16] = 115'h7cfd140e04f0de57be7e0c55145e6;
    stim[17] = 115'h17ac0c99c04173cbb7507007ba842;
    stim[18] = 115'h512aa5536f0d2f94a1ba21c3a51df;
    stim[19] = 115'h5485389d13e9fe01d9816c931db1d;
    stim[20] = 115'h51872245ff310ce7ddb7509809277;
    stim[21] = 115'h589cd965e848256038518fc105364;
    stim[22] = 115'h65e13f203d1263221043251a1a2b8;
    stim[23] = 115'h793fc01271a514cd5c90fe8f61136;
    stim[24] = 115'h4ce11496b724a26e893645176a240;
    stim[25] = 115'h54a56a408fa8959d72f336f0c6f77;
    stim[26] = 115'h7e04c34ee03911e1f5245f66c8978;
    stim[27] = 115'h6687a48251a5104aae5cc0ec41137;
    stim[28] = 115'h788809949552ea7c435e382680d8b;
    stim[29] = 115'h48f21540b68876793b002cced9756;
    stim[30] = 115'h60a9a7c24c2c7fc6d8cdcfdeee2c2;
    stim[31] = 115'h56ed6ab5b4294538b4a5ade9f9564;
    stim[32] = 115'h5654edbe34e50250a74174cdfedd2;
    stim[33] = 115'h4c25f98a1fd6910560894a966a9e6;
    stim[34] = 115'h74208d8aafe65eb17e967a7b1dea1;
    stim[35] = 115'h6c778b587b895023b707fd285fe49;
    stim[36] = 115'h7f3739adfedcbb4289fc9d7fdfa2d;
    stim[37] = 115'h5b68dbbe3c38b35a814000f0eb3e3;
    stim[38] = 115'h5d979425d678790661dfddabdde25;
    stim[39] = 115'h78397cccb43f63847ff5b10bf6002;
    stim[40] = 115'h645079bf29b96acf6a523cfd45bfd;
    stim[41] = 115'h7b534486feb634841b5b2cc8ed177;
    stim[42] = 115'h7a5eb1fe0b206c005205d5094804b;
    stim[43] = 115'h6fd145f7501e01b98e867a02096ac;
    stim[44] = 115'h479f0206d9e1ddec73c0116646158;
    stim[45] = 115'h64ed493f7f93272c05497268da0c6;
    stim[46] = 115'h5b9029dccbd8e62d75023c544db05;
    stim[47] = 115'h4d378538ecbf9788bae03204e8e0b;
    stim[48] = 115'h4caf95817559ff336cccfc6865f7e;
    stim[49] = 115'h4713c6a2abebc5f1c644659c76ba0;
    stim[50] = 115'h7dcc095d30237f8f952d6bef26a2a;
    stim[51] = 115'h0cafed213722370d0224d7cfdae0f;
    stim[52] = 115'h41ed1ded07da665a97dd87712fbe5;
    stim[53] = 115'h739e81beceb25d9fb86ef23c18869;
    stim[54] = 115'h6a469822040360def4642aab4498a;
    stim[55] = 115'h41b0aec694b38609822c023f736ca;
    stim[56] = 115'h400d14127f3873a9617cda5694287;
    stim[57] = 115'h7c67be5789e95cbfbf8c9a50e8191;
    stim[58] = 115'h6a95de11c1762d002d55a83726eec;
    stim[59] = 115'h6b744ae1ca0cbdc2afb4751720143;
    stim[60] = 115'h60c995aceb7dd387775c2a04e1c59;
    stim[61] = 115'h5a7689831d24a1e433ead492bb2c6;
    stim[62] = 115'h46d82778700c42c2bbb5dbf1e750c;
    stim[63] = 115'h62c716de7e51e105a075d1f62d1dd;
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
      expv[0] = 45'h17fc00000868;
      expv[1] = 45'h07fc00000078;
      expv[2] = 45'h17fc00000866;
      expv[3] = 45'h17a1fa2970f6;
      expv[4] = 45'h17fc00000058;
      expv[5] = 45'h1fb2be1330e6;
      expv[6] = 45'h17fc00000878;
      expv[7] = 45'h17fc00000078;
      expv[8] = 45'h17fc0000086e;
      expv[9] = 45'h07fc0000005e;
      expv[10] = 45'h17fc0000086e;
      expv[11] = 45'h07fc0000084e;
      expv[12] = 45'h07fc00000846;
      expv[13] = 45'h17fc0000087e;
      expv[14] = 45'h07fc00000070;
      expv[15] = 45'h07fc00000858;
      expv[16] = 45'h17fc00000870;
      expv[17] = 45'h17fc00000860;
      expv[18] = 45'h17fc0000006e;
      expv[19] = 45'h07fc0000084e;
      expv[20] = 45'h17fc00000078;
      expv[21] = 45'h07fc00000070;
      expv[22] = 45'h07fc0000005e;
      expv[23] = 45'h17fc00000058;
      expv[24] = 45'h07fc00000060;
      expv[25] = 45'h17fc00000078;
      expv[26] = 45'h07fc0000087e;
      expv[27] = 45'h17fc00000058;
      expv[28] = 45'h17fc00000846;
      expv[29] = 45'h17fc00000868;
      expv[30] = 45'h17fc00000060;
      expv[31] = 45'h07fc00000870;
      expv[32] = 45'h17fc00000868;
      expv[33] = 45'h17fc00000870;
      expv[34] = 45'h07fc00000850;
      expv[35] = 45'h07fc00000866;
      expv[36] = 45'h07fc00000856;
      expv[37] = 45'h17fc00000070;
      expv[38] = 45'h07fc00000850;
      expv[39] = 45'h17fc00000040;
      expv[40] = 45'h07fc0000087e;
      expv[41] = 45'h17fc00000078;
      expv[42] = 45'h17fc00000066;
      expv[43] = 45'h07fc00000856;
      expv[44] = 45'h07fc0000006e;
      expv[45] = 45'h17fc00000060;
      expv[46] = 45'h07fc00000840;
      expv[47] = 45'h17fc00000846;
      expv[48] = 45'h17fc0000007e;
      expv[49] = 45'h07fc00000850;
      expv[50] = 45'h17fc00000856;
      expv[51] = 45'h17fc00000846;
      expv[52] = 45'h07fc00000870;
      expv[53] = 45'h07fc00000876;
      expv[54] = 45'h17fc00000846;
      expv[55] = 45'h17fc00000866;
      expv[56] = 45'h17fc00000040;
      expv[57] = 45'h07fc00000048;
      expv[58] = 45'h07fc00000876;
      expv[59] = 45'h17fc00000060;
      expv[60] = 45'h07fc0000086e;
      expv[61] = 45'h17492878d0e0;
      expv[62] = 45'h07fc00000846;
      expv[63] = 45'h07fc0000006e;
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
