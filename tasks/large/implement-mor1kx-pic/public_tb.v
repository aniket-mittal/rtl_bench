// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 83;
  localparam OW = 97;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_pic dut (
    .clk(clk),
    .rst(in_vec[82:82]),
    .irq_i(in_vec[81:50]),
    .spr_access_i(in_vec[49:49]),
    .spr_we_i(in_vec[48:48]),
    .spr_addr_i(in_vec[47:32]),
    .spr_dat_i(in_vec[31:0]),
    .spr_picmr_o(out_vec[96:65]),
    .spr_picsr_o(out_vec[64:33]),
    .spr_bus_ack(out_vec[32:32]),
    .spr_dat_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 83'h4f9c350fe41ff44107b77;
    stim[1] = 83'h526c1589f9c61c24bd9e3;
    stim[2] = 83'h0b4be205ce0e131562efd;
    stim[3] = 83'h0a67efcf1a79fbde5e47a;
    stim[4] = 83'h121294ea1b96fe71287c6;
    stim[5] = 83'h19986ae971af913b82b5d;
    stim[6] = 83'h26be0152517421fd1cf5d;
    stim[7] = 83'h221130a6548c3763ba7c2;
    stim[8] = 83'h0f5291680565a3e1d29d4;
    stim[9] = 83'h12d00a944bd870dc17ffb;
    stim[10] = 83'h309d68330169618ba1b49;
    stim[11] = 83'h2ec1eff34302d06ee4488;
    stim[12] = 83'h11f865cd40abf5f474dbe;
    stim[13] = 83'h08312d0e6d3e499c1ed13;
    stim[14] = 83'h0ba7cc1b2228de996d6ca;
    stim[15] = 83'h39b4a42978f978c2516df;
    stim[16] = 83'h21023f772483d150f8242;
    stim[17] = 83'h0b0b726a86d6ceb648104;
    stim[18] = 83'h06dc08a3c7bf3e89888a0;
    stim[19] = 83'h2eb1b04959fffd928ed09;
    stim[20] = 83'h2246bff10c5c74b8814f3;
    stim[21] = 83'h021ef7b535a88e85b34ed;
    stim[22] = 83'h1d6280a4d67626dd84b7b;
    stim[23] = 83'h29520411265dfc2c4db2b;
    stim[24] = 83'h28506089c6fb524b59ef9;
    stim[25] = 83'h334596675da423dcd7f08;
    stim[26] = 83'h34359ccff2aa94d76338c;
    stim[27] = 83'h07c03cc99dba09538d307;
    stim[28] = 83'h3f2c3f43643d5c8aec217;
    stim[29] = 83'h237f5fc4e84b6153ec829;
    stim[30] = 83'h2528501e6d4a1f89fa461;
    stim[31] = 83'h225b4e90426ce4bb43ce1;
    stim[32] = 83'h3d3034a5b66c09401d893;
    stim[33] = 83'h17570f562f3cefa4c4d8f;
    stim[34] = 83'h30008bf13f89a46c26f16;
    stim[35] = 83'h0e3e0ef7262f55332c39f;
    stim[36] = 83'h2e3bbdb792f21aa21d817;
    stim[37] = 83'h140a411329f40c2fca25f;
    stim[38] = 83'h1eab97a6e22a58d03d8ae;
    stim[39] = 83'h2f448252e7fb9687652ba;
    stim[40] = 83'h3ae4f0d59eee049b2c50e;
    stim[41] = 83'h0fcc8b60cf5fdec9c0653;
    stim[42] = 83'h0d8596f4eeff37be0b848;
    stim[43] = 83'h323ce1d27ea1b7d173e70;
    stim[44] = 83'h07019ae589e0ab01885c6;
    stim[45] = 83'h274e39b29d254d184bdbf;
    stim[46] = 83'h221c3ec84628cc16e65bc;
    stim[47] = 83'h2f3e45b655aa81d4f8892;
    stim[48] = 83'h060379c106e5382011399;
    stim[49] = 83'h04b4f5dc6e61018110f09;
    stim[50] = 83'h2d6663772fe3a1c99cef5;
    stim[51] = 83'h001b3fb007ee706515b7e;
    stim[52] = 83'h3ab0bfb16d7958d2eced3;
    stim[53] = 83'h21407616e99b3ca502df2;
    stim[54] = 83'h202472114385012581ce0;
    stim[55] = 83'h1ac3420ff65c8e4e04446;
    stim[56] = 83'h3e3246c5f27ad727373ad;
    stim[57] = 83'h1d607d33fe8eb1dab3e8a;
    stim[58] = 83'h0bf0215063aa85b48a5ed;
    stim[59] = 83'h22cf80ecccac3d5dd068a;
    stim[60] = 83'h218774117897529a4f303;
    stim[61] = 83'h0d6b8765674220babdfab;
    stim[62] = 83'h1b42a76b9d2fd13f0690b;
    stim[63] = 83'h2147015ccbb5da3820962;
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
      expv[0] = 97'hxxxxxxxxxxxxxxxxx00000000;
      expv[1] = 97'h0000000000000000100000000;
      expv[2] = 97'h0000000000000000000000000;
      expv[3] = 97'h0000000000000000000000000;
      expv[4] = 97'h0000000000000000000000000;
      expv[5] = 97'h0000000000000000100000000;
      expv[6] = 97'h0000000000000000000000000;
      expv[7] = 97'h0000000000000000000000000;
      expv[8] = 97'h0000000000000000000000000;
      expv[9] = 97'h0000000000000000000000000;
      expv[10] = 97'h0000000000000000000000000;
      expv[11] = 97'h0000000000000000000000000;
      expv[12] = 97'h0000000000000000000000000;
      expv[13] = 97'h0000000000000000100000000;
      expv[14] = 97'h0000000000000000100000000;
      expv[15] = 97'h0000000000000000100000000;
      expv[16] = 97'h0000000000000000100000000;
      expv[17] = 97'h0000000000000000000000000;
      expv[18] = 97'h0000000000000000000000000;
      expv[19] = 97'h0000000000000000000000000;
      expv[20] = 97'h0000000000000000000000000;
      expv[21] = 97'h0000000000000000100000000;
      expv[22] = 97'h0000000000000000000000000;
      expv[23] = 97'h0000000000000000100000000;
      expv[24] = 97'h0000000000000000000000000;
      expv[25] = 97'h0000000000000000000000000;
      expv[26] = 97'h0000000000000000100000000;
      expv[27] = 97'h0000000000000000000000000;
      expv[28] = 97'h0000000000000000100000000;
      expv[29] = 97'h0000000000000000100000000;
      expv[30] = 97'h0000000000000000100000000;
      expv[31] = 97'h0000000000000000000000000;
      expv[32] = 97'h0000000000000000100000000;
      expv[33] = 97'h0000000000000000100000000;
      expv[34] = 97'h0000000000000000100000000;
      expv[35] = 97'h0000000000000000100000000;
      expv[36] = 97'h0000000000000000000000000;
      expv[37] = 97'h0000000000000000100000000;
      expv[38] = 97'h0000000000000000100000000;
      expv[39] = 97'h0000000000000000100000000;
      expv[40] = 97'h0000000000000000000000000;
      expv[41] = 97'h0000000000000000000000000;
      expv[42] = 97'h0000000000000000100000000;
      expv[43] = 97'h0000000000000000100000000;
      expv[44] = 97'h0000000000000000000000000;
      expv[45] = 97'h0000000000000000000000000;
      expv[46] = 97'h0000000000000000000000000;
      expv[47] = 97'h0000000000000000000000000;
      expv[48] = 97'h0000000000000000000000000;
      expv[49] = 97'h0000000000000000100000000;
      expv[50] = 97'h0000000000000000100000000;
      expv[51] = 97'h0000000000000000000000000;
      expv[52] = 97'h0000000000000000100000000;
      expv[53] = 97'h0000000000000000100000000;
      expv[54] = 97'h0000000000000000000000000;
      expv[55] = 97'h0000000000000000100000000;
      expv[56] = 97'h0000000000000000100000000;
      expv[57] = 97'h0000000000000000100000000;
      expv[58] = 97'h0000000000000000100000000;
      expv[59] = 97'h0000000000000000000000000;
      expv[60] = 97'h0000000000000000100000000;
      expv[61] = 97'h0000000000000000100000000;
      expv[62] = 97'h0000000000000000000000000;
      expv[63] = 97'h0000000000000000000000000;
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
