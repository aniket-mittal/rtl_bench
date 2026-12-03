// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 45;
  localparam OW = 78;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_slave_wbm dut (
    .clk(clk),
    .rst(in_vec[44:44]),
    .i2c_scl_i(in_vec[43:43]),
    .i2c_sda_i(in_vec[42:42]),
    .wb_dat_i(in_vec[41:10]),
    .wb_ack_i(in_vec[9:9]),
    .wb_err_i(in_vec[8:8]),
    .enable(in_vec[7:7]),
    .device_address(in_vec[6:0]),
    .i2c_scl_o(out_vec[77:77]),
    .i2c_scl_t(out_vec[76:76]),
    .i2c_sda_o(out_vec[75:75]),
    .i2c_sda_t(out_vec[74:74]),
    .wb_adr_o(out_vec[73:42]),
    .wb_dat_o(out_vec[41:10]),
    .wb_we_o(out_vec[9:9]),
    .wb_sel_o(out_vec[8:5]),
    .wb_stb_o(out_vec[4:4]),
    .wb_cyc_o(out_vec[3:3]),
    .busy(out_vec[2:2]),
    .bus_addressed(out_vec[1:1]),
    .bus_active(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 45'h13903bea8a70;
    stim[1] = 45'h191aa42a41e9;
    stim[2] = 45'h0a4b135ace4e;
    stim[3] = 45'h03c9eb4c2532;
    stim[4] = 45'h0c81c335dad6;
    stim[5] = 45'h00c4ec16b52c;
    stim[6] = 45'h0865081e285d;
    stim[7] = 45'h09a7aad27ef9;
    stim[8] = 45'h081ac8e30a7a;
    stim[9] = 45'h0add921522df;
    stim[10] = 45'h07fbd22a7b9c;
    stim[11] = 45'h0a5015fd8a79;
    stim[12] = 45'h0aeb8f44672c;
    stim[13] = 45'h066623ed3e59;
    stim[14] = 45'h0227cb8ea928;
    stim[15] = 45'h0e3c251b79d1;
    stim[16] = 45'h006c4965248b;
    stim[17] = 45'h0d2d00ec301f;
    stim[18] = 45'h0aadbeabdf59;
    stim[19] = 45'h0029798a6a12;
    stim[20] = 45'h0b26d826707d;
    stim[21] = 45'h0ed17d0622a2;
    stim[22] = 45'h09fd54062b4a;
    stim[23] = 45'h00cb5bf8c4eb;
    stim[24] = 45'h0d9799819c72;
    stim[25] = 45'h024838121f63;
    stim[26] = 45'h039ef2c818c1;
    stim[27] = 45'h07c11776549d;
    stim[28] = 45'h034ad31220e3;
    stim[29] = 45'h0815838ccb7e;
    stim[30] = 45'h06422499c5f7;
    stim[31] = 45'h05925cec8b88;
    stim[32] = 45'h06486ee3190b;
    stim[33] = 45'h05750922a881;
    stim[34] = 45'h00dc04b6770b;
    stim[35] = 45'h031ce165e153;
    stim[36] = 45'h08e2788e5101;
    stim[37] = 45'h0fc41aea1f91;
    stim[38] = 45'h09a21b559efe;
    stim[39] = 45'h06ba43e2b58b;
    stim[40] = 45'h0e551e17eded;
    stim[41] = 45'h0240fef6052b;
    stim[42] = 45'h0129106fa758;
    stim[43] = 45'h0c128efc51b3;
    stim[44] = 45'h06f83edcd3e4;
    stim[45] = 45'h06fb9a7dc5a1;
    stim[46] = 45'h0dab8b350f3f;
    stim[47] = 45'h124a81bce584;
    stim[48] = 45'h0b52f7cdb647;
    stim[49] = 45'h0526e07fda55;
    stim[50] = 45'h0f1b916c2e06;
    stim[51] = 45'h0c08198379a0;
    stim[52] = 45'h166eec2fddf1;
    stim[53] = 45'h15f00e46f8fd;
    stim[54] = 45'h0a111a4d5a02;
    stim[55] = 45'h0caed6fcd0e6;
    stim[56] = 45'h00ff1004f74c;
    stim[57] = 45'h09e6863341ba;
    stim[58] = 45'h031557889e78;
    stim[59] = 45'h0dcd626b59bb;
    stim[60] = 45'h04ac026ed0d1;
    stim[61] = 45'h0b9c2e08919f;
    stim[62] = 45'h01b3a9361ea3;
    stim[63] = 45'h077f86860440;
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
      expv[0] = 78'h3c000000000000000000;
      expv[1] = 78'h3c000000000000000000;
      expv[2] = 78'h3c000000000000000000;
      expv[3] = 78'h3c000000000000000000;
      expv[4] = 78'h3c000000000000000000;
      expv[5] = 78'h3c000000000000000000;
      expv[6] = 78'h3c000000000000000001;
      expv[7] = 78'h3c000000000000000001;
      expv[8] = 78'h3c000000000000000001;
      expv[9] = 78'h3c000000000000000001;
      expv[10] = 78'h3c000000000000000001;
      expv[11] = 78'h3c000000000000000001;
      expv[12] = 78'h3c000000000000000001;
      expv[13] = 78'h3c000000000000000001;
      expv[14] = 78'h3c000000000000000001;
      expv[15] = 78'h3c000000000000000001;
      expv[16] = 78'h3c000000000000000001;
      expv[17] = 78'h3c000000000000000001;
      expv[18] = 78'h3c000000000000000001;
      expv[19] = 78'h3c000000000000000001;
      expv[20] = 78'h3c000000000000000001;
      expv[21] = 78'h3c000000000000000001;
      expv[22] = 78'h3c000000000000000001;
      expv[23] = 78'h3c000000000000000001;
      expv[24] = 78'h3c000000000000000001;
      expv[25] = 78'h3c000000000000000001;
      expv[26] = 78'h3c000000000000000001;
      expv[27] = 78'h3c000000000000000001;
      expv[28] = 78'h3c000000000000000001;
      expv[29] = 78'h3c000000000000000001;
      expv[30] = 78'h3c000000000000000001;
      expv[31] = 78'h3c000000000000000001;
      expv[32] = 78'h3c000000000000000001;
      expv[33] = 78'h3c000000000000000001;
      expv[34] = 78'h3c000000000000000001;
      expv[35] = 78'h3c000000000000000001;
      expv[36] = 78'h3c000000000000000001;
      expv[37] = 78'h3c000000000000000001;
      expv[38] = 78'h3c000000000000000001;
      expv[39] = 78'h3c000000000000000001;
      expv[40] = 78'h3c000000000000000001;
      expv[41] = 78'h3c000000000000000001;
      expv[42] = 78'h3c000000000000000001;
      expv[43] = 78'h3c000000000000000001;
      expv[44] = 78'h3c000000000000000001;
      expv[45] = 78'h3c000000000000000001;
      expv[46] = 78'h3c000000000000000001;
      expv[47] = 78'h3c000000000000000001;
      expv[48] = 78'h3c000000000000000000;
      expv[49] = 78'h3c000000000000000000;
      expv[50] = 78'h3c000000000000000000;
      expv[51] = 78'h3c000000000000000000;
      expv[52] = 78'h3c000000000000000000;
      expv[53] = 78'h3c000000000000000000;
      expv[54] = 78'h3c000000000000000000;
      expv[55] = 78'h3c000000000000000000;
      expv[56] = 78'h3c000000000000000000;
      expv[57] = 78'h3c000000000000000000;
      expv[58] = 78'h3c000000000000000000;
      expv[59] = 78'h3c000000000000000000;
      expv[60] = 78'h3c000000000000000000;
      expv[61] = 78'h3c000000000000000000;
      expv[62] = 78'h3c000000000000000000;
      expv[63] = 78'h3c000000000000000000;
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
