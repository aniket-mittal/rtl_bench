// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 27;
  localparam OW = 21;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_master_wbs_16 dut (
    .clk(clk),
    .rst(in_vec[26:26]),
    .wbs_adr_i(in_vec[25:23]),
    .wbs_dat_i(in_vec[22:7]),
    .wbs_we_i(in_vec[6:6]),
    .wbs_sel_i(in_vec[5:4]),
    .wbs_stb_i(in_vec[3:3]),
    .wbs_cyc_i(in_vec[2:2]),
    .i2c_scl_i(in_vec[1:1]),
    .i2c_sda_i(in_vec[0:0]),
    .wbs_dat_o(out_vec[20:5]),
    .wbs_ack_o(out_vec[4:4]),
    .i2c_scl_o(out_vec[3:3]),
    .i2c_scl_t(out_vec[2:2]),
    .i2c_sda_o(out_vec[1:1]),
    .i2c_sda_t(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 27'h7a062c5;
    stim[1] = 27'h5a74444;
    stim[2] = 27'h39a832d;
    stim[3] = 27'h3d3af34;
    stim[4] = 27'h37a3b39;
    stim[5] = 27'h11a54b9;
    stim[6] = 27'h165223d;
    stim[7] = 27'h359deaa;
    stim[8] = 27'h2727e64;
    stim[9] = 27'h0188523;
    stim[10] = 27'h02abcef;
    stim[11] = 27'h1601b10;
    stim[12] = 27'h2bc709c;
    stim[13] = 27'h247fb9d;
    stim[14] = 27'h3e1e87c;
    stim[15] = 27'h27fae3a;
    stim[16] = 27'h3daecaf;
    stim[17] = 27'h14546a7;
    stim[18] = 27'h0042422;
    stim[19] = 27'h37e3eb3;
    stim[20] = 27'h3b34dd5;
    stim[21] = 27'h0772508;
    stim[22] = 27'h2e3bb23;
    stim[23] = 27'h1f0b145;
    stim[24] = 27'h1bf4a7f;
    stim[25] = 27'h0da0b75;
    stim[26] = 27'h3529fd3;
    stim[27] = 27'h1cfafb6;
    stim[28] = 27'h0b119d8;
    stim[29] = 27'h2e24069;
    stim[30] = 27'h1d6ed19;
    stim[31] = 27'h2c34e6d;
    stim[32] = 27'h0af044e;
    stim[33] = 27'h120fb42;
    stim[34] = 27'h05aa9e5;
    stim[35] = 27'h0320c9b;
    stim[36] = 27'h21b4623;
    stim[37] = 27'h1585ded;
    stim[38] = 27'h2a87167;
    stim[39] = 27'h343c773;
    stim[40] = 27'h2f9e8a6;
    stim[41] = 27'h33bf27d;
    stim[42] = 27'h1d8337c;
    stim[43] = 27'h0fecd04;
    stim[44] = 27'h20d42db;
    stim[45] = 27'h09b61e3;
    stim[46] = 27'h1d4c508;
    stim[47] = 27'h34f5b89;
    stim[48] = 27'h2a85d75;
    stim[49] = 27'h3bff22e;
    stim[50] = 27'h1d49c71;
    stim[51] = 27'h1b65287;
    stim[52] = 27'h06d5580;
    stim[53] = 27'h287753e;
    stim[54] = 27'h210a10d;
    stim[55] = 27'h1091d28;
    stim[56] = 27'h26c41bd;
    stim[57] = 27'h3725e99;
    stim[58] = 27'h17e9453;
    stim[59] = 27'h3c886e8;
    stim[60] = 27'h29bf3a6;
    stim[61] = 27'h2dded2a;
    stim[62] = 27'h3054fc1;
    stim[63] = 27'h3bb9003;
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
      expv[0] = 21'h00000f;
      expv[1] = 21'h00000f;
      expv[2] = 21'h00000f;
      expv[3] = 21'h00001f;
      expv[4] = 21'h00000f;
      expv[5] = 21'h00000f;
      expv[6] = 21'h00000f;
      expv[7] = 21'h00001f;
      expv[8] = 21'h00000f;
      expv[9] = 21'h00000f;
      expv[10] = 21'h00000f;
      expv[11] = 21'h00001f;
      expv[12] = 21'h00000f;
      expv[13] = 21'h00001f;
      expv[14] = 21'h00xxxf;
      expv[15] = 21'h00001f;
      expv[16] = 21'h00000f;
      expv[17] = 21'h00001f;
      expv[18] = 21'h00000f;
      expv[19] = 21'h00000f;
      expv[20] = 21'h00000f;
      expv[21] = 21'h00000f;
      expv[22] = 21'h00000f;
      expv[23] = 21'h00000f;
      expv[24] = 21'h00000f;
      expv[25] = 21'h00001f;
      expv[26] = 21'h00000f;
      expv[27] = 21'h00000f;
      expv[28] = 21'h00000f;
      expv[29] = 21'h00000f;
      expv[30] = 21'h00000f;
      expv[31] = 21'h00000f;
      expv[32] = 21'h00001f;
      expv[33] = 21'h00000f;
      expv[34] = 21'h00000f;
      expv[35] = 21'h00000f;
      expv[36] = 21'h00000f;
      expv[37] = 21'h00000f;
      expv[38] = 21'h00001f;
      expv[39] = 21'h00000f;
      expv[40] = 21'h00000f;
      expv[41] = 21'h00000f;
      expv[42] = 21'h00001f;
      expv[43] = 21'h00000f;
      expv[44] = 21'h00000f;
      expv[45] = 21'h00000f;
      expv[46] = 21'h00000f;
      expv[47] = 21'h00000f;
      expv[48] = 21'h00000f;
      expv[49] = 21'h00000f;
      expv[50] = 21'h00001f;
      expv[51] = 21'h00000f;
      expv[52] = 21'h00000f;
      expv[53] = 21'h00000f;
      expv[54] = 21'h00001f;
      expv[55] = 21'h00xxxf;
      expv[56] = 21'h00000f;
      expv[57] = 21'h00xxxf;
      expv[58] = 21'h00000f;
      expv[59] = 21'h00000f;
      expv[60] = 21'h00000f;
      expv[61] = 21'h00000f;
      expv[62] = 21'h00000f;
      expv[63] = 21'h00000f;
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
