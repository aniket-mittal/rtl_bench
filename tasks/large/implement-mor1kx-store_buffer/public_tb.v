// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 104;
  localparam OW = 103;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_store_buffer dut (
    .clk(clk),
    .rst(in_vec[103:103]),
    .pc_i(in_vec[102:71]),
    .adr_i(in_vec[70:39]),
    .dat_i(in_vec[38:7]),
    .bsel_i(in_vec[6:3]),
    .atomic_i(in_vec[2:2]),
    .write_i(in_vec[1:1]),
    .read_i(in_vec[0:0]),
    .pc_o(out_vec[102:71]),
    .adr_o(out_vec[70:39]),
    .dat_o(out_vec[38:7]),
    .bsel_o(out_vec[6:3]),
    .atomic_o(out_vec[2:2]),
    .full_o(out_vec[1:1]),
    .empty_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 104'hc6822fd216e460036e65e803ec;
    stim[1] = 104'he4e832aafcf432d3399982232e;
    stim[2] = 104'h55f8d965eb81333152b497694d;
    stim[3] = 104'h28717084008df26aba4c39be1f;
    stim[4] = 104'h588606a9a4d4d728dac89303c1;
    stim[5] = 104'h4c4833afa522e04f027ad8961d;
    stim[6] = 104'h0f150033f9b60a49b909bbe562;
    stim[7] = 104'hd0dbddc7cfd58c42a2841d3abe;
    stim[8] = 104'h56def6e226780fad050b9ee5f6;
    stim[9] = 104'h349945ed5512387e0722b1b993;
    stim[10] = 104'h6dfc940c34f6acb25c9298af68;
    stim[11] = 104'h120ccccc53c367bf6ebe443c29;
    stim[12] = 104'h428f5f26ec22344a51a2e0c7e3;
    stim[13] = 104'h681bd17a84bf759ba219b0fbe2;
    stim[14] = 104'h1258107ba078a5f40b4c35407f;
    stim[15] = 104'h39fdf9b97b9fcd607766f50bc5;
    stim[16] = 104'h50a76deb5ffa95d49f667dcac3;
    stim[17] = 104'h67282fb406b6ad041f0537c400;
    stim[18] = 104'h4f3f441faaddee6b30126bbcdf;
    stim[19] = 104'h733145f561dd97371ed54388ee;
    stim[20] = 104'h340f52d308af3459766e6e44f9;
    stim[21] = 104'h3bb8afa6a748c7aa539a2c824b;
    stim[22] = 104'h72a56394cff4884ba86cce3223;
    stim[23] = 104'h345be6107404faefa19a061119;
    stim[24] = 104'h3a70592eb98c8d51252b2ea06e;
    stim[25] = 104'h482576d111c1ee96638ddf1629;
    stim[26] = 104'h2b634c711bc9321725cd3524c8;
    stim[27] = 104'h72b6fb7f685d471081b76ca22f;
    stim[28] = 104'h169befb3ff092832f25af14781;
    stim[29] = 104'h405be72cc11bd00880da528952;
    stim[30] = 104'h6a21ed756c4632f60efe412736;
    stim[31] = 104'h3a815eff9052036fff4c9ab1c2;
    stim[32] = 104'h71f27ea94a6cf46902db87d6e3;
    stim[33] = 104'h2ecd643692abaabdf3edd66cec;
    stim[34] = 104'h12b960951a1ddbeab4008a4bd7;
    stim[35] = 104'h3bbb158f314cdc1fb6ec7a1874;
    stim[36] = 104'h62c5f42ea575642111e8f28fee;
    stim[37] = 104'h38f632a169bc35e8db4f959650;
    stim[38] = 104'h1272a549898c94787fd619f7e4;
    stim[39] = 104'h6842fdffd76d07b75bfe0f7896;
    stim[40] = 104'h57ba673c324d5c28d8fa5043fb;
    stim[41] = 104'h20e5d5166a594a09976f2a9d1d;
    stim[42] = 104'h486c6311d1781573c8327635c7;
    stim[43] = 104'h06003b2cc9f17fddf853b17069;
    stim[44] = 104'h3c265c3232b6041d7b462c8677;
    stim[45] = 104'h5ade8e6f94c9faab6c7f7ad27e;
    stim[46] = 104'h79c69d6a21d0c70da6a245096a;
    stim[47] = 104'h24ae463219d5d81f9b674ede61;
    stim[48] = 104'h49c63a329a0409294b09a7e956;
    stim[49] = 104'h4dd45231d2ab3cb8979c22a282;
    stim[50] = 104'h40282549efb06f5326e47d5633;
    stim[51] = 104'h067ce8ef3e3b31e143d811aa71;
    stim[52] = 104'h5f9134e65da682dff0cb8b1820;
    stim[53] = 104'h653ce62f83c84b800d1fcdddfd;
    stim[54] = 104'h129d7ea6134dce6b857c16c204;
    stim[55] = 104'h2afb8474b0b6bb5f0095c8c36f;
    stim[56] = 104'h64d75cda14e224e586d90de0b0;
    stim[57] = 104'h171f3b10650ff9289fe3bb62a6;
    stim[58] = 104'h72d18b977c5b069a72f8f31320;
    stim[59] = 104'h0553bc96988a96241cf9b26d55;
    stim[60] = 104'h494babf1ed61d42c8b902b62ac;
    stim[61] = 104'h10e6729c784241c798bd4c92de;
    stim[62] = 104'h44f6895d8796d0bee210b215af;
    stim[63] = 104'h1a9fd0fe1a32e243a3335509df;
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
      expv[0] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[2] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[3] = 103'h64e832aafcf432d3399982232c;
      expv[4] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[5] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[6] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[7] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[8] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[9] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[10] = 103'h56def6e226780fad050b9ee5f4;
      expv[11] = 103'h56def6e226780fad050b9ee5f4;
      expv[12] = 103'h349945ed5512387e0722b1b991;
      expv[13] = 103'h428f5f26ec22344a51a2e0c7e1;
      expv[14] = 103'h428f5f26ec22344a51a2e0c7e0;
      expv[15] = 103'h681bd17a84bf759ba219b0fbe0;
      expv[16] = 103'h1258107ba078a5f40b4c35407d;
      expv[17] = 103'h50a76deb5ffa95d49f667dcac1;
      expv[18] = 103'h50a76deb5ffa95d49f667dcac1;
      expv[19] = 103'h4f3f441faaddee6b30126bbcdd;
      expv[20] = 103'h4f3f441faaddee6b30126bbcdc;
      expv[21] = 103'h733145f561dd97371ed54388ed;
      expv[22] = 103'h3bb8afa6a748c7aa539a2c8249;
      expv[23] = 103'h72a56394cff4884ba86cce3221;
      expv[24] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[25] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[26] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[27] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[28] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[29] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[30] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[31] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[32] = 103'hxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[33] = 103'h3a815eff9052036fff4c9ab1c0;
      expv[34] = 103'h3a815eff9052036fff4c9ab1c0;
      expv[35] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[36] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[37] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[38] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[39] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[40] = 103'h71f27ea94a6cf46902db87d6e0;
      expv[41] = 103'h12b960951a1ddbeab4008a4bd4;
      expv[42] = 103'h62c5f42ea575642111e8f28fec;
      expv[43] = 103'h6842fdffd76d07b75bfe0f7894;
      expv[44] = 103'h57ba673c324d5c28d8fa5043f8;
      expv[45] = 103'h486c6311d1781573c8327635c4;
      expv[46] = 103'h486c6311d1781573c8327635c4;
      expv[47] = 103'h486c6311d1781573c8327635c4;
      expv[48] = 103'h3c265c3232b6041d7b462c8674;
      expv[49] = 103'h3c265c3232b6041d7b462c8674;
      expv[50] = 103'h3c265c3232b6041d7b462c8674;
      expv[51] = 103'h5ade8e6f94c9faab6c7f7ad27c;
      expv[52] = 103'h79c69d6a21d0c70da6a2450968;
      expv[53] = 103'h79c69d6a21d0c70da6a2450968;
      expv[54] = 103'h49c63a329a0409294b09a7e954;
      expv[55] = 103'h49c63a329a0409294b09a7e954;
      expv[56] = 103'h4dd45231d2ab3cb8979c22a280;
      expv[57] = 103'h4dd45231d2ab3cb8979c22a280;
      expv[58] = 103'h4dd45231d2ab3cb8979c22a280;
      expv[59] = 103'h4dd45231d2ab3cb8979c22a280;
      expv[60] = 103'h40282549efb06f5326e47d5630;
      expv[61] = 103'h40282549efb06f5326e47d5630;
      expv[62] = 103'h40282549efb06f5326e47d5630;
      expv[63] = 103'h2afb8474b0b6bb5f0095c8c36c;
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
