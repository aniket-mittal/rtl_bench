// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 46;
  localparam OW = 35;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_bufreg2 dut (
    .i_clk(clk),
    .i_en(in_vec[45:45]),
    .i_init(in_vec[44:44]),
    .i_cnt7(in_vec[43:43]),
    .i_cnt_done(in_vec[42:42]),
    .i_sh_right(in_vec[41:41]),
    .i_lsb(in_vec[40:39]),
    .i_bytecnt(in_vec[38:37]),
    .i_op_b_sel(in_vec[36:36]),
    .i_shift_op(in_vec[35:35]),
    .i_rs2(in_vec[34:34]),
    .i_imm(in_vec[33:33]),
    .i_load(in_vec[32:32]),
    .i_dat(in_vec[31:0]),
    .o_sh_done(out_vec[34:34]),
    .o_op_b(out_vec[33:33]),
    .o_q(out_vec[32:32]),
    .o_dat(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 46'h1b370b80d8ff;
    stim[1] = 46'h0e4c6a768f14;
    stim[2] = 46'h2a0dc3567d46;
    stim[3] = 46'h393f829074ed;
    stim[4] = 46'h05b0376a9d61;
    stim[5] = 46'h057f517d3bb0;
    stim[6] = 46'h0a529f092648;
    stim[7] = 46'h3c98a4ecc72f;
    stim[8] = 46'h2a05a563b8a0;
    stim[9] = 46'h2162c7761960;
    stim[10] = 46'h16df601ff53e;
    stim[11] = 46'h14422bbfe99b;
    stim[12] = 46'h23e95f6cb853;
    stim[13] = 46'h09bc876af9b9;
    stim[14] = 46'h34ded3d2f6be;
    stim[15] = 46'h019de08c31b7;
    stim[16] = 46'h072489887593;
    stim[17] = 46'h25248bcd71e3;
    stim[18] = 46'h30a57dcca618;
    stim[19] = 46'h1d83d2850eb5;
    stim[20] = 46'h060671bf3497;
    stim[21] = 46'h0dad33be556f;
    stim[22] = 46'h1ab938ad45ec;
    stim[23] = 46'h291bd340f255;
    stim[24] = 46'h1e289a810eaf;
    stim[25] = 46'h0c64e07d4878;
    stim[26] = 46'h07ed4a75f8b3;
    stim[27] = 46'h3ec7ca511012;
    stim[28] = 46'h114eed8b6efb;
    stim[29] = 46'h200cead8ab7d;
    stim[30] = 46'h026df44fa756;
    stim[31] = 46'h12a456fc0d9f;
    stim[32] = 46'h37825ff55ff0;
    stim[33] = 46'h2b096de26b11;
    stim[34] = 46'h322dbef05697;
    stim[35] = 46'h1f0aa432aed3;
    stim[36] = 46'h28c55181f55e;
    stim[37] = 46'h18d65f7dd66d;
    stim[38] = 46'h05aea9aff7b0;
    stim[39] = 46'h016490ed60cb;
    stim[40] = 46'h0da0b0bd899a;
    stim[41] = 46'h25c5dde73d11;
    stim[42] = 46'h09668fee6bbf;
    stim[43] = 46'h0bb900d6d28b;
    stim[44] = 46'h2d2ff3da0ab3;
    stim[45] = 46'h08108b81e123;
    stim[46] = 46'h3046d34fa34a;
    stim[47] = 46'h355419536723;
    stim[48] = 46'h08b2527f4555;
    stim[49] = 46'h2625b015a6c0;
    stim[50] = 46'h1024a45b492c;
    stim[51] = 46'h3bd55d28674a;
    stim[52] = 46'h08a2dc6252ad;
    stim[53] = 46'h3ef6cbf47319;
    stim[54] = 46'h3d54fe525634;
    stim[55] = 46'h07cf6bc8c6a9;
    stim[56] = 46'h2ac00865b9c7;
    stim[57] = 46'h311e91f4241d;
    stim[58] = 46'h212fdada5fa4;
    stim[59] = 46'h074c458fa825;
    stim[60] = 46'h0836864d827f;
    stim[61] = 46'h1d5214e5e29b;
    stim[62] = 46'h28b178fe7b83;
    stim[63] = 46'h1c896304674c;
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
      expv[0] = 35'hxxxxxxxxx;
      expv[1] = 35'h10b80d8ff;
      expv[2] = 35'h10a80d8ff;
      expv[3] = 35'h6c3567d46;
      expv[4] = 35'h0829074ed;
      expv[5] = 35'h2829074ed;
      expv[6] = 35'h4517d3bb0;
      expv[7] = 35'h5517d3bb0;
      expv[8] = 35'h008be9dd8;
      expv[9] = 35'h3a563b8a0;
      expv[10] = 35'h6a563b8a0;
      expv[11] = 35'h6601ff53e;
      expv[12] = 35'h0601ff53e;
      expv[13] = 35'h35f6cb853;
      expv[14] = 35'h29e6cb853;
      expv[15] = 35'h29e6cb853;
      expv[16] = 35'h4e08c31b7;
      expv[17] = 35'h4e08c31b7;
      expv[18] = 35'h4704618db;
      expv[19] = 35'h77dcca618;
      expv[20] = 35'h7d2850eb5;
      expv[21] = 35'h0d2850eb5;
      expv[22] = 35'h133be556f;
      expv[23] = 35'h538ad45ec;
      expv[24] = 35'h1d340f255;
      expv[25] = 35'h55240f255;
      expv[26] = 35'h05240f255;
      expv[27] = 35'h64a75f8b3;
      expv[28] = 35'h7ca511012;
      expv[29] = 35'h0ca511012;
      expv[30] = 35'h049511012;
      expv[31] = 35'h5f44fa756;
      expv[32] = 35'h6f44fa756;
      expv[33] = 35'h5fa27d3ab;
      expv[34] = 35'h56de26b11;
      expv[35] = 35'h6bef05697;
      expv[36] = 35'h4fdf05697;
      expv[37] = 35'h75181f55e;
      expv[38] = 35'h35181f55e;
      expv[39] = 35'h19081f55e;
      expv[40] = 35'h09081f55e;
      expv[41] = 35'h09081f55e;
      expv[42] = 35'h7dde73d11;
      expv[43] = 35'h1dde73d11;
      expv[44] = 35'h600d6d28b;
      expv[45] = 35'h5f3da0ab3;
      expv[46] = 35'h7f3da0ab3;
      expv[47] = 35'h7f9ed0559;
      expv[48] = 35'h5f9ed0559;
      expv[49] = 35'h5f9ed0559;
      expv[50] = 35'h0b015a6c0;
      expv[51] = 35'h2b015a6c0;
      expv[52] = 35'h75d28674a;
      expv[53] = 35'h75d28674a;
      expv[54] = 35'h65d28674a;
      expv[55] = 35'h35d28674a;
      expv[56] = 35'h46bc8c6a9;
      expv[57] = 35'h235e46354;
      expv[58] = 35'h29af231aa;
      expv[59] = 35'h0dada5fa4;
      expv[60] = 35'h659da5fa4;
      expv[61] = 35'h459da5fa4;
      expv[62] = 35'h559da5fa4;
      expv[63] = 35'h578fe7b83;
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
