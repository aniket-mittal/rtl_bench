// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 33;
  localparam OW = 33;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_compdec dut (
    .i_clk(clk),
    .i_instr(in_vec[32:1]),
    .i_ack(in_vec[0:0]),
    .o_instr(out_vec[32:1]),
    .o_iscomp(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 33'h1d681e69b;
    stim[1] = 33'h02cfafd81;
    stim[2] = 33'h0ad8c8737;
    stim[3] = 33'h0021a3d30;
    stim[4] = 33'h11c13fec5;
    stim[5] = 33'h16f741c49;
    stim[6] = 33'h10eff589e;
    stim[7] = 33'h05d22b078;
    stim[8] = 33'h0eaff713b;
    stim[9] = 33'h0e1835d00;
    stim[10] = 33'h00c3206ee;
    stim[11] = 33'h0eb8629f0;
    stim[12] = 33'h153feb73c;
    stim[13] = 33'h12e5ef36c;
    stim[14] = 33'h15a79a059;
    stim[15] = 33'h117d05225;
    stim[16] = 33'h0350d9e8a;
    stim[17] = 33'h08d273211;
    stim[18] = 33'h1ca0f5eb8;
    stim[19] = 33'h095494205;
    stim[20] = 33'h19fec2c67;
    stim[21] = 33'h17f49ee41;
    stim[22] = 33'h1d1aecb0a;
    stim[23] = 33'h1ba4a1c8c;
    stim[24] = 33'h0fd908f96;
    stim[25] = 33'h087977f38;
    stim[26] = 33'h031e15019;
    stim[27] = 33'h169026809;
    stim[28] = 33'h194503579;
    stim[29] = 33'h026bb5a84;
    stim[30] = 33'h0dfe5adb6;
    stim[31] = 33'h0276472b1;
    stim[32] = 33'h041ba0a45;
    stim[33] = 33'h1b54c22ec;
    stim[34] = 33'h08e267c4a;
    stim[35] = 33'h0d52c5df2;
    stim[36] = 33'h17b9a615a;
    stim[37] = 33'h1431aba05;
    stim[38] = 33'h101ab4b5c;
    stim[39] = 33'h10ab684df;
    stim[40] = 33'h128106dff;
    stim[41] = 33'h19ed3b618;
    stim[42] = 33'h163fdb054;
    stim[43] = 33'h1de8a8c5c;
    stim[44] = 33'h0e6ff6caf;
    stim[45] = 33'h195090143;
    stim[46] = 33'h0bb2d6e9e;
    stim[47] = 33'h187beec3c;
    stim[48] = 33'h07a330e0e;
    stim[49] = 33'h139f56160;
    stim[50] = 33'h0ec6f0af4;
    stim[51] = 33'h0aa1f551e;
    stim[52] = 33'h093cac700;
    stim[53] = 33'h0e3921b3a;
    stim[54] = 33'h069060aba;
    stim[55] = 33'h11c9974ec;
    stim[56] = 33'h0a09199f1;
    stim[57] = 33'h0e6afed9e;
    stim[58] = 33'h078b089dd;
    stim[59] = 33'h1ff8fff5f;
    stim[60] = 33'h0015c4ed9;
    stim[61] = 33'h123d43554;
    stim[62] = 33'h1e998fbf6;
    stim[63] = 33'h01f0813d7;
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
      expv[0] = 33'h1f40e23cx;
      expv[1] = 33'h0078d4807;
      expv[2] = 33'h0ad8c8737;
      expv[3] = 33'h06e020e26;
      expv[4] = 33'h017025c46;
      expv[5] = 33'h063020927;
      expv[6] = 33'h10eff589f;
      expv[7] = 33'h00e084f07;
      expv[8] = 33'h10effe0df;
      expv[9] = 33'h0e1835d01;
      expv[10] = 33'h00c3206ef;
      expv[11] = 33'h04d820e27;
      expv[12] = 33'h01c825707;
      expv[13] = 33'h00d825307;
      expv[14] = 33'h00d684047;
      expv[15] = 33'h000923227;
      expv[16] = 33'h0140e18c7;
      expv[17] = 33'h08d273211;
      expv[18] = 33'h1ca0f5eb8;
      expv[19] = 33'h0000200ce;
      expv[20] = 33'h19fec2c67;
      expv[21] = 33'h00d0e4846;
      expv[22] = 33'h000002b6f;
      expv[23] = 33'h0023c3c27;
      expv[24] = 33'h0fd908f97;
      expv[25] = 33'h087977f39;
      expv[26] = 33'h031e15019;
      expv[27] = 33'h044020926;
      expv[28] = 33'h02f020f27;
      expv[29] = 33'h002001a67;
      expv[30] = 33'h0dfe5adb7;
      expv[31] = 33'h016820e27;
      expv[32] = 33'h0010a2a27;
      expv[33] = 33'h003a22227;
      expv[34] = 33'h1673fe1df;
      expv[35] = 33'h07bc001df;
      expv[36] = 33'h10d7fe1df;
      expv[37] = 33'h004025a07;
      expv[38] = 33'h001600b67;
      expv[39] = 33'h10ab684df;
      expv[40] = 33'h128106dfe;
      expv[41] = 33'h0056e5046;
      expv[42] = 33'h005425046;
      expv[43] = 33'h019024c06;
      expv[44] = 33'h0e6ff6cae;
      expv[45] = 33'h00109a926;
      expv[46] = 33'h0bb2d6e9f;
      expv[47] = 33'h01c824c07;
      expv[48] = 33'h07a330e0f;
      expv[49] = 33'h139f56161;
      expv[50] = 33'h003c00a67;
      expv[51] = 33'h0aa1f551f;
      expv[52] = 33'h0000f4807;
      expv[53] = 33'h000fb1b27;
      expv[54] = 33'h002ea0a27;
      expv[55] = 33'h003b41467;
      expv[56] = 33'h009c95c47;
      expv[57] = 33'h0e6afed9f;
      expv[58] = 33'h01b024907;
      expv[59] = 33'h1ff8fff5f;
      expv[60] = 33'h071820b26;
      expv[61] = 33'h001553527;
      expv[62] = 33'h1e998fbf7;
      expv[63] = 33'h01f0813d7;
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
