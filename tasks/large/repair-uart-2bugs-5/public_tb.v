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
    stim[0] = 28'h98b2af4;
    stim[1] = 28'h81334fa;
    stim[2] = 28'h28c131c;
    stim[3] = 28'h681c034;
    stim[4] = 28'h536d3a6;
    stim[5] = 28'h101a40f;
    stim[6] = 28'h70001e6;
    stim[7] = 28'h137a1bb;
    stim[8] = 28'h7f99718;
    stim[9] = 28'h3c6a2e2;
    stim[10] = 28'h9d09822;
    stim[11] = 28'h03ec9a2;
    stim[12] = 28'h41eaffd;
    stim[13] = 28'h51823f7;
    stim[14] = 28'h70bd769;
    stim[15] = 28'h1f4ae46;
    stim[16] = 28'h37b24d8;
    stim[17] = 28'h1366cec;
    stim[18] = 28'h6cf29ed;
    stim[19] = 28'h00051f7;
    stim[20] = 28'h7822862;
    stim[21] = 28'h2abde16;
    stim[22] = 28'h0e7bb16;
    stim[23] = 28'h7fa98fd;
    stim[24] = 28'h09e9eb5;
    stim[25] = 28'h3332244;
    stim[26] = 28'h4984326;
    stim[27] = 28'h43cdbc1;
    stim[28] = 28'h35b0404;
    stim[29] = 28'h2aa49bd;
    stim[30] = 28'h0805cea;
    stim[31] = 28'h30b9f68;
    stim[32] = 28'h6c42b1f;
    stim[33] = 28'h1742c0c;
    stim[34] = 28'h20c9333;
    stim[35] = 28'h44abd5f;
    stim[36] = 28'h7caa687;
    stim[37] = 28'h5e13cba;
    stim[38] = 28'h7368315;
    stim[39] = 28'h38cbce7;
    stim[40] = 28'h7abe117;
    stim[41] = 28'h4f7fc4d;
    stim[42] = 28'h7ca9b0f;
    stim[43] = 28'h1402abb;
    stim[44] = 28'h69de4d1;
    stim[45] = 28'h5aecc50;
    stim[46] = 28'h088f022;
    stim[47] = 28'h6554acc;
    stim[48] = 28'h1d51839;
    stim[49] = 28'h1c352db;
    stim[50] = 28'h5c669f8;
    stim[51] = 28'h6218734;
    stim[52] = 28'h1c61ecd;
    stim[53] = 28'h3f6d7be;
    stim[54] = 28'h373048d;
    stim[55] = 28'h76fc61d;
    stim[56] = 28'h63afd98;
    stim[57] = 28'h1403bbe;
    stim[58] = 28'h2b72ca5;
    stim[59] = 28'h5fa4fcc;
    stim[60] = 28'h7c09c6c;
    stim[61] = 28'h4708a92;
    stim[62] = 28'h7a176f4;
    stim[63] = 28'h4598ec7;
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
      expv[11] = 15'h0010;
      expv[12] = 15'h4008;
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
