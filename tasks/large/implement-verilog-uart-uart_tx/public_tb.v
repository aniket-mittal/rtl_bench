// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 26;
  localparam OW = 3;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  uart_tx dut (
    .clk(clk),
    .rst(in_vec[25:25]),
    .s_axis_tdata(in_vec[24:17]),
    .s_axis_tvalid(in_vec[16:16]),
    .prescale(in_vec[15:0]),
    .s_axis_tready(out_vec[2:2]),
    .txd(out_vec[1:1]),
    .busy(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 26'h232ed37;
    stim[1] = 26'h207b94a;
    stim[2] = 26'h158984e;
    stim[3] = 26'h071fea4;
    stim[4] = 26'h166dc69;
    stim[5] = 26'h12de95f;
    stim[6] = 26'h08d64e6;
    stim[7] = 26'h18e7586;
    stim[8] = 26'h12c8764;
    stim[9] = 26'h0dcd26a;
    stim[10] = 26'h04cf4e7;
    stim[11] = 26'h0cc29c8;
    stim[12] = 26'h14dfec8;
    stim[13] = 26'h0da28bb;
    stim[14] = 26'h092d469;
    stim[15] = 26'h0d29799;
    stim[16] = 26'h1ab3579;
    stim[17] = 26'h0358f17;
    stim[18] = 26'h1d9a96b;
    stim[19] = 26'h00429f6;
    stim[20] = 26'h01b27eb;
    stim[21] = 26'h04e07b9;
    stim[22] = 26'h0379643;
    stim[23] = 26'h0b1871a;
    stim[24] = 26'h0c79976;
    stim[25] = 26'h0b0c908;
    stim[26] = 26'h18c5b21;
    stim[27] = 26'h0cd04ff;
    stim[28] = 26'h04e9a3a;
    stim[29] = 26'h0327b59;
    stim[30] = 26'h0663a31;
    stim[31] = 26'h0fe82a1;
    stim[32] = 26'h012c1b0;
    stim[33] = 26'h1309258;
    stim[34] = 26'h127f0c0;
    stim[35] = 26'h11d00a5;
    stim[36] = 26'h15d6008;
    stim[37] = 26'h18dd252;
    stim[38] = 26'h19d030d;
    stim[39] = 26'h1b014c4;
    stim[40] = 26'h1b0064e;
    stim[41] = 26'h2e46835;
    stim[42] = 26'h1ed1556;
    stim[43] = 26'h19a19b5;
    stim[44] = 26'h093ad27;
    stim[45] = 26'h03b6a30;
    stim[46] = 26'h08be94d;
    stim[47] = 26'h0d0bd3b;
    stim[48] = 26'h19adcf0;
    stim[49] = 26'h0c41306;
    stim[50] = 26'h00338f8;
    stim[51] = 26'h0150d06;
    stim[52] = 26'h1a40ad1;
    stim[53] = 26'h110b081;
    stim[54] = 26'h0384353;
    stim[55] = 26'h0d606f2;
    stim[56] = 26'h02eeb59;
    stim[57] = 26'h1f8a06d;
    stim[58] = 26'h1cbfb8c;
    stim[59] = 26'h159f110;
    stim[60] = 26'h187d01b;
    stim[61] = 26'h13b939a;
    stim[62] = 26'h0c24fce;
    stim[63] = 26'h1a2ffab;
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
      expv[0] = 3'h2;
      expv[1] = 3'h2;
      expv[2] = 3'h2;
      expv[3] = 3'h6;
      expv[4] = 3'h1;
      expv[5] = 3'h1;
      expv[6] = 3'h1;
      expv[7] = 3'h1;
      expv[8] = 3'h1;
      expv[9] = 3'h1;
      expv[10] = 3'h1;
      expv[11] = 3'h1;
      expv[12] = 3'h1;
      expv[13] = 3'h1;
      expv[14] = 3'h1;
      expv[15] = 3'h1;
      expv[16] = 3'h1;
      expv[17] = 3'h1;
      expv[18] = 3'h1;
      expv[19] = 3'h1;
      expv[20] = 3'h1;
      expv[21] = 3'h1;
      expv[22] = 3'h1;
      expv[23] = 3'h1;
      expv[24] = 3'h1;
      expv[25] = 3'h1;
      expv[26] = 3'h1;
      expv[27] = 3'h1;
      expv[28] = 3'h1;
      expv[29] = 3'h1;
      expv[30] = 3'h1;
      expv[31] = 3'h1;
      expv[32] = 3'h1;
      expv[33] = 3'h1;
      expv[34] = 3'h1;
      expv[35] = 3'h1;
      expv[36] = 3'h1;
      expv[37] = 3'h1;
      expv[38] = 3'h1;
      expv[39] = 3'h1;
      expv[40] = 3'h1;
      expv[41] = 3'h1;
      expv[42] = 3'h2;
      expv[43] = 3'h5;
      expv[44] = 3'h1;
      expv[45] = 3'h1;
      expv[46] = 3'h1;
      expv[47] = 3'h1;
      expv[48] = 3'h1;
      expv[49] = 3'h1;
      expv[50] = 3'h1;
      expv[51] = 3'h1;
      expv[52] = 3'h1;
      expv[53] = 3'h1;
      expv[54] = 3'h1;
      expv[55] = 3'h1;
      expv[56] = 3'h1;
      expv[57] = 3'h1;
      expv[58] = 3'h1;
      expv[59] = 3'h1;
      expv[60] = 3'h1;
      expv[61] = 3'h1;
      expv[62] = 3'h1;
      expv[63] = 3'h1;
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
