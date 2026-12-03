// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 51;
  localparam OW = 97;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_ticktimer dut (
    .clk(clk),
    .rst(in_vec[50:50]),
    .spr_access_i(in_vec[49:49]),
    .spr_we_i(in_vec[48:48]),
    .spr_addr_i(in_vec[47:32]),
    .spr_dat_i(in_vec[31:0]),
    .spr_ttmr_o(out_vec[96:65]),
    .spr_ttcr_o(out_vec[64:33]),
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
    stim[0] = 51'h798e66be111c0;
    stim[1] = 51'h6d11e6f164c47;
    stim[2] = 51'h1ee897b4bc841;
    stim[3] = 51'h2d3c0206a3af3;
    stim[4] = 51'h3915e3ed0c43c;
    stim[5] = 51'h3c52d33840ab5;
    stim[6] = 51'h2ac405b830bf4;
    stim[7] = 51'h2ed42b5307036;
    stim[8] = 51'h38b3a71ae6328;
    stim[9] = 51'h34b1fd7788af5;
    stim[10] = 51'h052dffc9b9d57;
    stim[11] = 51'h5e7e09a06e65f;
    stim[12] = 51'h08bb9781605f9;
    stim[13] = 51'h05c33e9670411;
    stim[14] = 51'h27ce93b204417;
    stim[15] = 51'h0baa39c4773be;
    stim[16] = 51'h1d72273887b9d;
    stim[17] = 51'h2cdc009294f57;
    stim[18] = 51'h1b653a53c232b;
    stim[19] = 51'h11307835ecee5;
    stim[20] = 51'h433fa8cba00a3;
    stim[21] = 51'h19597a85dbb52;
    stim[22] = 51'h26dd73c096a3b;
    stim[23] = 51'h03bf5caf4bc76;
    stim[24] = 51'h323f9a7e0ed35;
    stim[25] = 51'h185b35c6e70e6;
    stim[26] = 51'h09c97baa3ccea;
    stim[27] = 51'h284cdfe698770;
    stim[28] = 51'h06f5a9b8a7885;
    stim[29] = 51'h35b57e8627a64;
    stim[30] = 51'h29143a705ebf6;
    stim[31] = 51'h373b48712bb3c;
    stim[32] = 51'h29ff997ac0c35;
    stim[33] = 51'h280c3bfc9ccf1;
    stim[34] = 51'h05548d1632c8c;
    stim[35] = 51'h2c697ab7a8e0c;
    stim[36] = 51'h0a123a9e53541;
    stim[37] = 51'h15513bdd26130;
    stim[38] = 51'h300f9ab0ccd72;
    stim[39] = 51'h077d6fae9c240;
    stim[40] = 51'h18330a67c4648;
    stim[41] = 51'h33fc49eaff604;
    stim[42] = 51'h0091aa469dbb2;
    stim[43] = 51'h108f5cb4063f3;
    stim[44] = 51'h3aaf2854b7933;
    stim[45] = 51'h31a7ce4fe0211;
    stim[46] = 51'h391f3612fe87a;
    stim[47] = 51'h3d012a1a54e2c;
    stim[48] = 51'h3d3fec6c9b843;
    stim[49] = 51'h00275bf602816;
    stim[50] = 51'h3d03f5df0e89f;
    stim[51] = 51'h0b102f6748931;
    stim[52] = 51'h0f2ce872ca808;
    stim[53] = 51'h2d9494c7351f3;
    stim[54] = 51'h10f80e1121121;
    stim[55] = 51'h34da55145339c;
    stim[56] = 51'h3405c5b62d537;
    stim[57] = 51'h391bd61735686;
    stim[58] = 51'h1ebd632815d14;
    stim[59] = 51'h0e804b4409b2b;
    stim[60] = 51'h1852f4c2b9002;
    stim[61] = 51'h227bfdfc30246;
    stim[62] = 51'h2e7be57140485;
    stim[63] = 51'h2efc9f0c51282;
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
      expv[3] = 97'h0000000000000000100000000;
      expv[4] = 97'h0000000000000000100000000;
      expv[5] = 97'h0000000000000000100000000;
      expv[6] = 97'h0000000000000000100000000;
      expv[7] = 97'h0000000000000000100000000;
      expv[8] = 97'h0000000000000000100000000;
      expv[9] = 97'h0000000000000000100000000;
      expv[10] = 97'h0000000000000000000000000;
      expv[11] = 97'h0000000000000000000000000;
      expv[12] = 97'h0000000000000000000000000;
      expv[13] = 97'h0000000000000000000000000;
      expv[14] = 97'h0000000000000000100000000;
      expv[15] = 97'h0000000000000000000000000;
      expv[16] = 97'h0000000000000000000000000;
      expv[17] = 97'h0000000000000000100000000;
      expv[18] = 97'h0000000000000000000000000;
      expv[19] = 97'h0000000000000000000000000;
      expv[20] = 97'h0000000000000000000000000;
      expv[21] = 97'h0000000000000000000000000;
      expv[22] = 97'h0000000000000000100000000;
      expv[23] = 97'h0000000000000000000000000;
      expv[24] = 97'h0000000000000000100000000;
      expv[25] = 97'h0000000000000000000000000;
      expv[26] = 97'h0000000000000000000000000;
      expv[27] = 97'h0000000000000000100000000;
      expv[28] = 97'h0000000000000000000000000;
      expv[29] = 97'h0000000000000000100000000;
      expv[30] = 97'h0000000000000000100000000;
      expv[31] = 97'h0000000000000000100000000;
      expv[32] = 97'h0000000000000000100000000;
      expv[33] = 97'h0000000000000000100000000;
      expv[34] = 97'h0000000000000000000000000;
      expv[35] = 97'h0000000000000000100000000;
      expv[36] = 97'h0000000000000000000000000;
      expv[37] = 97'h0000000000000000000000000;
      expv[38] = 97'h0000000000000000100000000;
      expv[39] = 97'h0000000000000000000000000;
      expv[40] = 97'h0000000000000000000000000;
      expv[41] = 97'h0000000000000000100000000;
      expv[42] = 97'h0000000000000000000000000;
      expv[43] = 97'h0000000000000000000000000;
      expv[44] = 97'h0000000000000000100000000;
      expv[45] = 97'h0000000000000000100000000;
      expv[46] = 97'h0000000000000000100000000;
      expv[47] = 97'h0000000000000000100000000;
      expv[48] = 97'h0000000000000000100000000;
      expv[49] = 97'h0000000000000000000000000;
      expv[50] = 97'h0000000000000000100000000;
      expv[51] = 97'h0000000000000000000000000;
      expv[52] = 97'h0000000000000000000000000;
      expv[53] = 97'h0000000000000000100000000;
      expv[54] = 97'h0000000000000000000000000;
      expv[55] = 97'h0000000000000000100000000;
      expv[56] = 97'h0000000000000000100000000;
      expv[57] = 97'h0000000000000000100000000;
      expv[58] = 97'h0000000000000000000000000;
      expv[59] = 97'h0000000000000000000000000;
      expv[60] = 97'h0000000000000000000000000;
      expv[61] = 97'h0000000000000000100000000;
      expv[62] = 97'h0000000000000000100000000;
      expv[63] = 97'h0000000000000000100000000;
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
