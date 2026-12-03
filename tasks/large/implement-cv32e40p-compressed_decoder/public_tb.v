// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 32;
  localparam OW = 34;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_compressed_decoder dut (
    .instr_i(in_vec[31:0]),
    .instr_o(out_vec[33:2]),
    .is_compressed_o(out_vec[1:1]),
    .illegal_instr_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 32'h0cfc0e03;
    stim[1] = 32'h5b6a4120;
    stim[2] = 32'h0a017422;
    stim[3] = 32'h01e95b54;
    stim[4] = 32'h870f30a3;
    stim[5] = 32'h74bde047;
    stim[6] = 32'h64373b53;
    stim[7] = 32'h760a0dac;
    stim[8] = 32'hbf331e2b;
    stim[9] = 32'h45f689f0;
    stim[10] = 32'hbed8d777;
    stim[11] = 32'hb6154e98;
    stim[12] = 32'hf40ceeaa;
    stim[13] = 32'h4eb61dad;
    stim[14] = 32'h29a48133;
    stim[15] = 32'h8eeb2e8b;
    stim[16] = 32'hbad2b6c5;
    stim[17] = 32'h63394466;
    stim[18] = 32'h615b5244;
    stim[19] = 32'h50c2ceb6;
    stim[20] = 32'h1a5c81d2;
    stim[21] = 32'h6ce2fda0;
    stim[22] = 32'hed6ef466;
    stim[23] = 32'hdb9323ea;
    stim[24] = 32'h1f0bd3e2;
    stim[25] = 32'h6d49b462;
    stim[26] = 32'h5e7068b4;
    stim[27] = 32'h067d6c72;
    stim[28] = 32'h26d2ff14;
    stim[29] = 32'hdf025030;
    stim[30] = 32'h1419043e;
    stim[31] = 32'h4baf67cc;
    stim[32] = 32'h8fe5e481;
    stim[33] = 32'h658614d1;
    stim[34] = 32'hc54c9b0b;
    stim[35] = 32'h48865414;
    stim[36] = 32'hfd71b9a1;
    stim[37] = 32'hfb0065c3;
    stim[38] = 32'h40caf130;
    stim[39] = 32'hbc1e9224;
    stim[40] = 32'h08054564;
    stim[41] = 32'hec317035;
    stim[42] = 32'h116cb1b8;
    stim[43] = 32'hc1068250;
    stim[44] = 32'h0850ebc6;
    stim[45] = 32'h467e1eef;
    stim[46] = 32'hbf7bb700;
    stim[47] = 32'h743e8598;
    stim[48] = 32'h2cfdb073;
    stim[49] = 32'ha4e0b1ae;
    stim[50] = 32'h3c4c5b0f;
    stim[51] = 32'h00e072c1;
    stim[52] = 32'hdc53d104;
    stim[53] = 32'h7722e978;
    stim[54] = 32'h302fc7c0;
    stim[55] = 32'h5d51a3f4;
    stim[56] = 32'h28c7e667;
    stim[57] = 32'h9bd46792;
    stim[58] = 32'h2278dbc9;
    stim[59] = 32'hf28dcd66;
    stim[60] = 32'hafca9f63;
    stim[61] = 32'h41eee69c;
    stim[62] = 32'h2f4e3c2e;
    stim[63] = 32'h40181596;
    for (c = 0; c < N; c = c + 1) begin
      in_vec = stim[c];
      #1 sample;
      #1;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 34'h033f0380c;
      expv[1] = 34'h01014900e;
      expv[2] = 34'h000000003;
      expv[3] = 34'h00d1c9a0e;
      expv[4] = 34'h21c3cc28c;
      expv[5] = 34'h1d2f7811c;
      expv[6] = 34'h190dced4c;
      expv[7] = 34'h0b604164e;
      expv[8] = 34'h2fccc78ac;
      expv[9] = 34'h000000003;
      expv[10] = 34'h2fb635ddc;
      expv[11] = 34'h0061a9c0e;
      expv[12] = 34'h000000003;
      expv[13] = 34'h3faf6364e;
      expv[14] = 34'h0a69204cc;
      expv[15] = 34'h23bacba2c;
      expv[16] = 34'h2f87fc1be;
      expv[17] = 34'h01604900e;
      expv[18] = 34'h00918920e;
      expv[19] = 34'h01344b88e;
      expv[20] = 34'h0050006ce;
      expv[21] = 34'h000000003;
      expv[22] = 34'h000000003;
      expv[23] = 34'h000000003;
      expv[24] = 34'h03e04888e;
      expv[25] = 34'h000000003;
      expv[26] = 34'h000000003;
      expv[27] = 34'h000000003;
      expv[28] = 34'h000000003;
      expv[29] = 34'h01810980e;
      expv[30] = 34'h003d0504e;
      expv[31] = 34'h000000003;
      expv[32] = 34'h00012518e;
      expv[33] = 34'h3fd12124e;
      expv[34] = 34'h315326c2c;
      expv[35] = 34'h00a109a0e;
      expv[36] = 34'h3167fc1be;
      expv[37] = 34'h3ec01970c;
      expv[38] = 34'h000000003;
      expv[39] = 34'h000000003;
      expv[40] = 34'h01314920e;
      expv[41] = 34'h3fffb40de;
      expv[42] = 34'h000000003;
      expv[43] = 34'h000000003;
      expv[44] = 34'h000000003;
      expv[45] = 34'h119f87bbc;
      expv[46] = 34'h000000003;
      expv[47] = 34'h000000003;
      expv[48] = 34'h0b3f6c1cc;
      expv[49] = 34'h000000003;
      expv[50] = 34'h0f1316c3c;
      expv[51] = 34'h3fffc0ade;
      expv[52] = 34'h00a54808e;
      expv[53] = 34'h000000003;
      expv[54] = 34'h0021e988e;
      expv[55] = 34'h000000003;
      expv[56] = 34'h0a31f999c;
      expv[57] = 34'h000000003;
      expv[58] = 34'h3e01e278e;
      expv[59] = 34'h02644b08e;
      expv[60] = 34'h2bf2a7d8c;
      expv[61] = 34'h000000003;
      expv[62] = 34'h000000003;
      expv[63] = 34'h00156564f;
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
