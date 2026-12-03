// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 37;
  localparam OW = 17;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_immdec dut (
    .i_clk(clk),
    .i_cnt_en(in_vec[36:36]),
    .i_cnt_done(in_vec[35:35]),
    .i_immdec_en(in_vec[34:31]),
    .i_csr_imm_en(in_vec[30:30]),
    .i_ctrl(in_vec[29:26]),
    .i_wb_en(in_vec[25:25]),
    .i_wb_rdt(in_vec[24:0]),
    .o_rd_addr(out_vec[16:12]),
    .o_rs1_addr(out_vec[11:7]),
    .o_rs2_addr(out_vec[6:2]),
    .o_csr_imm(out_vec[1:1]),
    .o_imm(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 37'h00876fc7bc;
    stim[1] = 37'h0dae2dce31;
    stim[2] = 37'h0058d03fe9;
    stim[3] = 37'h05f094e187;
    stim[4] = 37'h01b5922f10;
    stim[5] = 37'h1080da40f2;
    stim[6] = 37'h108dc54f8e;
    stim[7] = 37'h1971089745;
    stim[8] = 37'h074ac9617f;
    stim[9] = 37'h019d8bc388;
    stim[10] = 37'h15c99a81bc;
    stim[11] = 37'h1b0d660d91;
    stim[12] = 37'h0a35d4eee0;
    stim[13] = 37'h1f43d519d8;
    stim[14] = 37'h115504dc53;
    stim[15] = 37'h0ed6817d03;
    stim[16] = 37'h0582977819;
    stim[17] = 37'h12bf063197;
    stim[18] = 37'h1125d4e58f;
    stim[19] = 37'h067a0dfea4;
    stim[20] = 37'h12c954df25;
    stim[21] = 37'h099513bb67;
    stim[22] = 37'h192fb67618;
    stim[23] = 37'h0eb4068760;
    stim[24] = 37'h08891265db;
    stim[25] = 37'h14e4e79585;
    stim[26] = 37'h02d52e3247;
    stim[27] = 37'h186b89d2e0;
    stim[28] = 37'h1671ce2634;
    stim[29] = 37'h1684f1f4c0;
    stim[30] = 37'h093b930936;
    stim[31] = 37'h0e401d3857;
    stim[32] = 37'h15f98ef4ef;
    stim[33] = 37'h03989133dc;
    stim[34] = 37'h0298fe7813;
    stim[35] = 37'h0748dd7322;
    stim[36] = 37'h0842fd857b;
    stim[37] = 37'h14756636a3;
    stim[38] = 37'h193474882d;
    stim[39] = 37'h01dfce8b85;
    stim[40] = 37'h12126fd1b9;
    stim[41] = 37'h0ec6ee2c2d;
    stim[42] = 37'h0b6eb1eba8;
    stim[43] = 37'h11ce9d1f5d;
    stim[44] = 37'h002858b4b4;
    stim[45] = 37'h1a170b41b3;
    stim[46] = 37'h0b7b86d076;
    stim[47] = 37'h0181cffba4;
    stim[48] = 37'h1cbb019e3c;
    stim[49] = 37'h087adf1623;
    stim[50] = 37'h1914bd3101;
    stim[51] = 37'h126accecc5;
    stim[52] = 37'h0afeeb95ab;
    stim[53] = 37'h1d90480681;
    stim[54] = 37'h0d77c3cb8a;
    stim[55] = 37'h12c7690a7d;
    stim[56] = 37'h114d5cfa36;
    stim[57] = 37'h1a218d7a8f;
    stim[58] = 37'h13d3ba3021;
    stim[59] = 37'h1f8f0bd7e1;
    stim[60] = 37'h1dd37f3e95;
    stim[61] = 37'h095b10922b;
    stim[62] = 37'h17d8df1d6b;
    stim[63] = 37'h1294758db1;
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
      expv[0] = 17'hxxxxx;
      expv[1] = 17'h1c3fb;
      expv[2] = 17'h11738;
      expv[3] = 17'h11738;
      expv[4] = 17'h11739;
      expv[5] = 17'h11738;
      expv[6] = 17'h18738;
      expv[7] = 17'h1c738;
      expv[8] = 17'h1c3ba;
      expv[9] = 17'h1f0af;
      expv[10] = 17'h1f0af;
      expv[11] = 17'h0f82c;
      expv[12] = 17'h0fc54;
      expv[13] = 17'h0fc54;
      expv[14] = 17'h18ca2;
      expv[15] = 17'h18620;
      expv[16] = 17'h03eaf;
      expv[17] = 17'h19c6d;
      expv[18] = 17'h178c7;
      expv[19] = 17'h17c45;
      expv[20] = 17'h04f3d;
      expv[21] = 17'h12f5c;
      expv[22] = 17'h12f5c;
      expv[23] = 17'h18b4d;
      expv[24] = 17'h18b4d;
      expv[25] = 17'h18b4c;
      expv[26] = 17'h1cb4c;
      expv[27] = 17'h1cb4c;
      expv[28] = 17'h00938;
      expv[29] = 17'h0091c;
      expv[30] = 17'h1094d;
      expv[31] = 17'h164e2;
      expv[32] = 17'h164e2;
      expv[33] = 17'h0b260;
      expv[34] = 17'h0b260;
      expv[35] = 17'h0b260;
      expv[36] = 17'h0b260;
      expv[37] = 17'h1b2b3;
      expv[38] = 17'h1b2b2;
      expv[39] = 17'h1b131;
      expv[40] = 17'h055d2;
      expv[41] = 17'h198fa;
      expv[42] = 17'h0d644;
      expv[43] = 17'h085be;
      expv[44] = 17'h1dfa2;
      expv[45] = 17'h1dfa2;
      expv[46] = 17'h130ea;
      expv[47] = 17'h16858;
      expv[48] = 17'h16859;
      expv[49] = 17'h1cf30;
      expv[50] = 17'h03b60;
      expv[51] = 17'h035e2;
      expv[52] = 17'h0561c;
      expv[53] = 17'h0baf2;
      expv[54] = 17'h05570;
      expv[55] = 17'h0a5fa;
      expv[56] = 17'h1d521;
      expv[57] = 17'h1d2a3;
      expv[58] = 17'h1d292;
      expv[59] = 17'h01845;
      expv[60] = 17'h01bfa;
      expv[61] = 17'h15f64;
      expv[62] = 17'h0b910;
      expv[63] = 17'h0548b;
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
