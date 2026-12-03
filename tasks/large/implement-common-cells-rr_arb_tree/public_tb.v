// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 6;
  localparam OW = 4;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_rr_arb_tree_7180A_13301 dut (
    .clk_i(clk),
    .rst_ni(in_vec[5:5]),
    .clr_i(in_vec[4:4]),
    .rr_i(in_vec[3:3]),
    .req_i(in_vec[2:2]),
    .data_i(in_vec[1:1]),
    .gnt_i(in_vec[0:0]),
    .gnt_o(out_vec[3:3]),
    .req_o(out_vec[2:2]),
    .data_o(out_vec[1:1]),
    .idx_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 6'h08;
    stim[1] = 6'h1d;
    stim[2] = 6'h33;
    stim[3] = 6'h26;
    stim[4] = 6'h21;
    stim[5] = 6'h35;
    stim[6] = 6'h34;
    stim[7] = 6'h2c;
    stim[8] = 6'h27;
    stim[9] = 6'h26;
    stim[10] = 6'h21;
    stim[11] = 6'h36;
    stim[12] = 6'h32;
    stim[13] = 6'h22;
    stim[14] = 6'h3e;
    stim[15] = 6'h3a;
    stim[16] = 6'h37;
    stim[17] = 6'h26;
    stim[18] = 6'h39;
    stim[19] = 6'h32;
    stim[20] = 6'h29;
    stim[21] = 6'h36;
    stim[22] = 6'h32;
    stim[23] = 6'h39;
    stim[24] = 6'h1c;
    stim[25] = 6'h2f;
    stim[26] = 6'h3f;
    stim[27] = 6'h20;
    stim[28] = 6'h38;
    stim[29] = 6'h2c;
    stim[30] = 6'h3e;
    stim[31] = 6'h39;
    stim[32] = 6'h3b;
    stim[33] = 6'h3b;
    stim[34] = 6'h39;
    stim[35] = 6'h31;
    stim[36] = 6'h2f;
    stim[37] = 6'h35;
    stim[38] = 6'h3f;
    stim[39] = 6'h2a;
    stim[40] = 6'h3e;
    stim[41] = 6'h2f;
    stim[42] = 6'h36;
    stim[43] = 6'h2c;
    stim[44] = 6'h22;
    stim[45] = 6'h22;
    stim[46] = 6'h20;
    stim[47] = 6'h33;
    stim[48] = 6'h3c;
    stim[49] = 6'h20;
    stim[50] = 6'h2c;
    stim[51] = 6'h2a;
    stim[52] = 6'h24;
    stim[53] = 6'h33;
    stim[54] = 6'h3c;
    stim[55] = 6'h22;
    stim[56] = 6'h30;
    stim[57] = 6'h3f;
    stim[58] = 6'h30;
    stim[59] = 6'h20;
    stim[60] = 6'h2d;
    stim[61] = 6'h2a;
    stim[62] = 6'h32;
    stim[63] = 6'h26;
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
      expv[0] = 4'h0;
      expv[1] = 4'hc;
      expv[2] = 4'ha;
      expv[3] = 4'h6;
      expv[4] = 4'h8;
      expv[5] = 4'hc;
      expv[6] = 4'h4;
      expv[7] = 4'h4;
      expv[8] = 4'he;
      expv[9] = 4'h6;
      expv[10] = 4'h8;
      expv[11] = 4'h6;
      expv[12] = 4'h2;
      expv[13] = 4'h2;
      expv[14] = 4'h6;
      expv[15] = 4'h2;
      expv[16] = 4'he;
      expv[17] = 4'h6;
      expv[18] = 4'h8;
      expv[19] = 4'h2;
      expv[20] = 4'h8;
      expv[21] = 4'h6;
      expv[22] = 4'h2;
      expv[23] = 4'h8;
      expv[24] = 4'h4;
      expv[25] = 4'he;
      expv[26] = 4'he;
      expv[27] = 4'h0;
      expv[28] = 4'h0;
      expv[29] = 4'h4;
      expv[30] = 4'h6;
      expv[31] = 4'h8;
      expv[32] = 4'ha;
      expv[33] = 4'ha;
      expv[34] = 4'h8;
      expv[35] = 4'h8;
      expv[36] = 4'he;
      expv[37] = 4'hc;
      expv[38] = 4'he;
      expv[39] = 4'h2;
      expv[40] = 4'h6;
      expv[41] = 4'he;
      expv[42] = 4'h6;
      expv[43] = 4'h4;
      expv[44] = 4'h2;
      expv[45] = 4'h2;
      expv[46] = 4'h0;
      expv[47] = 4'ha;
      expv[48] = 4'h4;
      expv[49] = 4'h0;
      expv[50] = 4'h4;
      expv[51] = 4'h2;
      expv[52] = 4'h4;
      expv[53] = 4'ha;
      expv[54] = 4'h4;
      expv[55] = 4'h2;
      expv[56] = 4'h0;
      expv[57] = 4'he;
      expv[58] = 4'h0;
      expv[59] = 4'h0;
      expv[60] = 4'hc;
      expv[61] = 4'h2;
      expv[62] = 4'h2;
      expv[63] = 4'h6;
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
