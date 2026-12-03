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
    stim[0] = 58'h375e2cd67b79d44;
    stim[1] = 58'h3e007389ed0d0e6;
    stim[2] = 58'h0f84d846b84550b;
    stim[3] = 58'h17104e4fd3a5ad2;
    stim[4] = 58'h03cf465b48e72e6;
    stim[5] = 58'h027948f69690cd2;
    stim[6] = 58'h145300395e00799;
    stim[7] = 58'h2ddf95d31c5d50a;
    stim[8] = 58'h0102791c99a71a0;
    stim[9] = 58'h1543e5f570aa3f9;
    stim[10] = 58'h16e659763e47f88;
    stim[11] = 58'h1db5c1d7004bb82;
    stim[12] = 58'h14d88fa428f4929;
    stim[13] = 58'h150933da2b7283e;
    stim[14] = 58'h1f7f6cd2f8be06a;
    stim[15] = 58'h16673fec9a420b7;
    stim[16] = 58'h12d851b4e9ab9f3;
    stim[17] = 58'h150e5e3fe57934a;
    stim[18] = 58'h16bd453504fe1da;
    stim[19] = 58'h19c3c88f74dfabd;
    stim[20] = 58'h085ebab2910a771;
    stim[21] = 58'h1215491fbad34a3;
    stim[22] = 58'h1ad1ed796bdd67f;
    stim[23] = 58'h19d7dcd28957be4;
    stim[24] = 58'h1da993a9d7bc99c;
    stim[25] = 58'h13cfd4c9f0c1c1a;
    stim[26] = 58'h164f02b7dd8013e;
    stim[27] = 58'h19cd58c36d5431d;
    stim[28] = 58'h12c6f5531c5853d;
    stim[29] = 58'h1e1bd436d9437ec;
    stim[30] = 58'h093ac9929dbf092;
    stim[31] = 58'h1e1e5f57a3c7171;
    stim[32] = 58'h16e7d35c891f8a4;
    stim[33] = 58'h0a8e4d83ebac1d6;
    stim[34] = 58'h170c97531ceda0a;
    stim[35] = 58'h0a80bb678ec7d06;
    stim[36] = 58'h1534e2d68781073;
    stim[37] = 58'h1c53a0e16fa70d9;
    stim[38] = 58'h0ea9a0fd9ad57e5;
    stim[39] = 58'h077a99a0149e476;
    stim[40] = 58'h0a9629fe4be8086;
    stim[41] = 58'h1aff551606a47c1;
    stim[42] = 58'h1bcb2b07c699a5a;
    stim[43] = 58'h1b533adecc288f8;
    stim[44] = 58'h1ab144798a4c8f2;
    stim[45] = 58'h0d725110512e0a3;
    stim[46] = 58'h08ed4ce6e9363e8;
    stim[47] = 58'h176a97076b35e5e;
    stim[48] = 58'h1d8619dc9cdc4cd;
    stim[49] = 58'h1ba71ce3e8aa7aa;
    stim[50] = 58'h131c21125c54e7e;
    stim[51] = 58'h0f026efc72144d6;
    stim[52] = 58'h1eac914f0fb4357;
    stim[53] = 58'h019020480c978e7;
    stim[54] = 58'h046b686524593c5;
    stim[55] = 58'h011cb1f0cacd3ab;
    stim[56] = 58'h13d13e4db839ee9;
    stim[57] = 58'h02e0d41ac162773;
    stim[58] = 58'h26706bf5fcff42d;
    stim[59] = 58'h0c9ec554d9ea0b9;
    stim[60] = 58'h1c5a85a12f1c2ed;
    stim[61] = 58'h16c9934495872bd;
    stim[62] = 58'h11963b8a3667623;
    stim[63] = 58'h1622d1c91e48c1a;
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
      expv[2] = 45'h00000000000f;
      expv[3] = 45'h0080000xxxxf;
      expv[4] = 45'h0000000xxxxf;
      expv[5] = 45'h0000000xxxxf;
      expv[6] = 45'h0000000xxxxf;
      expv[7] = 45'h00800000009f;
      expv[8] = 45'h00000000008f;
      expv[9] = 45'h00000000008f;
      expv[10] = 45'h00800000001f;
      expv[11] = 45'h19000000001f;
      expv[12] = 45'h00000000001f;
      expv[13] = 45'h00000000001f;
      expv[14] = 45'h00000000000f;
      expv[15] = 45'h00800020821f;
      expv[16] = 45'h00000020820f;
      expv[17] = 45'h00000020820f;
      expv[18] = 45'h00800000001f;
      expv[19] = 45'h00000000001f;
      expv[20] = 45'h00000000000f;
      expv[21] = 45'h00000000000f;
      expv[22] = 45'h00000000000f;
      expv[23] = 45'h00800000009f;
      expv[24] = 45'h00000000008f;
      expv[25] = 45'h00800020821f;
      expv[26] = 45'h00000020821f;
      expv[27] = 45'h00000020820f;
      expv[28] = 45'h00800000001f;
      expv[29] = 45'h00000000000f;
      expv[30] = 45'h00800000009f;
      expv[31] = 45'h19000000009f;
      expv[32] = 45'h01000000009f;
      expv[33] = 45'h00000000008f;
      expv[34] = 45'h00000000008f;
      expv[35] = 45'h0080000a369f;
      expv[36] = 45'h0000000a368f;
      expv[37] = 45'h1900000a368f;
      expv[38] = 45'h01800020829f;
      expv[39] = 45'h01000020828c;
      expv[40] = 45'h01000020828c;
      expv[41] = 45'h010000208280;
      expv[42] = 45'h010000208280;
      expv[43] = 45'h0080000a3690;
      expv[44] = 45'h0000000a3693;
      expv[45] = 45'h0000000a3693;
      expv[46] = 45'h0000000a369f;
      expv[47] = 45'h0000000a369f;
      expv[48] = 45'h1900000a368f;
      expv[49] = 45'h0180000xxxxf;
      expv[50] = 45'h0100000xxxx3;
      expv[51] = 45'h0000000xxxx3;
      expv[52] = 45'h0000000xxxx3;
      expv[53] = 45'h0000000xxxx3;
      expv[54] = 45'h0000000xxxx3;
      expv[55] = 45'h1900000xxxxf;
      expv[56] = 45'h0180000a369f;
      expv[57] = 45'h0000000a369f;
      expv[58] = 45'h0000000a369f;
      expv[59] = 45'h0000000a368f;
      expv[60] = 45'h00800024801f;
      expv[61] = 45'h00000024800f;
      expv[62] = 45'h0080000a369f;
      expv[63] = 45'h0000000a369f;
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
