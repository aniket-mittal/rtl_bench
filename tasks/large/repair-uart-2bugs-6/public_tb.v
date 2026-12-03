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
    stim[0] = 28'h9a4e10b;
    stim[1] = 28'hd1fc1a5;
    stim[2] = 28'h1dba379;
    stim[3] = 28'h45ca968;
    stim[4] = 28'h677f2b3;
    stim[5] = 28'h77a043c;
    stim[6] = 28'h0ca7cda;
    stim[7] = 28'h1d9dceb;
    stim[8] = 28'h3e13a69;
    stim[9] = 28'h4986d0b;
    stim[10] = 28'h76114fa;
    stim[11] = 28'h1beea20;
    stim[12] = 28'h7304cd9;
    stim[13] = 28'h573079b;
    stim[14] = 28'h2db3baf;
    stim[15] = 28'h10dae3d;
    stim[16] = 28'h24e6db2;
    stim[17] = 28'h66b7e5c;
    stim[18] = 28'h0625d5e;
    stim[19] = 28'h79414ab;
    stim[20] = 28'h76cc08b;
    stim[21] = 28'h6104ce8;
    stim[22] = 28'h653b172;
    stim[23] = 28'h302c9a8;
    stim[24] = 28'h2c6dad2;
    stim[25] = 28'h5381747;
    stim[26] = 28'h7e520b7;
    stim[27] = 28'h00730bf;
    stim[28] = 28'h4717be5;
    stim[29] = 28'h29fe228;
    stim[30] = 28'h7f3ddd6;
    stim[31] = 28'h4fac926;
    stim[32] = 28'h8b4ad72;
    stim[33] = 28'h7f498fb;
    stim[34] = 28'h6c0219f;
    stim[35] = 28'h18dc9ae;
    stim[36] = 28'h6e480f4;
    stim[37] = 28'h6bfd98b;
    stim[38] = 28'h29435be;
    stim[39] = 28'h18ffbd9;
    stim[40] = 28'h2efe0aa;
    stim[41] = 28'h1be3fe7;
    stim[42] = 28'h3e02ebe;
    stim[43] = 28'h47b601d;
    stim[44] = 28'h79146a6;
    stim[45] = 28'h2e215b0;
    stim[46] = 28'h2149b7c;
    stim[47] = 28'h1a7ae62;
    stim[48] = 28'h1ea663a;
    stim[49] = 28'h323fc0b;
    stim[50] = 28'h5064bd8;
    stim[51] = 28'h7a9f66c;
    stim[52] = 28'h4a554bf;
    stim[53] = 28'h1724ea6;
    stim[54] = 28'h4c2eab6;
    stim[55] = 28'h53201d2;
    stim[56] = 28'h0c513c2;
    stim[57] = 28'h2b4f2ae;
    stim[58] = 28'h703c6d9;
    stim[59] = 28'hdc08e77;
    stim[60] = 28'h03df84a;
    stim[61] = 28'h55cb2a7;
    stim[62] = 28'h0b699df;
    stim[63] = 28'h0dd7b2e;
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
      expv[3] = 15'h4010;
      expv[4] = 15'h0008;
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
      expv[33] = 15'h0010;
      expv[34] = 15'h4008;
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
