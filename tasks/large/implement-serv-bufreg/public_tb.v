// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 17;
  localparam OW = 67;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_bufreg dut (
    .i_clk(clk),
    .i_cnt0(in_vec[16:16]),
    .i_cnt1(in_vec[15:15]),
    .i_cnt_done(in_vec[14:14]),
    .i_en(in_vec[13:13]),
    .i_init(in_vec[12:12]),
    .i_mdu_op(in_vec[11:11]),
    .i_rs1_en(in_vec[10:10]),
    .i_imm_en(in_vec[9:9]),
    .i_clr_lsb(in_vec[8:8]),
    .i_shift_op(in_vec[7:7]),
    .i_right_shift_op(in_vec[6:6]),
    .i_shamt(in_vec[5:3]),
    .i_sh_signed(in_vec[2:2]),
    .i_rs1(in_vec[1:1]),
    .i_imm(in_vec[0:0]),
    .o_lsb(out_vec[66:65]),
    .o_q(out_vec[64:64]),
    .o_dbus_adr(out_vec[63:32]),
    .o_ext_rs1(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 17'h1a75c;
    stim[1] = 17'h18657;
    stim[2] = 17'h0bf1a;
    stim[3] = 17'h0c2c0;
    stim[4] = 17'h1d02e;
    stim[5] = 17'h0cbb3;
    stim[6] = 17'h03648;
    stim[7] = 17'h104fd;
    stim[8] = 17'h0517c;
    stim[9] = 17'h072db;
    stim[10] = 17'h066a8;
    stim[11] = 17'h02f07;
    stim[12] = 17'h194ee;
    stim[13] = 17'h0ca85;
    stim[14] = 17'h1c2dc;
    stim[15] = 17'h0f81c;
    stim[16] = 17'h185d1;
    stim[17] = 17'h1b054;
    stim[18] = 17'h14f26;
    stim[19] = 17'h07ba1;
    stim[20] = 17'h0d805;
    stim[21] = 17'h12068;
    stim[22] = 17'h1a8e0;
    stim[23] = 17'h1f5b1;
    stim[24] = 17'h1c790;
    stim[25] = 17'h05192;
    stim[26] = 17'h10fb6;
    stim[27] = 17'h01277;
    stim[28] = 17'h13d3e;
    stim[29] = 17'h0cbc6;
    stim[30] = 17'h109bd;
    stim[31] = 17'h0868d;
    stim[32] = 17'h1ba8f;
    stim[33] = 17'h19899;
    stim[34] = 17'h0d0bb;
    stim[35] = 17'h1fb88;
    stim[36] = 17'h079ad;
    stim[37] = 17'h0b476;
    stim[38] = 17'h0dc3f;
    stim[39] = 17'h0f710;
    stim[40] = 17'h1c1bc;
    stim[41] = 17'h0ee73;
    stim[42] = 17'h15eb4;
    stim[43] = 17'h0147b;
    stim[44] = 17'h1810d;
    stim[45] = 17'h1294f;
    stim[46] = 17'h09460;
    stim[47] = 17'h050e5;
    stim[48] = 17'h1a2af;
    stim[49] = 17'h007af;
    stim[50] = 17'h065ac;
    stim[51] = 17'h19a06;
    stim[52] = 17'h1a7cd;
    stim[53] = 17'h0bc87;
    stim[54] = 17'h1ef3d;
    stim[55] = 17'h195e0;
    stim[56] = 17'h1a842;
    stim[57] = 17'h1b916;
    stim[58] = 17'h1266f;
    stim[59] = 17'h05e23;
    stim[60] = 17'h0cce7;
    stim[61] = 17'h00d2a;
    stim[62] = 17'h13beb;
    stim[63] = 17'h1f208;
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
      expv[0] = 67'hxxxxxxxxxxxxxxxxx;
      expv[1] = 67'hxxxxxxxxxxxxxxxxx;
      expv[2] = 67'hxxxxxxxxxxxxxxxxx;
      expv[3] = 67'hxxxxxxxxxxxxxxxxx;
      expv[4] = 67'hxxxxxxxxxxxxxxxxx;
      expv[5] = 67'h2xxxxxxxxxxxxxxxx;
      expv[6] = 67'h3xxxxxxxxxxxxxxxx;
      expv[7] = 67'h2xxxxxxxxxxxxxxxx;
      expv[8] = 67'h2xxxxxxxxxxxxxxxx;
      expv[9] = 67'h3xxxxxxxxxxxxxxxx;
      expv[10] = 67'h3xxxxxxxxxxxxxxxx;
      expv[11] = 67'hx5xxxxxxx5xxxxxxx;
      expv[12] = 67'hx2xxxxxxx2xxxxxxx;
      expv[13] = 67'hx2xxxxxxx2xxxxxxx;
      expv[14] = 67'hx2xxxxxxx2xxxxxxx;
      expv[15] = 67'hx2xxxxxxx2xxxxxxx;
      expv[16] = 67'h01xxxxxxx1xxxxxxx;
      expv[17] = 67'h01xxxxxxx1xxxxxxx;
      expv[18] = 67'h00xxxxxxx0xxxxxxx;
      expv[19] = 67'h00xxxxxxx0xxxxxxx;
      expv[20] = 67'h085xxxxxx85xxxxxx;
      expv[21] = 67'h085xxxxxx85xxxxxx;
      expv[22] = 67'hx42xxxxxx42xxxxxx;
      expv[23] = 67'hx21xxxxxx21xxxxxx;
      expv[24] = 67'hx10xxxxxx10xxxxxx;
      expv[25] = 67'hx10xxxxxx10xxxxxx;
      expv[26] = 67'hx10xxxxxx10xxxxxx;
      expv[27] = 67'hx10xxxxxx10xxxxxx;
      expv[28] = 67'hx10xxxxxx10xxxxxx;
      expv[29] = 67'h4885xxxxx885xxxxx;
      expv[30] = 67'h4885xxxxx885xxxxx;
      expv[31] = 67'h4885xxxxx885xxxxx;
      expv[32] = 67'h4885xxxxx885xxxxx;
      expv[33] = 67'h6c42xxxxxc42xxxxx;
      expv[34] = 67'h2c42xxxxxc42xxxxx;
      expv[35] = 67'h0c42xxxxxc42xxxxx;
      expv[36] = 67'h0621xxxxx621xxxxx;
      expv[37] = 67'h0310xxxxx310xxxxx;
      expv[38] = 67'h49885xxxx9885xxxx;
      expv[39] = 67'h79885xxxx9885xxxx;
      expv[40] = 67'h24c42xxxx4c42xxxx;
      expv[41] = 67'h34c42xxxx4c42xxxx;
      expv[42] = 67'hx2621xxxx2621xxxx;
      expv[43] = 67'hx2621xxxx2621xxxx;
      expv[44] = 67'hx2621xxxx2621xxxx;
      expv[45] = 67'hx2621xxxx2621xxxx;
      expv[46] = 67'hx1310xxxx1310xxxx;
      expv[47] = 67'hx1310xxxx1310xxxx;
      expv[48] = 67'hx1310xxxx1310xxxx;
      expv[49] = 67'hx09885xxx09885xxx;
      expv[50] = 67'hx09885xxx09885xxx;
      expv[51] = 67'hx04c42xxx04c42xxx;
      expv[52] = 67'hx04c42xxx04c42xxx;
      expv[53] = 67'hx02621xxx02621xxx;
      expv[54] = 67'hx81310xxx81310xxx;
      expv[55] = 67'hxc09885xxc09885xx;
      expv[56] = 67'hxc09885xxc09885xx;
      expv[57] = 67'hx604c42xx604c42xx;
      expv[58] = 67'hx302621xx302621xx;
      expv[59] = 67'hx181310xx181310xx;
      expv[60] = 67'hx181310xx181310xx;
      expv[61] = 67'hx181310xx181310xx;
      expv[62] = 67'hx181310xx181310xx;
      expv[63] = 67'hx0c09885x0c09885x;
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
