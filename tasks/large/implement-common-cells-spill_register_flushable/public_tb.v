// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 7;
  localparam OW = 4;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_spill_register_flushable_2BB01_DDEE2 dut (
    .clk_i(clk),
    .rst_ni(in_vec[6:6]),
    .clr_i(in_vec[5:5]),
    .valid_i(in_vec[4:4]),
    .flush_i(in_vec[3:3]),
    .data_i(in_vec[2:1]),
    .ready_i(in_vec[0:0]),
    .ready_o(out_vec[3:3]),
    .valid_o(out_vec[2:2]),
    .data_o(out_vec[1:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 7'h20;
    stim[1] = 7'h1f;
    stim[2] = 7'h71;
    stim[3] = 7'h4e;
    stim[4] = 7'h48;
    stim[5] = 7'h5c;
    stim[6] = 7'h77;
    stim[7] = 7'h59;
    stim[8] = 7'h72;
    stim[9] = 7'h5b;
    stim[10] = 7'h5f;
    stim[11] = 7'h6f;
    stim[12] = 7'h76;
    stim[13] = 7'h7d;
    stim[14] = 7'h44;
    stim[15] = 7'h60;
    stim[16] = 7'h7f;
    stim[17] = 7'h42;
    stim[18] = 7'h77;
    stim[19] = 7'h4d;
    stim[20] = 7'h5b;
    stim[21] = 7'h72;
    stim[22] = 7'h7e;
    stim[23] = 7'h6e;
    stim[24] = 7'h59;
    stim[25] = 7'h42;
    stim[26] = 7'h74;
    stim[27] = 7'h66;
    stim[28] = 7'h70;
    stim[29] = 7'h47;
    stim[30] = 7'h4d;
    stim[31] = 7'h5e;
    stim[32] = 7'h72;
    stim[33] = 7'h43;
    stim[34] = 7'h6a;
    stim[35] = 7'h76;
    stim[36] = 7'h6d;
    stim[37] = 7'h2a;
    stim[38] = 7'h6b;
    stim[39] = 7'h75;
    stim[40] = 7'h44;
    stim[41] = 7'h5b;
    stim[42] = 7'h73;
    stim[43] = 7'h6e;
    stim[44] = 7'h56;
    stim[45] = 7'h55;
    stim[46] = 7'h5d;
    stim[47] = 7'h6d;
    stim[48] = 7'h45;
    stim[49] = 7'h6d;
    stim[50] = 7'h47;
    stim[51] = 7'h7a;
    stim[52] = 7'h75;
    stim[53] = 7'h75;
    stim[54] = 7'h4e;
    stim[55] = 7'h71;
    stim[56] = 7'h7e;
    stim[57] = 7'h68;
    stim[58] = 7'h62;
    stim[59] = 7'h7c;
    stim[60] = 7'h68;
    stim[61] = 7'h5a;
    stim[62] = 7'h7a;
    stim[63] = 7'h7b;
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
      expv[1] = 4'hf;
      expv[2] = 4'hc;
      expv[3] = 4'h3;
      expv[4] = 4'h0;
      expv[5] = 4'h6;
      expv[6] = 4'hf;
      expv[7] = 4'hc;
      expv[8] = 4'h5;
      expv[9] = 4'hd;
      expv[10] = 4'hf;
      expv[11] = 4'hb;
      expv[12] = 4'h7;
      expv[13] = 4'he;
      expv[14] = 4'h2;
      expv[15] = 4'h0;
      expv[16] = 4'hf;
      expv[17] = 4'h1;
      expv[18] = 4'hf;
      expv[19] = 4'ha;
      expv[20] = 4'hd;
      expv[21] = 4'h5;
      expv[22] = 4'h7;
      expv[23] = 4'h3;
      expv[24] = 4'hc;
      expv[25] = 4'h1;
      expv[26] = 4'h6;
      expv[27] = 4'h3;
      expv[28] = 4'h4;
      expv[29] = 4'hb;
      expv[30] = 4'ha;
      expv[31] = 4'h7;
      expv[32] = 4'h5;
      expv[33] = 4'h9;
      expv[34] = 4'h1;
      expv[35] = 4'h7;
      expv[36] = 4'ha;
      expv[37] = 4'h1;
      expv[38] = 4'h9;
      expv[39] = 4'he;
      expv[40] = 4'h2;
      expv[41] = 4'hd;
      expv[42] = 4'hd;
      expv[43] = 4'h3;
      expv[44] = 4'h7;
      expv[45] = 4'he;
      expv[46] = 4'he;
      expv[47] = 4'ha;
      expv[48] = 4'ha;
      expv[49] = 4'ha;
      expv[50] = 4'hb;
      expv[51] = 4'h5;
      expv[52] = 4'he;
      expv[53] = 4'he;
      expv[54] = 4'h3;
      expv[55] = 4'hc;
      expv[56] = 4'h7;
      expv[57] = 4'h0;
      expv[58] = 4'h1;
      expv[59] = 4'h6;
      expv[60] = 4'h0;
      expv[61] = 4'h5;
      expv[62] = 4'h5;
      expv[63] = 4'hd;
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
