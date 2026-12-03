// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 28;
  localparam OW = 15;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  uart dut (
    .clk(clk),
    .rst(in_vec[27:27]),
    .s_axis_tdata(in_vec[26:19]),
    .s_axis_tvalid(in_vec[18:18]),
    .m_axis_tready(in_vec[17:17]),
    .rxd(in_vec[16:16]),
    .prescale(in_vec[15:0]),
    .s_axis_tready(out_vec[14:14]),
    .m_axis_tdata(out_vec[13:6]),
    .m_axis_tvalid(out_vec[5:5]),
    .txd(out_vec[4:4]),
    .tx_busy(out_vec[3:3]),
    .rx_busy(out_vec[2:2]),
    .rx_overrun_error(out_vec[1:1]),
    .rx_frame_error(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 28'hf261ad6;
    stim[1] = 28'hc32d905;
    stim[2] = 28'h617e3df;
    stim[3] = 28'h5f3c288;
    stim[4] = 28'h1969149;
    stim[5] = 28'h99a5cb2;
    stim[6] = 28'h3364231;
    stim[7] = 28'h618b2a6;
    stim[8] = 28'h7f17e30;
    stim[9] = 28'h132fb83;
    stim[10] = 28'h1f495b8;
    stim[11] = 28'h070fb9e;
    stim[12] = 28'h491ffcd;
    stim[13] = 28'h4492ad5;
    stim[14] = 28'h49e60a3;
    stim[15] = 28'h2b574e7;
    stim[16] = 28'h214ffb8;
    stim[17] = 28'h25804cb;
    stim[18] = 28'h6a3a236;
    stim[19] = 28'h0d2d87a;
    stim[20] = 28'h1572670;
    stim[21] = 28'h64fd37f;
    stim[22] = 28'h0ff90bf;
    stim[23] = 28'h3048342;
    stim[24] = 28'h077e92d;
    stim[25] = 28'h7eb6106;
    stim[26] = 28'h6f0c1eb;
    stim[27] = 28'h4f66511;
    stim[28] = 28'h2765504;
    stim[29] = 28'h254a9c7;
    stim[30] = 28'h2fc1125;
    stim[31] = 28'h29ad8a5;
    stim[32] = 28'h13bb938;
    stim[33] = 28'h3d89e3c;
    stim[34] = 28'h2a8102a;
    stim[35] = 28'h28221e2;
    stim[36] = 28'h675aadd;
    stim[37] = 28'h09de95f;
    stim[38] = 28'h5cae686;
    stim[39] = 28'h67a15d4;
    stim[40] = 28'h344c00c;
    stim[41] = 28'h4d065c2;
    stim[42] = 28'h5b889c4;
    stim[43] = 28'h02f8bb9;
    stim[44] = 28'h3fc1a90;
    stim[45] = 28'h2555c96;
    stim[46] = 28'h39950e8;
    stim[47] = 28'h71af856;
    stim[48] = 28'h75bc530;
    stim[49] = 28'h5529b9b;
    stim[50] = 28'h0feaf8a;
    stim[51] = 28'h6f4c93d;
    stim[52] = 28'h38aa9c7;
    stim[53] = 28'h2490064;
    stim[54] = 28'h10d68ee;
    stim[55] = 28'h29991fa;
    stim[56] = 28'h647423a;
    stim[57] = 28'h1a8f4d0;
    stim[58] = 28'h6c654f9;
    stim[59] = 28'h10a611b;
    stim[60] = 28'h03a5b81;
    stim[61] = 28'h389e6be;
    stim[62] = 28'h46269ad;
    stim[63] = 28'h55d3ecc;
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
      expv[0] = 15'h0010;
      expv[1] = 15'h0010;
      expv[2] = 15'h0010;
      expv[3] = 15'h4008;
      expv[4] = 15'h0008;
      expv[5] = 15'h0008;
      expv[6] = 15'h0010;
      expv[7] = 15'h4008;
      expv[8] = 15'h000c;
      expv[9] = 15'h000c;
      expv[10] = 15'h000c;
      expv[11] = 15'h000c;
      expv[12] = 15'h000c;
      expv[13] = 15'h000c;
      expv[14] = 15'h000c;
      expv[15] = 15'h000c;
      expv[16] = 15'h000c;
      expv[17] = 15'h000c;
      expv[18] = 15'h000c;
      expv[19] = 15'h000c;
      expv[20] = 15'h000c;
      expv[21] = 15'h000c;
      expv[22] = 15'h000c;
      expv[23] = 15'h000c;
      expv[24] = 15'h000c;
      expv[25] = 15'h000c;
      expv[26] = 15'h000c;
      expv[27] = 15'h000c;
      expv[28] = 15'h000c;
      expv[29] = 15'h000c;
      expv[30] = 15'h000c;
      expv[31] = 15'h000c;
      expv[32] = 15'h000c;
      expv[33] = 15'h000c;
      expv[34] = 15'h000c;
      expv[35] = 15'h000c;
      expv[36] = 15'h000c;
      expv[37] = 15'h000c;
      expv[38] = 15'h000c;
      expv[39] = 15'h000c;
      expv[40] = 15'h000c;
      expv[41] = 15'h000c;
      expv[42] = 15'h000c;
      expv[43] = 15'h000c;
      expv[44] = 15'h000c;
      expv[45] = 15'h000c;
      expv[46] = 15'h000c;
      expv[47] = 15'h000c;
      expv[48] = 15'h000c;
      expv[49] = 15'h000c;
      expv[50] = 15'h000c;
      expv[51] = 15'h000c;
      expv[52] = 15'h000c;
      expv[53] = 15'h000c;
      expv[54] = 15'h000c;
      expv[55] = 15'h000c;
      expv[56] = 15'h000c;
      expv[57] = 15'h000c;
      expv[58] = 15'h000c;
      expv[59] = 15'h000c;
      expv[60] = 15'h000c;
      expv[61] = 15'h000c;
      expv[62] = 15'h000c;
      expv[63] = 15'h000c;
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
