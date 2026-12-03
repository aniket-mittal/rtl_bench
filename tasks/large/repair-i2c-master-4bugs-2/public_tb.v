// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 58;
  localparam OW = 45;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_master_axil dut (
    .clk(clk),
    .rst(in_vec[57:57]),
    .s_axil_awaddr(in_vec[56:53]),
    .s_axil_awprot(in_vec[52:50]),
    .s_axil_awvalid(in_vec[49:49]),
    .s_axil_wdata(in_vec[48:17]),
    .s_axil_wstrb(in_vec[16:13]),
    .s_axil_wvalid(in_vec[12:12]),
    .s_axil_bready(in_vec[11:11]),
    .s_axil_araddr(in_vec[10:7]),
    .s_axil_arprot(in_vec[6:4]),
    .s_axil_arvalid(in_vec[3:3]),
    .s_axil_rready(in_vec[2:2]),
    .i2c_scl_i(in_vec[1:1]),
    .i2c_sda_i(in_vec[0:0]),
    .s_axil_awready(out_vec[44:44]),
    .s_axil_wready(out_vec[43:43]),
    .s_axil_bresp(out_vec[42:41]),
    .s_axil_bvalid(out_vec[40:40]),
    .s_axil_arready(out_vec[39:39]),
    .s_axil_rdata(out_vec[38:7]),
    .s_axil_rresp(out_vec[6:5]),
    .s_axil_rvalid(out_vec[4:4]),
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
    stim[0] = 58'h3392615693c71d2;
    stim[1] = 58'h31dac19cc1b651c;
    stim[2] = 58'h167fe5696362119;
    stim[3] = 58'h0b7b6a72d8ce7b4;
    stim[4] = 58'h1546483dc943519;
    stim[5] = 58'h13c89446f73a6f9;
    stim[6] = 58'h17da269aa131c03;
    stim[7] = 58'h07b66fe871b7349;
    stim[8] = 58'h0a99bd4df976883;
    stim[9] = 58'h139fc54a7a5f194;
    stim[10] = 58'h1a5179325ce0f08;
    stim[11] = 58'h0c6ecebe8e0ee77;
    stim[12] = 58'h17e61efdb73592d;
    stim[13] = 58'h027c18dc7582d89;
    stim[14] = 58'h06a37526f9948c5;
    stim[15] = 58'h1772ab73c560828;
    stim[16] = 58'h06be56da66d09f1;
    stim[17] = 58'h073eb7fbfcfd5be;
    stim[18] = 58'h2db74c37ff77fa1;
    stim[19] = 58'h14af9d932290b80;
    stim[20] = 58'h16a885b39115445;
    stim[21] = 58'h0e5b1a611a21ebd;
    stim[22] = 58'h11069abafd2c2b1;
    stim[23] = 58'h13be04f5daa8450;
    stim[24] = 58'h04c46519e35df2d;
    stim[25] = 58'h0043eb1f68863ce;
    stim[26] = 58'h1cdeba9a08dae66;
    stim[27] = 58'h110e94553ec0f4e;
    stim[28] = 58'h1183f7417484e10;
    stim[29] = 58'h09deb4d39bd650b;
    stim[30] = 58'h11e7a186e6e9f1c;
    stim[31] = 58'h1d19adc10035ee7;
    stim[32] = 58'h09befe2b66608eb;
    stim[33] = 58'h0089d9809d6bc2a;
    stim[34] = 58'h1c26bbd1784fb07;
    stim[35] = 58'h103fa01dedc455f;
    stim[36] = 58'h020b1d410fe22d3;
    stim[37] = 58'h0c74b1dd9bb5c64;
    stim[38] = 58'h09ae08e41a39373;
    stim[39] = 58'h0c28f5d542b0c73;
    stim[40] = 58'h0eec7feb2154b38;
    stim[41] = 58'h07ab3feb76edc68;
    stim[42] = 58'h079370f11106fa0;
    stim[43] = 58'h14d942e2c8d41da;
    stim[44] = 58'h0a2f1f18f3114c8;
    stim[45] = 58'h003cafcde64427d;
    stim[46] = 58'h0f598286a6dbc41;
    stim[47] = 58'h189921ad44a1f38;
    stim[48] = 58'h15103da67c4b9b1;
    stim[49] = 58'h148d42faaa756fd;
    stim[50] = 58'h1287eb1f6cddd57;
    stim[51] = 58'h124952bd262335d;
    stim[52] = 58'h1e20548ce16d7c8;
    stim[53] = 58'h082260cefc7fa6d;
    stim[54] = 58'h1815511d2928389;
    stim[55] = 58'h163b30e58814e47;
    stim[56] = 58'h0e911eb11e9ec38;
    stim[57] = 58'h18862a3e349cc20;
    stim[58] = 58'h023c1d483ef09d6;
    stim[59] = 58'h1ce0e9b17bd1c28;
    stim[60] = 58'h150c7ef17404ac3;
    stim[61] = 58'h05e04198a52ad5d;
    stim[62] = 58'h12da60afa5f41fc;
    stim[63] = 58'h08740c946abb740;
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
      expv[0] = 45'h00000000000f;
      expv[1] = 45'h00000000000f;
      expv[2] = 45'h0000000xxxxf;
      expv[3] = 45'h00800024801f;
      expv[4] = 45'h00000024800f;
      expv[5] = 45'h0080000xxxxf;
      expv[6] = 45'h0000000xxxxf;
      expv[7] = 45'h0000000xxxxf;
      expv[8] = 45'h1900000xxxxf;
      expv[9] = 45'h0000000xxxxf;
      expv[10] = 45'h0000000xxxxf;
      expv[11] = 45'h00800000009f;
      expv[12] = 45'h00000000008f;
      expv[13] = 45'h19800024801f;
      expv[14] = 45'h00000024801f;
      expv[15] = 45'h00000024800f;
      expv[16] = 45'h00800024801f;
      expv[17] = 45'h00000024801f;
      expv[18] = 45'h19000024800f;
      expv[19] = 45'h00000024800f;
      expv[20] = 45'h00000024800f;
      expv[21] = 45'h19000024800f;
      expv[22] = 45'h00800000009f;
      expv[23] = 45'h00000000009f;
      expv[24] = 45'h00000000009f;
      expv[25] = 45'h00000000008f;
      expv[26] = 45'h00800000001f;
      expv[27] = 45'h00000000000f;
      expv[28] = 45'h00800000009f;
      expv[29] = 45'h00000000009f;
      expv[30] = 45'h00000000009f;
      expv[31] = 45'h19000000008f;
      expv[32] = 45'h00000000008f;
      expv[33] = 45'h00800024801f;
      expv[34] = 45'h00000024801f;
      expv[35] = 45'h19000024800f;
      expv[36] = 45'h0180000xxxxf;
      expv[37] = 45'h0100000xxxxf;
      expv[38] = 45'h0000000xxxxf;
      expv[39] = 45'h1900000xxxxf;
      expv[40] = 45'h0000000xxxxf;
      expv[41] = 45'h00800000001f;
      expv[42] = 45'h19000000001f;
      expv[43] = 45'h00000000001f;
      expv[44] = 45'h00000000001f;
      expv[45] = 45'h19000000001f;
      expv[46] = 45'h01000000000f;
      expv[47] = 45'h00000000000f;
      expv[48] = 45'h00800045e11f;
      expv[49] = 45'h00000045e11f;
      expv[50] = 45'h00000045e10f;
      expv[51] = 45'h00000045e10f;
      expv[52] = 45'h00800000001f;
      expv[53] = 45'h19000000001f;
      expv[54] = 45'h00000000000f;
      expv[55] = 45'h00800000001f;
      expv[56] = 45'h00000000000f;
      expv[57] = 45'h0080000xxxxf;
      expv[58] = 45'h0000000xxxxf;
      expv[59] = 45'h0000000xxxxf;
      expv[60] = 45'h1980000xxxxf;
      expv[61] = 45'h0000000xxxxf;
      expv[62] = 45'h0000000xxxxf;
      expv[63] = 45'h00800024801f;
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
