// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 44;
  localparam OW = 32;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_simple_dpram_sclk dut (
    .clk(clk),
    .raddr(in_vec[43:39]),
    .re(in_vec[38:38]),
    .waddr(in_vec[37:33]),
    .we(in_vec[32:32]),
    .din(in_vec[31:0]),
    .dout(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 44'h3239a346175;
    stim[1] = 44'h9d40edf9511;
    stim[2] = 44'h8261877a045;
    stim[3] = 44'ha8a3bb8ebca;
    stim[4] = 44'hdbd18c9f2b8;
    stim[5] = 44'hc18709d3636;
    stim[6] = 44'h852ddf771f6;
    stim[7] = 44'hb07ab539fd6;
    stim[8] = 44'hec50107da41;
    stim[9] = 44'h913a5abc678;
    stim[10] = 44'hdb3c2ae6245;
    stim[11] = 44'hab4a9abd256;
    stim[12] = 44'h3069589d19f;
    stim[13] = 44'hc26f24494e2;
    stim[14] = 44'hff20e5ad5a3;
    stim[15] = 44'h1ad3d8fefa3;
    stim[16] = 44'h731a7f532d2;
    stim[17] = 44'hd8f178f92b1;
    stim[18] = 44'h0e33e94c605;
    stim[19] = 44'h21e25db2444;
    stim[20] = 44'hd68a69dfc24;
    stim[21] = 44'hee1caca2622;
    stim[22] = 44'h73704d510fd;
    stim[23] = 44'h976b3b60711;
    stim[24] = 44'ha22e1720484;
    stim[25] = 44'h8c83b40b47b;
    stim[26] = 44'ha42c68169aa;
    stim[27] = 44'h4b15b9bead0;
    stim[28] = 44'hde4d0fdf4c2;
    stim[29] = 44'h4bff54d13b2;
    stim[30] = 44'h75d1d643f91;
    stim[31] = 44'h3d10d401a27;
    stim[32] = 44'h914a17f2c15;
    stim[33] = 44'h54060a511c4;
    stim[34] = 44'hf5e8f20aa27;
    stim[35] = 44'hb3d3bd9c6a3;
    stim[36] = 44'hf22b6f73a1f;
    stim[37] = 44'h46d4c7d12cf;
    stim[38] = 44'hca4ea49db2b;
    stim[39] = 44'h7a6abcc73c6;
    stim[40] = 44'h22d356ed3ba;
    stim[41] = 44'he2504db9d0c;
    stim[42] = 44'h3b2f278d3a8;
    stim[43] = 44'hfc0037e6032;
    stim[44] = 44'h37de56e9879;
    stim[45] = 44'h3952065d0ea;
    stim[46] = 44'h9fa8ca73e97;
    stim[47] = 44'h2ecf6a3bdc5;
    stim[48] = 44'h7b529817351;
    stim[49] = 44'h022b7a509ea;
    stim[50] = 44'h32d9cdaa806;
    stim[51] = 44'h269d68169f9;
    stim[52] = 44'h8747f05775e;
    stim[53] = 44'hd5c0c11b471;
    stim[54] = 44'hae9d80018e5;
    stim[55] = 44'heaba70befa7;
    stim[56] = 44'h48bd2787b0a;
    stim[57] = 44'h7b602329c36;
    stim[58] = 44'h7260311cc1e;
    stim[59] = 44'h46607118ad9;
    stim[60] = 44'h3e619a7cdac;
    stim[61] = 44'h89c7a2cdf8f;
    stim[62] = 44'h46af941bc44;
    stim[63] = 44'h4a8df9c50ea;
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
      expv[0] = 32'hxxxxxxxx;
      expv[1] = 32'hxxxxxxxx;
      expv[2] = 32'hxxxxxxxx;
      expv[3] = 32'hxxxxxxxx;
      expv[4] = 32'hxxxxxxxx;
      expv[5] = 32'hxxxxxxxx;
      expv[6] = 32'hxxxxxxxx;
      expv[7] = 32'hxxxxxxxx;
      expv[8] = 32'hxxxxxxxx;
      expv[9] = 32'hxxxxxxxx;
      expv[10] = 32'hxxxxxxxx;
      expv[11] = 32'hxxxxxxxx;
      expv[12] = 32'hxxxxxxxx;
      expv[13] = 32'hxxxxxxxx;
      expv[14] = 32'hxxxxxxxx;
      expv[15] = 32'hxxxxxxxx;
      expv[16] = 32'hxxxxxxxx;
      expv[17] = 32'hxxxxxxxx;
      expv[18] = 32'hxxxxxxxx;
      expv[19] = 32'hxxxxxxxx;
      expv[20] = 32'hxxxxxxxx;
      expv[21] = 32'hxxxxxxxx;
      expv[22] = 32'hxxxxxxxx;
      expv[23] = 32'hxxxxxxxx;
      expv[24] = 32'hxxxxxxxx;
      expv[25] = 32'hxxxxxxxx;
      expv[26] = 32'h3e94c605;
      expv[27] = 32'hxxxxxxxx;
      expv[28] = 32'hxxxxxxxx;
      expv[29] = 32'h04d510fd;
      expv[30] = 32'h04d510fd;
      expv[31] = 32'hxxxxxxxx;
      expv[32] = 32'h178f92b1;
      expv[33] = 32'h178f92b1;
      expv[34] = 32'hxxxxxxxx;
      expv[35] = 32'h18c9f2b8;
      expv[36] = 32'h18c9f2b8;
      expv[37] = 32'h18c9f2b8;
      expv[38] = 32'h0d401a27;
      expv[39] = 32'h0d401a27;
      expv[40] = 32'h0d401a27;
      expv[41] = 32'h0d401a27;
      expv[42] = 32'h0d401a27;
      expv[43] = 32'h0d401a27;
      expv[44] = 32'hf54d13b2;
      expv[45] = 32'hxxxxxxxx;
      expv[46] = 32'hxxxxxxxx;
      expv[47] = 32'hxxxxxxxx;
      expv[48] = 32'hxxxxxxxx;
      expv[49] = 32'hxxxxxxxx;
      expv[50] = 32'hxxxxxxxx;
      expv[51] = 32'hxxxxxxxx;
      expv[52] = 32'hxxxxxxxx;
      expv[53] = 32'hcaca2622;
      expv[54] = 32'h29817351;
      expv[55] = 32'hxxxxxxxx;
      expv[56] = 32'hxxxxxxxx;
      expv[57] = 32'hxxxxxxxx;
      expv[58] = 32'hxxxxxxxx;
      expv[59] = 32'hxxxxxxxx;
      expv[60] = 32'h0d401a27;
      expv[61] = 32'h178f92b1;
      expv[62] = 32'h178f92b1;
      expv[63] = 32'h0d401a27;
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
