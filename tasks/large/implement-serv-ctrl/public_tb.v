// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 15;
  localparam OW = 34;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_ctrl dut (
    .clk(clk),
    .i_rst(in_vec[14:14]),
    .i_pc_en(in_vec[13:13]),
    .i_cnt12to31(in_vec[12:12]),
    .i_cnt0(in_vec[11:11]),
    .i_cnt1(in_vec[10:10]),
    .i_cnt2(in_vec[9:9]),
    .i_jump(in_vec[8:8]),
    .i_jal_or_jalr(in_vec[7:7]),
    .i_utype(in_vec[6:6]),
    .i_pc_rel(in_vec[5:5]),
    .i_trap(in_vec[4:4]),
    .i_iscomp(in_vec[3:3]),
    .i_imm(in_vec[2:2]),
    .i_buf(in_vec[1:1]),
    .i_csr_pc(in_vec[0:0]),
    .o_rd(out_vec[33:33]),
    .o_bad_pc(out_vec[32:32]),
    .o_ibus_adr(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 15'h5e76;
    stim[1] = 15'h71dc;
    stim[2] = 15'h291f;
    stim[3] = 15'h149a;
    stim[4] = 15'h16d5;
    stim[5] = 15'h078e;
    stim[6] = 15'h6b33;
    stim[7] = 15'h04f7;
    stim[8] = 15'h036c;
    stim[9] = 15'h1155;
    stim[10] = 15'h366c;
    stim[11] = 15'h7e92;
    stim[12] = 15'h2be3;
    stim[13] = 15'h0318;
    stim[14] = 15'h0b53;
    stim[15] = 15'h0b59;
    stim[16] = 15'h167c;
    stim[17] = 15'h1478;
    stim[18] = 15'h3922;
    stim[19] = 15'h2bf1;
    stim[20] = 15'h2bd1;
    stim[21] = 15'h35b8;
    stim[22] = 15'h2c93;
    stim[23] = 15'h17dc;
    stim[24] = 15'h03ce;
    stim[25] = 15'h2e1e;
    stim[26] = 15'h30fe;
    stim[27] = 15'h1ff8;
    stim[28] = 15'h25ed;
    stim[29] = 15'h3f31;
    stim[30] = 15'h1218;
    stim[31] = 15'h2eac;
    stim[32] = 15'h3def;
    stim[33] = 15'h3aac;
    stim[34] = 15'h3264;
    stim[35] = 15'h03e4;
    stim[36] = 15'h0ffb;
    stim[37] = 15'h25a9;
    stim[38] = 15'h1ef8;
    stim[39] = 15'h3d66;
    stim[40] = 15'h302a;
    stim[41] = 15'h2437;
    stim[42] = 15'h2157;
    stim[43] = 15'h3490;
    stim[44] = 15'h102f;
    stim[45] = 15'h0401;
    stim[46] = 15'h3ce0;
    stim[47] = 15'h2852;
    stim[48] = 15'h2a03;
    stim[49] = 15'h1aa4;
    stim[50] = 15'h215b;
    stim[51] = 15'h1e64;
    stim[52] = 15'h2c42;
    stim[53] = 15'h32ad;
    stim[54] = 15'h2f6f;
    stim[55] = 15'h06d4;
    stim[56] = 15'h1ade;
    stim[57] = 15'h2fe4;
    stim[58] = 15'h3396;
    stim[59] = 15'h0adf;
    stim[60] = 15'h1aaa;
    stim[61] = 15'h3c09;
    stim[62] = 15'h11d8;
    stim[63] = 15'h1188;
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
      expv[0] = 34'h0xxxxxxxx;
      expv[1] = 34'h300000000;
      expv[2] = 34'h000000000;
      expv[3] = 34'h300000000;
      expv[4] = 34'h300000000;
      expv[5] = 34'h300000000;
      expv[6] = 34'h000000000;
      expv[7] = 34'h000000000;
      expv[8] = 34'h000000000;
      expv[9] = 34'h300000000;
      expv[10] = 34'h300000000;
      expv[11] = 34'h280000000;
      expv[12] = 34'h200000000;
      expv[13] = 34'h000000000;
      expv[14] = 34'h000000000;
      expv[15] = 34'h000000000;
      expv[16] = 34'h300000000;
      expv[17] = 34'h000000000;
      expv[18] = 34'h000000000;
      expv[19] = 34'h200000000;
      expv[20] = 34'h200000000;
      expv[21] = 34'h200000000;
      expv[22] = 34'h000000000;
      expv[23] = 34'h300000000;
      expv[24] = 34'h000000000;
      expv[25] = 34'h000000000;
      expv[26] = 34'h300000000;
      expv[27] = 34'h200000000;
      expv[28] = 34'h200000000;
      expv[29] = 34'h000000000;
      expv[30] = 34'h000000000;
      expv[31] = 34'h200000000;
      expv[32] = 34'h280000000;
      expv[33] = 34'h040000000;
      expv[34] = 34'h320000000;
      expv[35] = 34'h290000000;
      expv[36] = 34'h290000000;
      expv[37] = 34'h290000000;
      expv[38] = 34'h248000000;
      expv[39] = 34'h048000000;
      expv[40] = 34'h124000000;
      expv[41] = 34'h112000000;
      expv[42] = 34'h009000000;
      expv[43] = 34'h084800000;
      expv[44] = 34'h142400000;
      expv[45] = 34'h042400000;
      expv[46] = 34'h042400000;
      expv[47] = 34'h021200000;
      expv[48] = 34'h010900000;
      expv[49] = 34'h288480000;
      expv[50] = 34'h088480000;
      expv[51] = 34'h0c4240000;
      expv[52] = 34'h0c4240000;
      expv[53] = 34'h062120000;
      expv[54] = 34'h031090000;
      expv[55] = 34'h218848000;
      expv[56] = 34'h018848000;
      expv[57] = 34'h218848000;
      expv[58] = 34'h30c424000;
      expv[59] = 34'h006212000;
      expv[60] = 34'h006212000;
      expv[61] = 34'h006212000;
      expv[62] = 34'h083109000;
      expv[63] = 34'h083109000;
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
