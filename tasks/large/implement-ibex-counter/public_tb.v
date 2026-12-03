// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 36;
  localparam OW = 128;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_counter dut (
    .clk_i(clk),
    .rst_ni(in_vec[35:35]),
    .counter_inc_i(in_vec[34:34]),
    .counterh_we_i(in_vec[33:33]),
    .counter_we_i(in_vec[32:32]),
    .counter_val_i(in_vec[31:0]),
    .counter_val_o(out_vec[127:64]),
    .counter_val_upd_o(out_vec[63:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 36'h1f9f7ec8a;
    stim[1] = 36'h373e08b7e;
    stim[2] = 36'ha9d45ce4b;
    stim[3] = 36'ha2d8cbf2c;
    stim[4] = 36'hb0feafb72;
    stim[5] = 36'hec11ec4c2;
    stim[6] = 36'h8c8c72baf;
    stim[7] = 36'hb57e749a7;
    stim[8] = 36'hd8d9de740;
    stim[9] = 36'hce59bb4ac;
    stim[10] = 36'h9720828b9;
    stim[11] = 36'he8b19a412;
    stim[12] = 36'hdde8e4e3a;
    stim[13] = 36'h9730e122a;
    stim[14] = 36'h8bb95681f;
    stim[15] = 36'ha07945d9f;
    stim[16] = 36'hbfd4ffdf2;
    stim[17] = 36'hb20446452;
    stim[18] = 36'hd691b5853;
    stim[19] = 36'hab02569fe;
    stim[20] = 36'hf65709f09;
    stim[21] = 36'h9808075bf;
    stim[22] = 36'hbeb67d8d0;
    stim[23] = 36'hb7a36ed62;
    stim[24] = 36'hd8c43d9f1;
    stim[25] = 36'hd2eda03c0;
    stim[26] = 36'hd768b295e;
    stim[27] = 36'h884e0ffe8;
    stim[28] = 36'hd95a548aa;
    stim[29] = 36'hb5e015193;
    stim[30] = 36'hb7c5a51e6;
    stim[31] = 36'h9f28d56df;
    stim[32] = 36'he111fba98;
    stim[33] = 36'hb341a70bc;
    stim[34] = 36'h9de2101d0;
    stim[35] = 36'haaf50fcd9;
    stim[36] = 36'h916b6570b;
    stim[37] = 36'heecfa2ef8;
    stim[38] = 36'he30190265;
    stim[39] = 36'ha1bbed97b;
    stim[40] = 36'he3dcf1653;
    stim[41] = 36'h8507fcafc;
    stim[42] = 36'he08b7c5cd;
    stim[43] = 36'hc6f598edf;
    stim[44] = 36'hfbb468388;
    stim[45] = 36'h8adfea327;
    stim[46] = 36'hec3216f32;
    stim[47] = 36'hc6e6a1021;
    stim[48] = 36'hcffc79d4a;
    stim[49] = 36'h9b54f810c;
    stim[50] = 36'hec2326ded;
    stim[51] = 36'h848b272ff;
    stim[52] = 36'he6b52db49;
    stim[53] = 36'hd1995ebbe;
    stim[54] = 36'h85bbdae48;
    stim[55] = 36'ha5d236dae;
    stim[56] = 36'hf4b5912d2;
    stim[57] = 36'h96fa6eef2;
    stim[58] = 36'hf03ef082c;
    stim[59] = 36'hb97e4d639;
    stim[60] = 36'hac2e839a0;
    stim[61] = 36'hea485d25e;
    stim[62] = 36'hf2f66d233;
    stim[63] = 36'hd0165adf8;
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
      expv[0] = 128'h00000000000000000000000000000001;
      expv[1] = 128'h00000000000000000000000000000001;
      expv[2] = 128'h00000000000000000000000000000001;
      expv[3] = 128'h9d45ce4b000000009d45ce4b00000001;
      expv[4] = 128'h2d8cbf2c000000002d8cbf2c00000001;
      expv[5] = 128'h0feafb72000000000feafb7200000001;
      expv[6] = 128'hc11ec4c200000000c11ec4c200000001;
      expv[7] = 128'hc11ec4c200000000c11ec4c200000001;
      expv[8] = 128'h57e749a70000000057e749a700000001;
      expv[9] = 128'h57e749a78d9de74057e749a78d9de741;
      expv[10] = 128'h57e749a78d9de74157e749a78d9de742;
      expv[11] = 128'h57e749a7720828b957e749a7720828ba;
      expv[12] = 128'h8b19a412720828b98b19a412720828ba;
      expv[13] = 128'h8b19a412de8e4e3a8b19a412de8e4e3b;
      expv[14] = 128'h8b19a412730e122a8b19a412730e122b;
      expv[15] = 128'h8b19a412730e122a8b19a412730e122b;
      expv[16] = 128'h07945d9f730e122a07945d9f730e122b;
      expv[17] = 128'hfd4ffdf2730e122afd4ffdf2730e122b;
      expv[18] = 128'h20446452730e122a20446452730e122b;
      expv[19] = 128'h20446452691b585320446452691b5854;
      expv[20] = 128'hb02569fe691b5853b02569fe691b5854;
      expv[21] = 128'h65709f09691b585365709f09691b5854;
      expv[22] = 128'h65709f09808075bf65709f09808075c0;
      expv[23] = 128'heb67d8d0808075bfeb67d8d0808075c0;
      expv[24] = 128'h7a36ed62808075bf7a36ed62808075c0;
      expv[25] = 128'h7a36ed628c43d9f17a36ed628c43d9f2;
      expv[26] = 128'h7a36ed622eda03c07a36ed622eda03c1;
      expv[27] = 128'h7a36ed62768b295e7a36ed62768b295f;
      expv[28] = 128'h7a36ed62768b295e7a36ed62768b295f;
      expv[29] = 128'h7a36ed6295a548aa7a36ed6295a548ab;
      expv[30] = 128'h5e01519395a548aa5e01519395a548ab;
      expv[31] = 128'h7c5a51e695a548aa7c5a51e695a548ab;
      expv[32] = 128'h7c5a51e6f28d56df7c5a51e6f28d56e0;
      expv[33] = 128'h111fba98f28d56df111fba98f28d56e0;
      expv[34] = 128'h341a70bcf28d56df341a70bcf28d56e0;
      expv[35] = 128'h341a70bcde2101d0341a70bcde2101d1;
      expv[36] = 128'haf50fcd9de2101d0af50fcd9de2101d1;
      expv[37] = 128'haf50fcd916b6570baf50fcd916b6570c;
      expv[38] = 128'hecfa2ef816b6570becfa2ef816b6570c;
      expv[39] = 128'h3019026516b6570b3019026516b6570c;
      expv[40] = 128'h1bbed97b16b6570b1bbed97b16b6570c;
      expv[41] = 128'h3dcf165316b6570b3dcf165316b6570c;
      expv[42] = 128'h3dcf165316b6570b3dcf165316b6570c;
      expv[43] = 128'h08b7c5cd16b6570b08b7c5cd16b6570c;
      expv[44] = 128'h08b7c5cd16b6570c08b7c5cd16b6570d;
      expv[45] = 128'hbb46838816b6570cbb46838816b6570d;
      expv[46] = 128'hbb46838816b6570cbb46838816b6570d;
      expv[47] = 128'hc3216f3216b6570cc3216f3216b6570d;
      expv[48] = 128'hc3216f3216b6570dc3216f3216b6570e;
      expv[49] = 128'hc3216f3216b6570ec3216f3216b6570f;
      expv[50] = 128'hc3216f32b54f810cc3216f32b54f810d;
      expv[51] = 128'hc2326dedb54f810cc2326dedb54f810d;
      expv[52] = 128'hc2326dedb54f810cc2326dedb54f810d;
      expv[53] = 128'h6b52db49b54f810c6b52db49b54f810d;
      expv[54] = 128'h6b52db491995ebbe6b52db491995ebbf;
      expv[55] = 128'h6b52db491995ebbe6b52db491995ebbf;
      expv[56] = 128'h5d236dae1995ebbe5d236dae1995ebbf;
      expv[57] = 128'h4b5912d21995ebbe4b5912d21995ebbf;
      expv[58] = 128'h4b5912d26fa6eef24b5912d26fa6eef3;
      expv[59] = 128'h03ef082c6fa6eef203ef082c6fa6eef3;
      expv[60] = 128'h97e4d6396fa6eef297e4d6396fa6eef3;
      expv[61] = 128'hc2e839a06fa6eef2c2e839a06fa6eef3;
      expv[62] = 128'ha485d25e6fa6eef2a485d25e6fa6eef3;
      expv[63] = 128'h2f66d2336fa6eef22f66d2336fa6eef3;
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
