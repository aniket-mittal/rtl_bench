// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 12;
  localparam OW = 3;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_sleep_unit dut (
    .clk_ungated_i(clk),
    .rst_n(in_vec[11:11]),
    .scan_cg_en_i(in_vec[10:10]),
    .fetch_enable_i(in_vec[9:9]),
    .if_busy_i(in_vec[8:8]),
    .ctrl_busy_i(in_vec[7:7]),
    .lsu_busy_i(in_vec[6:6]),
    .apu_busy_i(in_vec[5:5]),
    .pulp_clock_en_i(in_vec[4:4]),
    .p_elw_start_i(in_vec[3:3]),
    .p_elw_finish_i(in_vec[2:2]),
    .debug_p_elw_no_sleep_i(in_vec[1:1]),
    .wake_from_sleep_i(in_vec[0:0]),
    .clk_gated_o(out_vec[2:2]),
    .core_sleep_o(out_vec[1:1]),
    .fetch_enable_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 12'h752;
    stim[1] = 12'h74d;
    stim[2] = 12'hf43;
    stim[3] = 12'he90;
    stim[4] = 12'hceb;
    stim[5] = 12'hd6a;
    stim[6] = 12'hcc7;
    stim[7] = 12'hd17;
    stim[8] = 12'h984;
    stim[9] = 12'h9eb;
    stim[10] = 12'he4b;
    stim[11] = 12'hc04;
    stim[12] = 12'hddb;
    stim[13] = 12'he55;
    stim[14] = 12'hd4f;
    stim[15] = 12'ha13;
    stim[16] = 12'h898;
    stim[17] = 12'hcd5;
    stim[18] = 12'h199;
    stim[19] = 12'hcd6;
    stim[20] = 12'heb1;
    stim[21] = 12'hce7;
    stim[22] = 12'h89c;
    stim[23] = 12'ha85;
    stim[24] = 12'he06;
    stim[25] = 12'hd23;
    stim[26] = 12'hf80;
    stim[27] = 12'hef6;
    stim[28] = 12'hdd7;
    stim[29] = 12'hd42;
    stim[30] = 12'h8c9;
    stim[31] = 12'hd7a;
    stim[32] = 12'hf87;
    stim[33] = 12'h8af;
    stim[34] = 12'ha6b;
    stim[35] = 12'hda9;
    stim[36] = 12'hacd;
    stim[37] = 12'hb3b;
    stim[38] = 12'hb23;
    stim[39] = 12'hac3;
    stim[40] = 12'h835;
    stim[41] = 12'haa6;
    stim[42] = 12'h895;
    stim[43] = 12'hd25;
    stim[44] = 12'hf01;
    stim[45] = 12'h6ea;
    stim[46] = 12'hcc5;
    stim[47] = 12'hd87;
    stim[48] = 12'haf0;
    stim[49] = 12'hae2;
    stim[50] = 12'hc7e;
    stim[51] = 12'h816;
    stim[52] = 12'h92b;
    stim[53] = 12'ha09;
    stim[54] = 12'hddd;
    stim[55] = 12'hb08;
    stim[56] = 12'hcf1;
    stim[57] = 12'h0bb;
    stim[58] = 12'hb99;
    stim[59] = 12'h325;
    stim[60] = 12'hb54;
    stim[61] = 12'hd55;
    stim[62] = 12'hf0d;
    stim[63] = 12'hed3;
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
      expv[0] = 3'h0;
      expv[1] = 3'h0;
      expv[2] = 3'h0;
      expv[3] = 3'h1;
      expv[4] = 3'h1;
      expv[5] = 3'h1;
      expv[6] = 3'h1;
      expv[7] = 3'h1;
      expv[8] = 3'h1;
      expv[9] = 3'h1;
      expv[10] = 3'h1;
      expv[11] = 3'h1;
      expv[12] = 3'h1;
      expv[13] = 3'h1;
      expv[14] = 3'h1;
      expv[15] = 3'h1;
      expv[16] = 3'h3;
      expv[17] = 3'h1;
      expv[18] = 3'h0;
      expv[19] = 3'h0;
      expv[20] = 3'h0;
      expv[21] = 3'h1;
      expv[22] = 3'h1;
      expv[23] = 3'h1;
      expv[24] = 3'h1;
      expv[25] = 3'h1;
      expv[26] = 3'h1;
      expv[27] = 3'h1;
      expv[28] = 3'h1;
      expv[29] = 3'h1;
      expv[30] = 3'h1;
      expv[31] = 3'h1;
      expv[32] = 3'h1;
      expv[33] = 3'h1;
      expv[34] = 3'h1;
      expv[35] = 3'h1;
      expv[36] = 3'h1;
      expv[37] = 3'h1;
      expv[38] = 3'h1;
      expv[39] = 3'h1;
      expv[40] = 3'h1;
      expv[41] = 3'h1;
      expv[42] = 3'h1;
      expv[43] = 3'h1;
      expv[44] = 3'h1;
      expv[45] = 3'h0;
      expv[46] = 3'h0;
      expv[47] = 3'h0;
      expv[48] = 3'h0;
      expv[49] = 3'h1;
      expv[50] = 3'h1;
      expv[51] = 3'h1;
      expv[52] = 3'h1;
      expv[53] = 3'h1;
      expv[54] = 3'h1;
      expv[55] = 3'h1;
      expv[56] = 3'h1;
      expv[57] = 3'h0;
      expv[58] = 3'h0;
      expv[59] = 3'h0;
      expv[60] = 3'h0;
      expv[61] = 3'h1;
      expv[62] = 3'h1;
      expv[63] = 3'h1;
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
