// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 38;
  localparam OW = 36;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_fifo dut (
    .clk_i(clk),
    .rst_ni(in_vec[37:37]),
    .flush_i(in_vec[36:36]),
    .flush_but_first_i(in_vec[35:35]),
    .testmode_i(in_vec[34:34]),
    .data_i(in_vec[33:2]),
    .push_i(in_vec[1:1]),
    .pop_i(in_vec[0:0]),
    .full_o(out_vec[35:35]),
    .empty_o(out_vec[34:34]),
    .cnt_o(out_vec[33:32]),
    .data_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 38'h0391530509;
    stim[1] = 38'h10bdab72c8;
    stim[2] = 38'h2da147fffe;
    stim[3] = 38'h36349685b0;
    stim[4] = 38'h2c34462e9a;
    stim[5] = 38'h2abe850bf6;
    stim[6] = 38'h250695e8ac;
    stim[7] = 38'h01de8cf94c;
    stim[8] = 38'h215569b6ad;
    stim[9] = 38'h3492105440;
    stim[10] = 38'h3e3782728b;
    stim[11] = 38'h36f5d4f35d;
    stim[12] = 38'h3fa8be9325;
    stim[13] = 38'h202e8c107b;
    stim[14] = 38'h2af429bcf6;
    stim[15] = 38'h226a9c19d7;
    stim[16] = 38'h3c5c19bb1c;
    stim[17] = 38'h38af50c898;
    stim[18] = 38'h29e91b6cc9;
    stim[19] = 38'h34d5872697;
    stim[20] = 38'h30802451d0;
    stim[21] = 38'h3739154aa5;
    stim[22] = 38'h32bcc94eec;
    stim[23] = 38'h3a141cfc86;
    stim[24] = 38'h3e60c81753;
    stim[25] = 38'h2bb0cd93e8;
    stim[26] = 38'h1e811174d6;
    stim[27] = 38'h3b3ba9990b;
    stim[28] = 38'h3f40f34b98;
    stim[29] = 38'h33efa8f1b0;
    stim[30] = 38'h36f432334a;
    stim[31] = 38'h29d8100704;
    stim[32] = 38'h32e6bce182;
    stim[33] = 38'h31f0fbfb81;
    stim[34] = 38'h264bf7f4c7;
    stim[35] = 38'h25d1f166db;
    stim[36] = 38'h2c816b5665;
    stim[37] = 38'h2c1b5c83d6;
    stim[38] = 38'h2d973b29c0;
    stim[39] = 38'h35385c0eca;
    stim[40] = 38'h3e84144a48;
    stim[41] = 38'h36a67ad574;
    stim[42] = 38'h2f8c0edafa;
    stim[43] = 38'h25bdc8e92e;
    stim[44] = 38'h37591c6d12;
    stim[45] = 38'h2c8c40f7cb;
    stim[46] = 38'h396211fc9f;
    stim[47] = 38'h26122647b8;
    stim[48] = 38'h22ac7d5f40;
    stim[49] = 38'h3c2bd1272f;
    stim[50] = 38'h08fa925b36;
    stim[51] = 38'h21deeb251c;
    stim[52] = 38'h201f4cfab3;
    stim[53] = 38'h35ed00e02b;
    stim[54] = 38'h34192f5086;
    stim[55] = 38'h256c79c9be;
    stim[56] = 38'h2d7237c0af;
    stim[57] = 38'h1fbde5250c;
    stim[58] = 38'h2781852854;
    stim[59] = 38'h342572900c;
    stim[60] = 38'h3c60d2909e;
    stim[61] = 38'h32364e85fc;
    stim[62] = 38'h21b691dc31;
    stim[63] = 38'h3e2a6751be;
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
      expv[0] = 36'h400000000;
      expv[1] = 36'h400000000;
      expv[2] = 36'h400000000;
      expv[3] = 36'h46851ffff;
      expv[4] = 36'h46851ffff;
      expv[5] = 36'h40d118ba6;
      expv[6] = 36'h4afa142fd;
      expv[7] = 36'h400000000;
      expv[8] = 36'h400000000;
      expv[9] = 36'h400000000;
      expv[10] = 36'h400000000;
      expv[11] = 36'h48de09ca2;
      expv[12] = 36'h48de09ca2;
      expv[13] = 36'h48de09ca2;
      expv[14] = 36'h10ba3041e;
      expv[15] = 36'h10ba3041e;
      expv[16] = 36'h19aa70675;
      expv[17] = 36'h40ba3041e;
      expv[18] = 36'h40ba3041e;
      expv[19] = 36'h40ba3041e;
      expv[20] = 36'h43561c9a5;
      expv[21] = 36'h43561c9a5;
      expv[22] = 36'h43561c9a5;
      expv[23] = 36'h43561c9a5;
      expv[24] = 36'h485073f21;
      expv[25] = 36'h4983205d4;
      expv[26] = 36'h400000000;
      expv[27] = 36'h400000000;
      expv[28] = 36'h4ceea6642;
      expv[29] = 36'h4ceea6642;
      expv[30] = 36'h4ceea6642;
      expv[31] = 36'h4bd0c8cd2;
      expv[32] = 36'h4bd0c8cd2;
      expv[33] = 36'h4b9af3860;
      expv[34] = 36'h4b9af3860;
      expv[35] = 36'h192fdfd31;
      expv[36] = 36'h1747c59b6;
      expv[37] = 36'h1747c59b6;
      expv[38] = 36'h1747c59b6;
      expv[39] = 36'h1747c59b6;
      expv[40] = 36'h44e1703b2;
      expv[41] = 36'h44e1703b2;
      expv[42] = 36'h44e1703b2;
      expv[43] = 36'h4e303b6be;
      expv[44] = 36'h16f723a4b;
      expv[45] = 36'h46f723a4b;
      expv[46] = 36'h423103df2;
      expv[47] = 36'h458847f27;
      expv[48] = 36'h458847f27;
      expv[49] = 36'h458847f27;
      expv[50] = 36'h400000000;
      expv[51] = 36'h400000000;
      expv[52] = 36'h400000000;
      expv[53] = 36'h107d33eac;
      expv[54] = 36'h407d33eac;
      expv[55] = 36'h4064bd421;
      expv[56] = 36'h15b1e726f;
      expv[57] = 36'h400000000;
      expv[58] = 36'h400000000;
      expv[59] = 36'h400000000;
      expv[60] = 36'h400000000;
      expv[61] = 36'h41834a427;
      expv[62] = 36'h41834a427;
      expv[63] = 36'h41834a427;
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
