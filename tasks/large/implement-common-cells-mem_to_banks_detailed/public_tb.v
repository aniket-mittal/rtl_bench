// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 26;
  localparam OW = 24;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_mem_to_banks_detailed dut (
    .clk_i(clk),
    .rst_ni(in_vec[25:25]),
    .clr_i(in_vec[24:24]),
    .req_i(in_vec[23:23]),
    .addr_i(in_vec[22:22]),
    .wdata_i(in_vec[21:14]),
    .strb_i(in_vec[13:13]),
    .wuser_i(in_vec[12:12]),
    .we_i(in_vec[11:11]),
    .bank_gnt_i(in_vec[10:10]),
    .bank_rvalid_i(in_vec[9:9]),
    .bank_rdata_i(in_vec[8:1]),
    .bank_ruser_i(in_vec[0:0]),
    .gnt_o(out_vec[23:23]),
    .rvalid_o(out_vec[22:22]),
    .rdata_o(out_vec[21:14]),
    .ruser_o(out_vec[13:13]),
    .bank_req_o(out_vec[12:12]),
    .bank_addr_o(out_vec[11:11]),
    .bank_wdata_o(out_vec[10:3]),
    .bank_strb_o(out_vec[2:2]),
    .bank_wuser_o(out_vec[1:1]),
    .bank_we_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 26'h0029382;
    stim[1] = 26'h18e422b;
    stim[2] = 26'h3111f82;
    stim[3] = 26'h2f2601e;
    stim[4] = 26'h2815342;
    stim[5] = 26'h26e2fae;
    stim[6] = 26'h2d06f39;
    stim[7] = 26'h2d5f180;
    stim[8] = 26'h236c24e;
    stim[9] = 26'h2be3de9;
    stim[10] = 26'h3c02cf1;
    stim[11] = 26'h36dd9c7;
    stim[12] = 26'h23ca0cb;
    stim[13] = 26'h280f483;
    stim[14] = 26'h26463d6;
    stim[15] = 26'h29a0262;
    stim[16] = 26'h31a7828;
    stim[17] = 26'h3525271;
    stim[18] = 26'h3d17018;
    stim[19] = 26'h34c7e70;
    stim[20] = 26'h39a9eb7;
    stim[21] = 26'h31f75b7;
    stim[22] = 26'h3bbaed5;
    stim[23] = 26'h205fe7d;
    stim[24] = 26'h295e633;
    stim[25] = 26'h2d2915d;
    stim[26] = 26'h2c9133e;
    stim[27] = 26'h2ed03bc;
    stim[28] = 26'h2761e49;
    stim[29] = 26'h22a49f8;
    stim[30] = 26'h3c7b9cf;
    stim[31] = 26'h367ea70;
    stim[32] = 26'h3538461;
    stim[33] = 26'h2d14903;
    stim[34] = 26'h26dccdc;
    stim[35] = 26'h335088a;
    stim[36] = 26'h36a2221;
    stim[37] = 26'h338d697;
    stim[38] = 26'h2578173;
    stim[39] = 26'h22b89c8;
    stim[40] = 26'h3d1842d;
    stim[41] = 26'h2c9eebf;
    stim[42] = 26'h2e1ac86;
    stim[43] = 26'h29c3a9b;
    stim[44] = 26'h2fba745;
    stim[45] = 26'h2074b57;
    stim[46] = 26'h2726205;
    stim[47] = 26'h32164ed;
    stim[48] = 26'h22222fb;
    stim[49] = 26'h299c26e;
    stim[50] = 26'h2241255;
    stim[51] = 26'h204b242;
    stim[52] = 26'h37e3dc7;
    stim[53] = 26'h3363fd0;
    stim[54] = 26'h28e71c2;
    stim[55] = 26'h3b48416;
    stim[56] = 26'h2a96d3e;
    stim[57] = 26'h3e55e77;
    stim[58] = 26'h260433b;
    stim[59] = 26'h296016b;
    stim[60] = 26'h2ee3df9;
    stim[61] = 26'h3a325ce;
    stim[62] = 26'h2ebd3ba;
    stim[63] = 26'h3d8077b;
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
      expv[0] = 24'hf04000;
      expv[1] = 24'hc571c8;
      expv[2] = 24'hf04000;
      expv[3] = 24'h801e4c;
      expv[4] = 24'h685e4c;
      expv[5] = 24'h75de4c;
      expv[6] = 24'he73a0d;
      expv[7] = 24'ha73abe;
      expv[8] = 24'h49dabe;
      expv[9] = 24'h09dabe;
      expv[10] = 24'h89d805;
      expv[11] = 24'h800000;
      expv[12] = 24'h800000;
      expv[13] = 24'h80101e;
      expv[14] = 24'hfac01e;
      expv[15] = 24'hcc5340;
      expv[16] = 24'h0c5340;
      expv[17] = 24'hce2000;
      expv[18] = 24'h801a2e;
      expv[19] = 24'hce0000;
      expv[20] = 24'hd6f353;
      expv[21] = 24'h800000;
      expv[22] = 24'hdab775;
      expv[23] = 24'hcfa000;
      expv[24] = 24'hc672bc;
      expv[25] = 24'h867a52;
      expv[26] = 24'h67da52;
      expv[27] = 24'h779a52;
      expv[28] = 24'h493a52;
      expv[29] = 24'h892a52;
      expv[30] = 24'h8938f7;
      expv[31] = 24'hce0000;
      expv[32] = 24'h800000;
      expv[33] = 24'h801a29;
      expv[34] = 24'h001a29;
      expv[35] = 24'h800a29;
      expv[36] = 24'hc42000;
      expv[37] = 24'hd2e000;
      expv[38] = 24'h800000;
      expv[39] = 24'h800000;
      expv[40] = 24'h801a30;
      expv[41] = 24'hd7f93d;
      expv[42] = 24'h97fc35;
      expv[43] = 24'hd37387;
      expv[44] = 24'h68b387;
      expv[45] = 24'heae387;
      expv[46] = 24'hc0a387;
      expv[47] = 24'h80a387;
      expv[48] = 24'hdf6000;
      expv[49] = 24'hcdd338;
      expv[50] = 24'h4ab338;
      expv[51] = 24'h485338;
      expv[52] = 24'h085338;
      expv[53] = 24'hfa0000;
      expv[54] = 24'h8011ce;
      expv[55] = 24'h0011ce;
      expv[56] = 24'h80152d;
      expv[57] = 24'hcefcab;
      expv[58] = 24'he76000;
      expv[59] = 24'ha772c0;
      expv[60] = 24'h2772c0;
      expv[61] = 24'ha77464;
      expv[62] = 24'hf75d7a;
      expv[63] = 24'h6f7d7a;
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
