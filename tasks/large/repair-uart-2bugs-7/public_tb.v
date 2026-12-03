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
    stim[0] = 28'hf556f4d;
    stim[1] = 28'hca1d4bf;
    stim[2] = 28'h5d1a9d9;
    stim[3] = 28'h2a135ad;
    stim[4] = 28'h5b3ade3;
    stim[5] = 28'h0fab6ab;
    stim[6] = 28'h55fa611;
    stim[7] = 28'h5cc7189;
    stim[8] = 28'h485b447;
    stim[9] = 28'h5d68991;
    stim[10] = 28'h69df9f9;
    stim[11] = 28'h26f0314;
    stim[12] = 28'h3ec559f;
    stim[13] = 28'h5ac75cd;
    stim[14] = 28'h5893bcb;
    stim[15] = 28'h08fe969;
    stim[16] = 28'h17e8766;
    stim[17] = 28'h3a943a6;
    stim[18] = 28'h40b5645;
    stim[19] = 28'h345ad09;
    stim[20] = 28'h16bda7a;
    stim[21] = 28'h42260cc;
    stim[22] = 28'h13525ee;
    stim[23] = 28'h011aa4e;
    stim[24] = 28'h3a61264;
    stim[25] = 28'h68d54f3;
    stim[26] = 28'h6664512;
    stim[27] = 28'h037affe;
    stim[28] = 28'h2ef40b7;
    stim[29] = 28'h603ebf4;
    stim[30] = 28'h123a68c;
    stim[31] = 28'h7a1fbb4;
    stim[32] = 28'hfc000b9;
    stim[33] = 28'h1c130bf;
    stim[34] = 28'h7d12a50;
    stim[35] = 28'h1d2ea95;
    stim[36] = 28'h01cc59e;
    stim[37] = 28'h57d0b9b;
    stim[38] = 28'hf7e83bf;
    stim[39] = 28'h02f6207;
    stim[40] = 28'h60f3739;
    stim[41] = 28'h004c2b1;
    stim[42] = 28'h4d88388;
    stim[43] = 28'h1448d5c;
    stim[44] = 28'h2afb74e;
    stim[45] = 28'h7217111;
    stim[46] = 28'h33ba559;
    stim[47] = 28'h4cc5deb;
    stim[48] = 28'h7ca9707;
    stim[49] = 28'h55cc374;
    stim[50] = 28'h1724a13;
    stim[51] = 28'h07a845d;
    stim[52] = 28'h6de17c6;
    stim[53] = 28'h1aea99a;
    stim[54] = 28'h332c062;
    stim[55] = 28'h254decf;
    stim[56] = 28'h1fdb441;
    stim[57] = 28'h4bbb01c;
    stim[58] = 28'h39b2b5c;
    stim[59] = 28'h477528f;
    stim[60] = 28'h95a95ba;
    stim[61] = 28'h6829cb6;
    stim[62] = 28'h0232836;
    stim[63] = 28'h3a06ee1;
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
      expv[4] = 15'h4010;
      expv[5] = 15'h4010;
      expv[6] = 15'h4010;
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
      expv[34] = 15'h4010;
      expv[35] = 15'h4010;
      expv[36] = 15'h4010;
      expv[37] = 15'h000c;
      expv[38] = 15'h000c;
      expv[39] = 15'h0010;
      expv[40] = 15'h4008;
      expv[41] = 15'h0008;
      expv[42] = 15'h0008;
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
      expv[61] = 15'h0010;
      expv[62] = 15'h4010;
      expv[63] = 15'h4014;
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
