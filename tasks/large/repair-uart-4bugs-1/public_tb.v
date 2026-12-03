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
    stim[0] = 28'hf66ba06;
    stim[1] = 28'hc2913f9;
    stim[2] = 28'h4c6fd87;
    stim[3] = 28'h60b8ff5;
    stim[4] = 28'h396bb5b;
    stim[5] = 28'h384bd1b;
    stim[6] = 28'h025addf;
    stim[7] = 28'h3eb89be;
    stim[8] = 28'h5053b17;
    stim[9] = 28'h49d2c99;
    stim[10] = 28'h57fd9c1;
    stim[11] = 28'h54276fd;
    stim[12] = 28'h46732fb;
    stim[13] = 28'h3834ce0;
    stim[14] = 28'h1d33e31;
    stim[15] = 28'h0c20762;
    stim[16] = 28'h454b01f;
    stim[17] = 28'h0755922;
    stim[18] = 28'h6ef00d7;
    stim[19] = 28'h27fe619;
    stim[20] = 28'h70a3c5e;
    stim[21] = 28'h373afa8;
    stim[22] = 28'h5fe5157;
    stim[23] = 28'h6218b58;
    stim[24] = 28'h7104941;
    stim[25] = 28'h7a1b1c8;
    stim[26] = 28'h550f9bf;
    stim[27] = 28'h620aa40;
    stim[28] = 28'h14939d4;
    stim[29] = 28'h7a588c8;
    stim[30] = 28'h525aa87;
    stim[31] = 28'h5e6fb8f;
    stim[32] = 28'h2857892;
    stim[33] = 28'h6fac1e9;
    stim[34] = 28'h3624a5d;
    stim[35] = 28'h1dbe082;
    stim[36] = 28'h76251af;
    stim[37] = 28'h760176e;
    stim[38] = 28'h1d5275f;
    stim[39] = 28'h3d1a34a;
    stim[40] = 28'h3298890;
    stim[41] = 28'h23a0f7d;
    stim[42] = 28'h0b0ae73;
    stim[43] = 28'h7236f5f;
    stim[44] = 28'h4961635;
    stim[45] = 28'h56cde46;
    stim[46] = 28'h178ee43;
    stim[47] = 28'h630af2c;
    stim[48] = 28'h45e25ac;
    stim[49] = 28'h48dcf40;
    stim[50] = 28'h5fefd6b;
    stim[51] = 28'h57eca32;
    stim[52] = 28'h1c68dca;
    stim[53] = 28'h12f1242;
    stim[54] = 28'h2771c8e;
    stim[55] = 28'h75a271e;
    stim[56] = 28'h3a88245;
    stim[57] = 28'h362bf7e;
    stim[58] = 28'h16d543e;
    stim[59] = 28'ha29918e;
    stim[60] = 28'h15f8246;
    stim[61] = 28'h5d73812;
    stim[62] = 28'h26997c0;
    stim[63] = 28'h72a8216;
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
      expv[4] = 15'h000c;
      expv[5] = 15'h000c;
      expv[6] = 15'h000c;
      expv[7] = 15'h000c;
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
      expv[60] = 15'h0010;
      expv[61] = 15'h4008;
      expv[62] = 15'h0008;
      expv[63] = 15'h0008;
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
