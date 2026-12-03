// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 50;
  localparam OW = 64;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_rf_espresso dut (
    .clk(clk),
    .rst(in_vec[49:49]),
    .rfd_adr_i(in_vec[48:44]),
    .rfa_adr_i(in_vec[43:39]),
    .rfb_adr_i(in_vec[38:34]),
    .rf_we_i(in_vec[33:33]),
    .rf_re_i(in_vec[32:32]),
    .result_i(in_vec[31:0]),
    .rfa_o(out_vec[63:32]),
    .rfb_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 50'h32f0573580029;
    stim[1] = 50'h238f6fdc9aba6;
    stim[2] = 50'h0aace96cb2149;
    stim[3] = 50'h0b220eee3a81c;
    stim[4] = 50'h169e538ad4567;
    stim[5] = 50'h122f8a7372d2e;
    stim[6] = 50'h042ee2755c0d0;
    stim[7] = 50'h1a116c7d6b28b;
    stim[8] = 50'h12339c7aacfee;
    stim[9] = 50'h11a1571742d4b;
    stim[10] = 50'h1a775a7cd5e9d;
    stim[11] = 50'h0bb221966932d;
    stim[12] = 50'h0141b307b7ef6;
    stim[13] = 50'h1fe4f6ddf06d1;
    stim[14] = 50'h0054670156e37;
    stim[15] = 50'h10e1dd0320953;
    stim[16] = 50'h0797fea0da731;
    stim[17] = 50'h149d06c4927f9;
    stim[18] = 50'h089b8a978c005;
    stim[19] = 50'h1902051ae3dd0;
    stim[20] = 50'h1c4c451357359;
    stim[21] = 50'h148ff5dc60ccd;
    stim[22] = 50'h07159638d2892;
    stim[23] = 50'h112aad365deaf;
    stim[24] = 50'h11b8a3c8adadf;
    stim[25] = 50'h18bb6a91776cd;
    stim[26] = 50'h1f2def1e33467;
    stim[27] = 50'h00d1a5ba08196;
    stim[28] = 50'h1679931ae1eec;
    stim[29] = 50'h0b34f5d7fc30a;
    stim[30] = 50'h140f919f2f661;
    stim[31] = 50'h1bfcf47c44750;
    stim[32] = 50'h178950b3d70f5;
    stim[33] = 50'h1454d942eb01c;
    stim[34] = 50'h04f608bd3b205;
    stim[35] = 50'h1e0ad764da245;
    stim[36] = 50'h05a8e21a5a42c;
    stim[37] = 50'h1f3e8971f007d;
    stim[38] = 50'h14d6392b5d0eb;
    stim[39] = 50'h16d977bbae693;
    stim[40] = 50'h053b7dca9358b;
    stim[41] = 50'h001d22665a509;
    stim[42] = 50'h361accc636ce2;
    stim[43] = 50'h0d0f98fcb54a7;
    stim[44] = 50'h0f14911edcc7f;
    stim[45] = 50'h00bb3fcc00894;
    stim[46] = 50'h0e5ef695b7d6a;
    stim[47] = 50'h0deb5ad5f95c7;
    stim[48] = 50'h0a8eec9f8cb90;
    stim[49] = 50'h01215cbbba728;
    stim[50] = 50'h0476c1f37e7fa;
    stim[51] = 50'h0364655638e57;
    stim[52] = 50'h02d96320375d8;
    stim[53] = 50'h1c93d24bf24d9;
    stim[54] = 50'h11f1c995e2f9a;
    stim[55] = 50'h17fd9cf323d29;
    stim[56] = 50'h0b35e8e933811;
    stim[57] = 50'h01ac90ae1e86f;
    stim[58] = 50'h1e996e7f88917;
    stim[59] = 50'h145f3ed4f64b1;
    stim[60] = 50'h0369246f38ee0;
    stim[61] = 50'h00f0f076bcdb2;
    stim[62] = 50'h08d9a7752370e;
    stim[63] = 50'h1a1cb2cfeca35;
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
      expv[0] = 64'hxxxxxxxxxxxxxxxx;
      expv[1] = 64'h0000000000000000;
      expv[2] = 64'h0000000000000000;
      expv[3] = 64'hxxxxxxxxxxxxxxxx;
      expv[4] = 64'hxxxxxxxxxxxxxxxx;
      expv[5] = 64'hxxxxxxxxxxxxxxxx;
      expv[6] = 64'hxxxxxxxxxxxxxxxx;
      expv[7] = 64'hxxxxxxxxxxxxxxxx;
      expv[8] = 64'hxxxxxxxxxxxxxxxx;
      expv[9] = 64'hxxxxxxxxxxxxxxxx;
      expv[10] = 64'hxxxxxxxxxxxxxxxx;
      expv[11] = 64'hxxxxxxxxxxxxxxxx;
      expv[12] = 64'hxxxxxxxxxxxxxxxx;
      expv[13] = 64'hxxxxxxxxxxxxxxxx;
      expv[14] = 64'hxxxxxxxxxxxxxxxx;
      expv[15] = 64'hxxxxxxxxxxxxxxxx;
      expv[16] = 64'hxxxxxxxxxxxxxxxx;
      expv[17] = 64'hxxxxxxxx6ddf06d1;
      expv[18] = 64'hxxxxxxxx6ddf06d1;
      expv[19] = 64'hxxxxxxxx6ddf06d1;
      expv[20] = 64'hxxxxxxxx6ddf06d1;
      expv[21] = 64'hxxxxxxxx6ddf06d1;
      expv[22] = 64'hxxxxxxxx6ddf06d1;
      expv[23] = 64'hxxxxxxxxxxxxxxxx;
      expv[24] = 64'hxxxxxxxxxxxxxxxx;
      expv[25] = 64'hxxxxxxxxxxxxxxxx;
      expv[26] = 64'hxxxxxxxxxxxxxxxx;
      expv[27] = 64'hxxxxxxxxxxxxxxxx;
      expv[28] = 64'hxxxxxxxxxxxxxxxx;
      expv[29] = 64'hxxxxxxxxxxxxxxxx;
      expv[30] = 64'hxxxxxxxxxxxxxxxx;
      expv[31] = 64'h307b7ef6xxxxxxxx;
      expv[32] = 64'hf1e33467xxxxxxxx;
      expv[33] = 64'h3c8adadfxxxxxxxx;
      expv[34] = 64'h96cb2149xxxxxxxx;
      expv[35] = 64'h96cb2149xxxxxxxx;
      expv[36] = 64'h307b7ef65d7fc30a;
      expv[37] = 64'h307b7ef65d7fc30a;
      expv[38] = 64'h307b7ef65d7fc30a;
      expv[39] = 64'hc7d6b28ba91776cd;
      expv[40] = 64'h47c4475021a5a42c;
      expv[41] = 64'hea0da731xxxxxxxx;
      expv[42] = 64'hea0da731xxxxxxxx;
      expv[43] = 64'h0000000000000000;
      expv[44] = 64'h307b7ef6xxxxxxxx;
      expv[45] = 64'hxxxxxxxxxxxxxxxx;
      expv[46] = 64'hxxxxxxxxxxxxxxxx;
      expv[47] = 64'h5d7fc30a47c44750;
      expv[48] = 64'hxxxxxxxxxxxxxxxx;
      expv[49] = 64'hxxxxxxxxxxxxxxxx;
      expv[50] = 64'h2755c0d0dca9358b;
      expv[51] = 64'h2755c0d0dca9358b;
      expv[52] = 64'h2755c0d0dca9358b;
      expv[53] = 64'h2755c0d0dca9358b;
      expv[54] = 64'hxxxxxxxxxxxxxxxx;
      expv[55] = 64'hxxxxxxxxxxxxxxxx;
      expv[56] = 64'hf1e334677bbae693;
      expv[57] = 64'hf1e334677bbae693;
      expv[58] = 64'hxxxxxxxxxxxxxxxx;
      expv[59] = 64'hxxxxxxxxxxxxxxxx;
      expv[60] = 64'h8e933811xxxxxxxx;
      expv[61] = 64'h8e933811xxxxxxxx;
      expv[62] = 64'he7f8891746f38ee0;
      expv[63] = 64'he7f8891746f38ee0;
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
