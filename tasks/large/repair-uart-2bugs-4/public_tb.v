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
    stim[0] = 28'ha055da7;
    stim[1] = 28'ha78692c;
    stim[2] = 28'h646b1b3;
    stim[3] = 28'h1645c1f;
    stim[4] = 28'h0e712e7;
    stim[5] = 28'h5bb9fe4;
    stim[6] = 28'h3bac219;
    stim[7] = 28'h6a6ead0;
    stim[8] = 28'h7dc4830;
    stim[9] = 28'h325bfa7;
    stim[10] = 28'h74e4310;
    stim[11] = 28'h4bf5a45;
    stim[12] = 28'h62d85be;
    stim[13] = 28'h595d2cb;
    stim[14] = 28'h237960b;
    stim[15] = 28'h4185828;
    stim[16] = 28'h17c6105;
    stim[17] = 28'h78915ca;
    stim[18] = 28'h0a7884e;
    stim[19] = 28'h4063f53;
    stim[20] = 28'h5da4539;
    stim[21] = 28'h4d3cc9a;
    stim[22] = 28'h3f39a36;
    stim[23] = 28'h2604704;
    stim[24] = 28'h31f4f50;
    stim[25] = 28'h37efd88;
    stim[26] = 28'h3d7fde3;
    stim[27] = 28'h7d5a6b3;
    stim[28] = 28'h6d3fa71;
    stim[29] = 28'h2d853ce;
    stim[30] = 28'h00ae75f;
    stim[31] = 28'h6d1f439;
    stim[32] = 28'h725b68c;
    stim[33] = 28'h2330950;
    stim[34] = 28'h6b66485;
    stim[35] = 28'h0a9a986;
    stim[36] = 28'h34253f2;
    stim[37] = 28'h3d1649e;
    stim[38] = 28'h4578f84;
    stim[39] = 28'h6eb64db;
    stim[40] = 28'h2cfc534;
    stim[41] = 28'h562febf;
    stim[42] = 28'h2b3284d;
    stim[43] = 28'h4a49a74;
    stim[44] = 28'h4be6d01;
    stim[45] = 28'h6059136;
    stim[46] = 28'h51e200e;
    stim[47] = 28'h0703ae7;
    stim[48] = 28'h1af33e9;
    stim[49] = 28'h119ee30;
    stim[50] = 28'h77f8bab;
    stim[51] = 28'h3e895d5;
    stim[52] = 28'h77006cf;
    stim[53] = 28'h0784c6f;
    stim[54] = 28'h1851d48;
    stim[55] = 28'h70c8156;
    stim[56] = 28'h411009e;
    stim[57] = 28'h54b90cd;
    stim[58] = 28'h09a1755;
    stim[59] = 28'h0964eda;
    stim[60] = 28'h1f268d5;
    stim[61] = 28'h671ddbc;
    stim[62] = 28'h3e1b18c;
    stim[63] = 28'h1ee3676;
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
