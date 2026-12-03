// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 14;
  localparam OW = 12;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_fifo_599A2_361B4 dut (
    .clk_i(clk),
    .rst_ni(in_vec[13:13]),
    .clr_i(in_vec[12:12]),
    .flush_i(in_vec[11:11]),
    .data_i(in_vec[10:2]),
    .push_i(in_vec[1:1]),
    .pop_i(in_vec[0:0]),
    .full_o(out_vec[11:11]),
    .empty_o(out_vec[10:10]),
    .usage_o(out_vec[9:9]),
    .data_o(out_vec[8:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 14'h1985;
    stim[1] = 14'h0898;
    stim[2] = 14'h38a3;
    stim[3] = 14'h2628;
    stim[4] = 14'h2f15;
    stim[5] = 14'h0ff8;
    stim[6] = 14'h387b;
    stim[7] = 14'h3046;
    stim[8] = 14'h3182;
    stim[9] = 14'h3ecb;
    stim[10] = 14'h2744;
    stim[11] = 14'h3cbf;
    stim[12] = 14'h39c7;
    stim[13] = 14'h369e;
    stim[14] = 14'h2bac;
    stim[15] = 14'h355f;
    stim[16] = 14'h26fe;
    stim[17] = 14'h29df;
    stim[18] = 14'h399e;
    stim[19] = 14'h3e4b;
    stim[20] = 14'h2c49;
    stim[21] = 14'h20e0;
    stim[22] = 14'h2894;
    stim[23] = 14'h21a8;
    stim[24] = 14'h3558;
    stim[25] = 14'h2639;
    stim[26] = 14'h3e58;
    stim[27] = 14'h2432;
    stim[28] = 14'h28be;
    stim[29] = 14'h38d2;
    stim[30] = 14'h20cb;
    stim[31] = 14'h390b;
    stim[32] = 14'h3976;
    stim[33] = 14'h3d5e;
    stim[34] = 14'h3837;
    stim[35] = 14'h2b6b;
    stim[36] = 14'h2fa0;
    stim[37] = 14'h22a0;
    stim[38] = 14'h26d8;
    stim[39] = 14'h3ac3;
    stim[40] = 14'h3cd1;
    stim[41] = 14'h27c1;
    stim[42] = 14'h21ef;
    stim[43] = 14'h2cf9;
    stim[44] = 14'h3915;
    stim[45] = 14'h2419;
    stim[46] = 14'h298c;
    stim[47] = 14'h3209;
    stim[48] = 14'h2981;
    stim[49] = 14'h2b2e;
    stim[50] = 14'h2788;
    stim[51] = 14'h3fa9;
    stim[52] = 14'h0a6c;
    stim[53] = 14'h292b;
    stim[54] = 14'h3cff;
    stim[55] = 14'h3f08;
    stim[56] = 14'h365a;
    stim[57] = 14'h303b;
    stim[58] = 14'h2321;
    stim[59] = 14'h363d;
    stim[60] = 14'h2ad1;
    stim[61] = 14'h27d8;
    stim[62] = 14'h2bdd;
    stim[63] = 14'h3053;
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
      expv[0] = 12'h400;
      expv[1] = 12'h400;
      expv[2] = 12'h028;
      expv[3] = 12'h400;
      expv[4] = 12'h400;
      expv[5] = 12'h400;
      expv[6] = 12'h01e;
      expv[7] = 12'h011;
      expv[8] = 12'h060;
      expv[9] = 12'h1b2;
      expv[10] = 12'h400;
      expv[11] = 12'h12f;
      expv[12] = 12'h071;
      expv[13] = 12'h1a7;
      expv[14] = 12'h400;
      expv[15] = 12'h157;
      expv[16] = 12'h1bf;
      expv[17] = 12'hbbf;
      expv[18] = 12'h067;
      expv[19] = 12'h192;
      expv[20] = 12'h400;
      expv[21] = 12'h400;
      expv[22] = 12'h400;
      expv[23] = 12'h400;
      expv[24] = 12'h400;
      expv[25] = 12'h400;
      expv[26] = 12'h400;
      expv[27] = 12'h10c;
      expv[28] = 12'hb0c;
      expv[29] = 12'h034;
      expv[30] = 12'h032;
      expv[31] = 12'h042;
      expv[32] = 12'h05d;
      expv[33] = 12'h157;
      expv[34] = 12'h00d;
      expv[35] = 12'h0da;
      expv[36] = 12'h4da;
      expv[37] = 12'h4da;
      expv[38] = 12'h4da;
      expv[39] = 12'h0b0;
      expv[40] = 12'h400;
      expv[41] = 12'h400;
      expv[42] = 12'h07b;
      expv[43] = 12'h47b;
      expv[44] = 12'h47b;
      expv[45] = 12'h400;
      expv[46] = 12'h400;
      expv[47] = 12'h400;
      expv[48] = 12'h400;
      expv[49] = 12'h0cb;
      expv[50] = 12'h4cb;
      expv[51] = 12'h4cb;
      expv[52] = 12'h400;
      expv[53] = 12'h04a;
      expv[54] = 12'h13f;
      expv[55] = 12'h400;
      expv[56] = 12'h196;
      expv[57] = 12'h00e;
      expv[58] = 12'h400;
      expv[59] = 12'h400;
      expv[60] = 12'h400;
      expv[61] = 12'h400;
      expv[62] = 12'h400;
      expv[63] = 12'h014;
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
