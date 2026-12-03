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
    stim[0] = 28'hebded90;
    stim[1] = 28'ha370862;
    stim[2] = 28'hde28c12;
    stim[3] = 28'h11b76b4;
    stim[4] = 28'h6befe65;
    stim[5] = 28'h2d7b85b;
    stim[6] = 28'h7e888c9;
    stim[7] = 28'h7587e38;
    stim[8] = 28'h2530f83;
    stim[9] = 28'h67e846c;
    stim[10] = 28'h6d75279;
    stim[11] = 28'h32007ed;
    stim[12] = 28'h16126ff;
    stim[13] = 28'h736428e;
    stim[14] = 28'h720b189;
    stim[15] = 28'h3245d74;
    stim[16] = 28'h0f897e2;
    stim[17] = 28'h7184864;
    stim[18] = 28'h339c7df;
    stim[19] = 28'h0f89247;
    stim[20] = 28'h55aced6;
    stim[21] = 28'h56a3e0e;
    stim[22] = 28'h3702427;
    stim[23] = 28'h2a8ee4d;
    stim[24] = 28'h2533cd3;
    stim[25] = 28'h230df44;
    stim[26] = 28'h04247bc;
    stim[27] = 28'h48d4c69;
    stim[28] = 28'h0406bf8;
    stim[29] = 28'h66ffd4e;
    stim[30] = 28'h4ef743a;
    stim[31] = 28'h716647a;
    stim[32] = 28'h7e27e74;
    stim[33] = 28'h6d1842d;
    stim[34] = 28'h32e069b;
    stim[35] = 28'h18d2075;
    stim[36] = 28'h1a7d5bd;
    stim[37] = 28'h1155c59;
    stim[38] = 28'h01c2fa9;
    stim[39] = 28'h2f1d662;
    stim[40] = 28'h04ef100;
    stim[41] = 28'h71df3bf;
    stim[42] = 28'h7a1c3d2;
    stim[43] = 28'h2f1fc2e;
    stim[44] = 28'h736b330;
    stim[45] = 28'h020df73;
    stim[46] = 28'h438b06d;
    stim[47] = 28'h42da8f2;
    stim[48] = 28'h0c9976f;
    stim[49] = 28'h2875cf2;
    stim[50] = 28'h6c2f841;
    stim[51] = 28'h4de7a83;
    stim[52] = 28'h55863ba;
    stim[53] = 28'h624a68a;
    stim[54] = 28'h50dadfa;
    stim[55] = 28'h53482ce;
    stim[56] = 28'h5465b13;
    stim[57] = 28'h5519c54;
    stim[58] = 28'h74f3489;
    stim[59] = 28'h31c7f28;
    stim[60] = 28'h7d924c4;
    stim[61] = 28'h605e9a3;
    stim[62] = 28'h1e43a2b;
    stim[63] = 28'h69f76d1;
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
      expv[3] = 15'h0010;
      expv[4] = 15'h4010;
      expv[5] = 15'h0008;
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
