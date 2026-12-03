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
    stim[0] = 115'h1f1f47ee5f31e49019d4e2959f55d;
    stim[1] = 115'h18f5dbbbee4bed80612767150d55d;
    stim[2] = 115'h7637fa8b8d62f744978663f4e845d;
    stim[3] = 115'h7ee5859af1d2cdb15d9b5b6b9c066;
    stim[4] = 115'h401b763c11a076c7ceef354d1138e;
    stim[5] = 115'h497e58d32507b3cc5d4d67050c46c;
    stim[6] = 115'h028ba0fb89b9ca7dc19bb0a37e0b3;
    stim[7] = 115'h40ff3145f47d348c188bfccf18d38;
    stim[8] = 115'h72912e78b16828cb8355f16b95518;
    stim[9] = 115'h6f6b63b01cd1caa1a846be9da331f;
    stim[10] = 115'h5acc885b50fd767b3f5d97b68b67d;
    stim[11] = 115'h40aa5391c27482d56236315ea2977;
    stim[12] = 115'h407eb5793cfecb20cdee250d89527;
    stim[13] = 115'h785d00401cb8129300dbbf04abd81;
    stim[14] = 115'h4565152ae1ed3ffc411f0cc81be68;
    stim[15] = 115'h79ba8162afe55a22bb6e5628f2df7;
    stim[16] = 115'h5739ef02360121f60d731800ec1bb;
    stim[17] = 115'h7d4fbdb6d6037e16302595202ee60;
    stim[18] = 115'h79bfc3ef5636651ff177f3a8ee7c2;
    stim[19] = 115'h7a4b5bb437b6980ddac324d5aee5e;
    stim[20] = 115'h79cd9a838b508a6b6ff1d1899ad18;
    stim[21] = 115'h7d7a5f94722565dcc24c767cd0cec;
    stim[22] = 115'h4d256a1230e8f969c4ceb2ce704c2;
    stim[23] = 115'h7cce431a9c95b711264a3481c4ab7;
    stim[24] = 115'h788985855f35791362b073ba58329;
    stim[25] = 115'h420c6ac15448fd5e3eb4311dfe3d6;
    stim[26] = 115'h7707150ec25e7741ef35f2cd1b3f9;
    stim[27] = 115'h653aa5a6e0f50d93e962281d8f46e;
    stim[28] = 115'h46743a44676f14f0f5501c72309ed;
    stim[29] = 115'h534d4132ce2582da117bb9871b654;
    stim[30] = 115'h49eef767f2529bad71f2e9290e583;
    stim[31] = 115'h7a8f524c5cd6d95216018728e4f09;
    stim[32] = 115'h6c46c7874d7f5a7a3bf7a05c3b5f7;
    stim[33] = 115'h4fb996207c86ad9e04ce142fa4d73;
    stim[34] = 115'h4dc4f09ff982baa8886dd52005d04;
    stim[35] = 115'h4abddf7e255b4afb4f4d01d863ec4;
    stim[36] = 115'h4992f898535e03423dd68b9bbddc8;
    stim[37] = 115'h7a2f6872119bd6bf66e87e46e1f60;
    stim[38] = 115'h553a4ecb5bff380223b7eb79cb420;
    stim[39] = 115'h69edeac6ad0f441a28474cc8c0d56;
    stim[40] = 115'h627e34b6438747a5d05839d4e7b6e;
    stim[41] = 115'h494af41e54c52de487c6b47a5ebfa;
    stim[42] = 115'h5b127e32574a28619562b6ec2329d;
    stim[43] = 115'h4dd573b52914e86888736b9fc66f7;
    stim[44] = 115'h6be76b98f4f50a472f92c714878a7;
    stim[45] = 115'h686d9df8379e4e423c724c0cda300;
    stim[46] = 115'h62fe4955a834991d2f593d8ac554a;
    stim[47] = 115'h6207cf973fc2f190c41184725e943;
    stim[48] = 115'h482048fd375b6752bf4e03fbb6c08;
    stim[49] = 115'h753be22fed27a2d287288db353bbb;
    stim[50] = 115'h7177f1cf9090b68e8fe944b0823ee;
    stim[51] = 115'h5f0995c7de1fc94629ab59fd734ac;
    stim[52] = 115'h455554b34ba3375ceb1b00ede74e2;
    stim[53] = 115'h68bac75ae95389ad00ff5b76897e6;
    stim[54] = 115'h7a8a94e2ccd257fecb4735b179b7b;
    stim[55] = 115'h562ebd1bef6c0f1fc45008a0cdc5a;
    stim[56] = 115'h59543022555aed2967fcc04499f69;
    stim[57] = 115'h5efbd66f33454512f4e2993e52dd8;
    stim[58] = 115'h75c970f3d11aa271f2eddc7a4938e;
    stim[59] = 115'h77f61795bd1beb48cf6a39cfdeeaa;
    stim[60] = 115'h57b4ce4cdcd30eb2471eb8e9e912a;
    stim[61] = 115'h70e9845566996203f6683f1a443b3;
    stim[62] = 115'h7b9b4f77fe59dea99f7293a6b28a3;
    stim[63] = 115'h623d60254f8d65fedc935a619c448;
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
      expv[0] = 45'h07fc0000086e;
      expv[1] = 45'h07fc0000086e;
      expv[2] = 45'h07fc0000086e;
      expv[3] = 45'h17fc00000070;
      expv[4] = 45'h17fc00000046;
      expv[5] = 45'h07fc00000876;
      expv[6] = 45'h18a2e83ee0d8;
      expv[7] = 45'h07fc0000085e;
      expv[8] = 45'h07fc0000084e;
      expv[9] = 45'h17fc0000004e;
      expv[10] = 45'h07fc0000087e;
      expv[11] = 45'h17fc00000878;
      expv[12] = 45'h17fc00000850;
      expv[13] = 45'h07fc00000840;
      expv[14] = 45'h07fc00000876;
      expv[15] = 45'h17fc00000878;
      expv[16] = 45'h17fc0000005e;
      expv[17] = 45'h07fc00000870;
      expv[18] = 45'h17fc00000860;
      expv[19] = 45'h17fc0000086e;
      expv[20] = 45'h07fc0000084e;
      expv[21] = 45'h07fc00000876;
      expv[22] = 45'h17fc00000860;
      expv[23] = 45'h17fc00000858;
      expv[24] = 45'h0c821edfe0d6;
      expv[25] = 45'h1ff8000002e8;
      expv[26] = 45'h086d29ef50fe;
      expv[27] = 45'h17fc00000876;
      expv[28] = 45'h07fc00000876;
      expv[29] = 45'h07fc00000868;
      expv[30] = 45'h17fc00000840;
      expv[31] = 45'h07fc00000046;
      expv[32] = 45'h17fc00000878;
      expv[33] = 45'h17fc00000878;
      expv[34] = 45'h07fc00000840;
      expv[35] = 45'h07fc00000860;
      expv[36] = 45'h07fc00000866;
      expv[37] = 45'h07fc00000070;
      expv[38] = 45'h07fc00000850;
      expv[39] = 45'h17fc00000868;
      expv[40] = 45'h17fc00000876;
      expv[41] = 45'h17fc0000087e;
      expv[42] = 45'h07fc0000004e;
      expv[43] = 45'h17fc00000878;
      expv[44] = 45'h17fc00000850;
      expv[45] = 45'h07f7fffff2c0;
      expv[46] = 45'h17fc00000866;
      expv[47] = 45'h17fc00000860;
      expv[48] = 45'h07fc00000846;
      expv[49] = 45'h17fc0000085e;
      expv[50] = 45'h17fc00000076;
      expv[51] = 45'h07fc00000856;
      expv[52] = 45'h17fc00000870;
      expv[53] = 45'h17fc00000870;
      expv[54] = 45'h17fc0000087e;
      expv[55] = 45'h17fc0000086e;
      expv[56] = 45'h07fc00000076;
      expv[57] = 45'h07fc0000086e;
      expv[58] = 45'h17fc00000046;
      expv[59] = 45'h17fc00000856;
      expv[60] = 45'h17fc00000056;
      expv[61] = 45'h17fc00000058;
      expv[62] = 45'h17fc00000850;
      expv[63] = 45'h07fc00000866;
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
