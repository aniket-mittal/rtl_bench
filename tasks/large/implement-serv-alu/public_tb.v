// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 13;
  localparam OW = 2;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_alu dut (
    .clk(clk),
    .i_en(in_vec[12:12]),
    .i_cnt0(in_vec[11:11]),
    .i_sub(in_vec[10:10]),
    .i_bool_op(in_vec[9:8]),
    .i_cmp_eq(in_vec[7:7]),
    .i_cmp_sig(in_vec[6:6]),
    .i_rd_sel(in_vec[5:3]),
    .i_rs1(in_vec[2:2]),
    .i_op_b(in_vec[1:1]),
    .i_buf(in_vec[0:0]),
    .o_cmp(out_vec[1:1]),
    .o_rd(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 13'h1581;
    stim[1] = 13'h0884;
    stim[2] = 13'h0313;
    stim[3] = 13'h03cb;
    stim[4] = 13'h1ca2;
    stim[5] = 13'h0b62;
    stim[6] = 13'h01d5;
    stim[7] = 13'h189c;
    stim[8] = 13'h037e;
    stim[9] = 13'h1906;
    stim[10] = 13'h0d49;
    stim[11] = 13'h194d;
    stim[12] = 13'h16de;
    stim[13] = 13'h1af3;
    stim[14] = 13'h1157;
    stim[15] = 13'h1428;
    stim[16] = 13'h1ac5;
    stim[17] = 13'h10e6;
    stim[18] = 13'h00ea;
    stim[19] = 13'h0dd9;
    stim[20] = 13'h1887;
    stim[21] = 13'h0f84;
    stim[22] = 13'h0104;
    stim[23] = 13'h0a35;
    stim[24] = 13'h1f4e;
    stim[25] = 13'h070c;
    stim[26] = 13'h1fb2;
    stim[27] = 13'h1d2d;
    stim[28] = 13'h0885;
    stim[29] = 13'h0484;
    stim[30] = 13'h0127;
    stim[31] = 13'h0907;
    stim[32] = 13'h1af5;
    stim[33] = 13'h1cb1;
    stim[34] = 13'h1f9f;
    stim[35] = 13'h16ea;
    stim[36] = 13'h112a;
    stim[37] = 13'h1031;
    stim[38] = 13'h167f;
    stim[39] = 13'h19b3;
    stim[40] = 13'h1377;
    stim[41] = 13'h00ae;
    stim[42] = 13'h0f8e;
    stim[43] = 13'h14bc;
    stim[44] = 13'h07d7;
    stim[45] = 13'h1a28;
    stim[46] = 13'h0b6f;
    stim[47] = 13'h18ca;
    stim[48] = 13'h1265;
    stim[49] = 13'h0207;
    stim[50] = 13'h093b;
    stim[51] = 13'h1c89;
    stim[52] = 13'h1e20;
    stim[53] = 13'h0c2f;
    stim[54] = 13'h0f3d;
    stim[55] = 13'h0fa3;
    stim[56] = 13'h1d7c;
    stim[57] = 13'h00c3;
    stim[58] = 13'h1d86;
    stim[59] = 13'h1de2;
    stim[60] = 13'h1403;
    stim[61] = 13'h0a26;
    stim[62] = 13'h1a7e;
    stim[63] = 13'h02d6;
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
      expv[0] = 2'hx;
      expv[1] = 2'hx;
      expv[2] = 2'h3;
      expv[3] = 2'h1;
      expv[4] = 2'h3;
      expv[5] = 2'h0;
      expv[6] = 2'h1;
      expv[7] = 2'h1;
      expv[8] = 2'h1;
      expv[9] = 2'h0;
      expv[10] = 2'h1;
      expv[11] = 2'h3;
      expv[12] = 2'h2;
      expv[13] = 2'h3;
      expv[14] = 2'h1;
      expv[15] = 2'h0;
      expv[16] = 2'h3;
      expv[17] = 2'h0;
      expv[18] = 2'h1;
      expv[19] = 2'h1;
      expv[20] = 2'h1;
      expv[21] = 2'h0;
      expv[22] = 2'h0;
      expv[23] = 2'h3;
      expv[24] = 2'h3;
      expv[25] = 2'h0;
      expv[26] = 2'h1;
      expv[27] = 2'h1;
      expv[28] = 2'h3;
      expv[29] = 2'h0;
      expv[30] = 2'h1;
      expv[31] = 2'h1;
      expv[32] = 2'h1;
      expv[33] = 2'h1;
      expv[34] = 2'h1;
      expv[35] = 2'h1;
      expv[36] = 2'h3;
      expv[37] = 2'h3;
      expv[38] = 2'h3;
      expv[39] = 2'h1;
      expv[40] = 2'h1;
      expv[41] = 2'h1;
      expv[42] = 2'h1;
      expv[43] = 2'h1;
      expv[44] = 2'h1;
      expv[45] = 2'h3;
      expv[46] = 2'h1;
      expv[47] = 2'h1;
      expv[48] = 2'h1;
      expv[49] = 2'h1;
      expv[50] = 2'h3;
      expv[51] = 2'h1;
      expv[52] = 2'h2;
      expv[53] = 2'h3;
      expv[54] = 2'h1;
      expv[55] = 2'h1;
      expv[56] = 2'h3;
      expv[57] = 2'h3;
      expv[58] = 2'h0;
      expv[59] = 2'h2;
      expv[60] = 2'h3;
      expv[61] = 2'h1;
      expv[62] = 2'h1;
      expv[63] = 2'h0;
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
