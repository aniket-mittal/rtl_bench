// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 43;
  localparam OW = 32;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  aes dut (
    .clk(clk),
    .reset_n(in_vec[42:42]),
    .cs(in_vec[41:41]),
    .we(in_vec[40:40]),
    .address(in_vec[39:32]),
    .write_data(in_vec[31:0]),
    .read_data(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 43'h017146b8c2b;
    stim[1] = 43'h365fc431bbf;
    stim[2] = 43'h6d746da9ec6;
    stim[3] = 43'h430ef782249;
    stim[4] = 43'h6d2300dddd2;
    stim[5] = 43'h441c009ba4e;
    stim[6] = 43'h629d2a52f78;
    stim[7] = 43'h64da194c8db;
    stim[8] = 43'h4e708df4c85;
    stim[9] = 43'h47961fc3220;
    stim[10] = 43'h7252cdb797d;
    stim[11] = 43'h50c6059aab3;
    stim[12] = 43'h6e614c6d9dc;
    stim[13] = 43'h553150d458a;
    stim[14] = 43'h4b838736ba8;
    stim[15] = 43'h5138fce0b3c;
    stim[16] = 43'h6240847ca25;
    stim[17] = 43'h5cabc1f8063;
    stim[18] = 43'h44e78391548;
    stim[19] = 43'h660eb684f99;
    stim[20] = 43'h6ae1ea34e87;
    stim[21] = 43'h6d530e8a99d;
    stim[22] = 43'h6069a79f73f;
    stim[23] = 43'h4604f44c6e4;
    stim[24] = 43'h50f1d1cb77c;
    stim[25] = 43'h690e70bd408;
    stim[26] = 43'h7a14f420393;
    stim[27] = 43'h63eadef3337;
    stim[28] = 43'h71d3bd6ff13;
    stim[29] = 43'h5eb202a6ff7;
    stim[30] = 43'h6eb334e62c9;
    stim[31] = 43'h40d1e3ca2ad;
    stim[32] = 43'h5bea25c58eb;
    stim[33] = 43'h55cbc27234e;
    stim[34] = 43'h5a629f3dc31;
    stim[35] = 43'h473ec9b1a5f;
    stim[36] = 43'h4f878f74b78;
    stim[37] = 43'h41d96fa7053;
    stim[38] = 43'h6b1603ff8d4;
    stim[39] = 43'h698e459f241;
    stim[40] = 43'h7d60c772fec;
    stim[41] = 43'h4fc53abd0f1;
    stim[42] = 43'h71d63196150;
    stim[43] = 43'h5276648897c;
    stim[44] = 43'h7e2e3a207f2;
    stim[45] = 43'h51b8e0fe0c8;
    stim[46] = 43'h65d386f5a0b;
    stim[47] = 43'h7a3d95bb2a5;
    stim[48] = 43'h58bee846af6;
    stim[49] = 43'h54075dd8b95;
    stim[50] = 43'h4f03ab6e061;
    stim[51] = 43'h5bca4883e62;
    stim[52] = 43'h77c4b7532c0;
    stim[53] = 43'h49d6844bea0;
    stim[54] = 43'h58f96d5410b;
    stim[55] = 43'h61f3fb11ac6;
    stim[56] = 43'h499aa5fdab4;
    stim[57] = 43'h51636c27a0f;
    stim[58] = 43'h4c1aacbb94b;
    stim[59] = 43'h22f5c430359;
    stim[60] = 43'h57404724344;
    stim[61] = 43'h693f1495cf1;
    stim[62] = 43'h634657d9cbc;
    stim[63] = 43'h6eb77493550;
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
      expv[0] = 32'h00000000;
      expv[1] = 32'h00000000;
      expv[2] = 32'h00000000;
      expv[3] = 32'h00000000;
      expv[4] = 32'h00000000;
      expv[5] = 32'h00000000;
      expv[6] = 32'h00000000;
      expv[7] = 32'h00000000;
      expv[8] = 32'h00000000;
      expv[9] = 32'h00000000;
      expv[10] = 32'h00000000;
      expv[11] = 32'h00000000;
      expv[12] = 32'h00000000;
      expv[13] = 32'h00000000;
      expv[14] = 32'h00000000;
      expv[15] = 32'h00000000;
      expv[16] = 32'h00000000;
      expv[17] = 32'h00000000;
      expv[18] = 32'h00000000;
      expv[19] = 32'h00000000;
      expv[20] = 32'h00000000;
      expv[21] = 32'h00000000;
      expv[22] = 32'h00000000;
      expv[23] = 32'h00000000;
      expv[24] = 32'h00000000;
      expv[25] = 32'h00000000;
      expv[26] = 32'h00000000;
      expv[27] = 32'h00000000;
      expv[28] = 32'h00000000;
      expv[29] = 32'h00000000;
      expv[30] = 32'h00000000;
      expv[31] = 32'h00000000;
      expv[32] = 32'h00000000;
      expv[33] = 32'h00000000;
      expv[34] = 32'h00000000;
      expv[35] = 32'h00000000;
      expv[36] = 32'h00000000;
      expv[37] = 32'h00000000;
      expv[38] = 32'h00000000;
      expv[39] = 32'h00000000;
      expv[40] = 32'h00000000;
      expv[41] = 32'h00000000;
      expv[42] = 32'h00000000;
      expv[43] = 32'h00000000;
      expv[44] = 32'h00000000;
      expv[45] = 32'h00000000;
      expv[46] = 32'h00000000;
      expv[47] = 32'h00000000;
      expv[48] = 32'h00000000;
      expv[49] = 32'h00000000;
      expv[50] = 32'h00000000;
      expv[51] = 32'h00000000;
      expv[52] = 32'h00000000;
      expv[53] = 32'h00000000;
      expv[54] = 32'h00000000;
      expv[55] = 32'h00000000;
      expv[56] = 32'h00000000;
      expv[57] = 32'h00000000;
      expv[58] = 32'h00000000;
      expv[59] = 32'h00000000;
      expv[60] = 32'h00000000;
      expv[61] = 32'h00000000;
      expv[62] = 32'h00000000;
      expv[63] = 32'h00000000;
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
