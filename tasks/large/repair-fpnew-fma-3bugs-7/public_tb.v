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
    stim[0] = 115'h39982d6ed26c0fe2e4073d6277c34;
    stim[1] = 115'h165bbd05505c1b6fe01f0641d4a4f;
    stim[2] = 115'h7dbb4434f6d55fb225d50d22201ae;
    stim[3] = 115'h6f884c56ee5df8f15d1509b91b421;
    stim[4] = 115'h79479f773218c09bdc061cabef2ed;
    stim[5] = 115'h4ad54e93c33942805eeb0feec32d2;
    stim[6] = 115'h668445251747e40b6b03c9196d03a;
    stim[7] = 115'h62308e7ef32da031c22f188d7efae;
    stim[8] = 115'h40c24d8459119d20b0a1fed29e0c4;
    stim[9] = 115'h68602a3e969a717ce43ad6947fb91;
    stim[10] = 115'h6ef4ac2b0613daa4f925e5aa97a14;
    stim[11] = 115'h542691f1c3d1b3fb27151563f6022;
    stim[12] = 115'h5294ee8dccdab3340f0ff19356373;
    stim[13] = 115'h49c9dff7de48a1e9061d48f30b3d6;
    stim[14] = 115'h6e4924f05f4b31ff3652783a4c31c;
    stim[15] = 115'h689c7da1aadaa9195628f6f4d2dca;
    stim[16] = 115'h5a79d1b4d20eee7816962d0399178;
    stim[17] = 115'h78df49799b139e58f7b44a0701967;
    stim[18] = 115'h6efbd7093f53429df314e9817f2c3;
    stim[19] = 115'h5eba4794c9d0e02a44b030cb3b991;
    stim[20] = 115'h44130b8784c36c5020ff1b53dc7e6;
    stim[21] = 115'h480f299a9ef7f776dabe9cab3c448;
    stim[22] = 115'h49e7ebda04237d5e3c5009f9ebb10;
    stim[23] = 115'h7133cf8d3e0a5246660d73b55bd3a;
    stim[24] = 115'h67bd8c2b99a91bfc92ea557ba48e1;
    stim[25] = 115'h5e097055176c13337a90b9be3304e;
    stim[26] = 115'h43ec5a7d7268e8b6eff28042d4636;
    stim[27] = 115'h46336f62e7afadbea5dc43040051c;
    stim[28] = 115'h4f4761a18b5446aa8fde9541a5983;
    stim[29] = 115'h6d2db43a7e64518fe34dd009e133f;
    stim[30] = 115'h688b11f143d567f952f6e3a520d6e;
    stim[31] = 115'h55eef6b173b596dff04403eaad48b;
    stim[32] = 115'h7f4dfd6882c35c2628d1b2ab2bf8f;
    stim[33] = 115'h69f8a9f0533b20f86ec6e3a490c3b;
    stim[34] = 115'h655a2ada7a8618e8f2e8f7d7847ca;
    stim[35] = 115'h4ce4bd308de5d93b98441250074aa;
    stim[36] = 115'h4c03bce89032a734d82e3390225df;
    stim[37] = 115'h449ee16fabf15076abbeb5268c5ec;
    stim[38] = 115'h4eabe839efadf151a8fb29fed8d44;
    stim[39] = 115'h47a33d85ea2eade16516665f49b8b;
    stim[40] = 115'h411d642aeb1ada646a706b322532a;
    stim[41] = 115'h522cadc2be20d0f265717550a4983;
    stim[42] = 115'h4b58c1d003f3750becd6436743376;
    stim[43] = 115'h7579902073a0632b79933d662af99;
    stim[44] = 115'h4726dde63bea703ef745c9838387a;
    stim[45] = 115'h4ee54ffb4674cc321c40c4e160191;
    stim[46] = 115'h428774a8954839523f183d2d1dc2f;
    stim[47] = 115'h6f1b2c8926a2d890e6e10a9b2c23b;
    stim[48] = 115'h6c4543e0843d5ec1074786da6d3e1;
    stim[49] = 115'h706edbc6b40fe396f32fd848d2240;
    stim[50] = 115'h60133196ab1d5ec073423e40d0592;
    stim[51] = 115'h6955ad26ad1f5a2a9f1895288546a;
    stim[52] = 115'h5363a1231428007f949a0e576e5ef;
    stim[53] = 115'h5f78c20940ae3ced1ae7df1dbd05b;
    stim[54] = 115'h4565310eb45265caf0fc222a7072b;
    stim[55] = 115'h43f189e3aa8c0ad04eec87c826b31;
    stim[56] = 115'h434a257d71c4a29a3dcc6a8b6616b;
    stim[57] = 115'h6af9d397fd253211233d8024a7992;
    stim[58] = 115'h58f7e4651798c5575727ca86187e4;
    stim[59] = 115'h58ee4e7721b38012c8b1026429e30;
    stim[60] = 115'h67b11824d9b8cf34b7253d6bbe88f;
    stim[61] = 115'h5a437df7991df3f89a1cca886a439;
    stim[62] = 115'h5e51d09ea9697e7e2af782bc2da1e;
    stim[63] = 115'h7540629d2711668880205265739d0;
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
      expv[0] = 45'h07fc00000858;
      expv[1] = 45'h17fc00000866;
      expv[2] = 45'h17fc00000056;
      expv[3] = 45'h07fc00000850;
      expv[4] = 45'h07fc00000076;
      expv[5] = 45'h17fc00000068;
      expv[6] = 45'h17fc0000005e;
      expv[7] = 45'h1ccb680c70d6;
      expv[8] = 45'h07fc00000060;
      expv[9] = 45'h07fc00000848;
      expv[10] = 45'h07fc00000848;
      expv[11] = 45'h17fc00000050;
      expv[12] = 45'h17fc00000078;
      expv[13] = 45'h17fc00000068;
      expv[14] = 45'h07fc0000004e;
      expv[15] = 45'h17fc00000866;
      expv[16] = 45'h07fc0000007e;
      expv[17] = 45'h17fc00000870;
      expv[18] = 45'h1fd4d0a770e0;
      expv[19] = 45'h07fc00000848;
      expv[20] = 45'h17fc00000870;
      expv[21] = 45'h07fc00000866;
      expv[22] = 45'h07fc00000848;
      expv[23] = 45'h17fc0000085e;
      expv[24] = 45'h07fc00000870;
      expv[25] = 45'h17fc00000066;
      expv[26] = 45'h17fc00000858;
      expv[27] = 45'h07fc0000084e;
      expv[28] = 45'h17fc00000840;
      expv[29] = 45'h17fc0000005e;
      expv[30] = 45'h17fc00000876;
      expv[31] = 45'h17fc00000846;
      expv[32] = 45'h17fc00000046;
      expv[33] = 45'h17fc0000085e;
      expv[34] = 45'h17fc00000866;
      expv[35] = 45'h17fc00000856;
      expv[36] = 45'h17fc0000086e;
      expv[37] = 45'h07fc00000876;
      expv[38] = 45'h07fc00000860;
      expv[39] = 45'h17fc00000846;
      expv[40] = 45'h17fc00000056;
      expv[41] = 45'h17fc00000840;
      expv[42] = 45'h17fc00000078;
      expv[43] = 45'h07fc0000004e;
      expv[44] = 45'h17fc0000087e;
      expv[45] = 45'h07fc00000048;
      expv[46] = 45'h17fc00000856;
      expv[47] = 45'h17fc0000005e;
      expv[48] = 45'h07fc00000070;
      expv[49] = 45'h07fc00000060;
      expv[50] = 45'h17fc00000848;
      expv[51] = 45'h17fc00000876;
      expv[52] = 45'h17fc00000876;
      expv[53] = 45'h17de308250ee;
      expv[54] = 45'h17fc00000856;
      expv[55] = 45'h07fc00000858;
      expv[56] = 45'h17fc00000076;
      expv[57] = 45'h17fc00000848;
      expv[58] = 45'h07fc00000870;
      expv[59] = 45'h07fc00000858;
      expv[60] = 45'h17fc00000846;
      expv[61] = 45'h07fc0000085e;
      expv[62] = 45'h17fc0000084e;
      expv[63] = 45'h07fc00000868;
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
