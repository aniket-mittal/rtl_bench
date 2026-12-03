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
    stim[0] = 58'h20044c5373e0de8;
    stim[1] = 58'h20b40ee838c8b2f;
    stim[2] = 58'h19a4d669cbd3e3d;
    stim[3] = 58'h039b5bb314b5c84;
    stim[4] = 58'h0faa1a8652eb875;
    stim[5] = 58'h028a3f16310f3fb;
    stim[6] = 58'h1ffac996a67b80c;
    stim[7] = 58'h16d2da9395527a3;
    stim[8] = 58'h3e9b2f4c46b5270;
    stim[9] = 58'h0c8c0dc32503a07;
    stim[10] = 58'h11dd84c9779671a;
    stim[11] = 58'h0c6be51b665c715;
    stim[12] = 58'h125c04bcf8c34a0;
    stim[13] = 58'h1a63ea20482ee55;
    stim[14] = 58'h03f2dc3fc12c58f;
    stim[15] = 58'h1d012e5d9b53f37;
    stim[16] = 58'h110cb07e47e91dc;
    stim[17] = 58'h15c82ecfacd6d73;
    stim[18] = 58'h01ea5a41db0df1f;
    stim[19] = 58'h1b1c63422c9fd8f;
    stim[20] = 58'h0d5027ac346e6f5;
    stim[21] = 58'h047b9a875b3675f;
    stim[22] = 58'h04d0b273aa6db5d;
    stim[23] = 58'h0a298605e1b06e6;
    stim[24] = 58'h128039ab0c0c27c;
    stim[25] = 58'h26baace07e212da;
    stim[26] = 58'h15c9af92c3f933a;
    stim[27] = 58'h0d7b71d64f04aad;
    stim[28] = 58'h12b2ea15b41edd2;
    stim[29] = 58'h049528fb230f43b;
    stim[30] = 58'h1776b1b6503ce00;
    stim[31] = 58'h12c8fbfc6fd3834;
    stim[32] = 58'h19235c00da450d9;
    stim[33] = 58'h04f6747defa63a1;
    stim[34] = 58'h1a98aecdee1b341;
    stim[35] = 58'h11434ffc1cfed50;
    stim[36] = 58'h1bace243d7ab33a;
    stim[37] = 58'h1b6ecaf8458ac30;
    stim[38] = 58'h0830f3efab27f20;
    stim[39] = 58'h1f3fa8b66834eb8;
    stim[40] = 58'h135c730839f6564;
    stim[41] = 58'h1cb561b234b7703;
    stim[42] = 58'h0e2d455aedc3eb0;
    stim[43] = 58'h1e6a102beeed571;
    stim[44] = 58'h10fa651c1a21f63;
    stim[45] = 58'h078efbf7e58a3f3;
    stim[46] = 58'h168121fefdf7545;
    stim[47] = 58'h101c43e4268c425;
    stim[48] = 58'h1d1ea9a227dd10a;
    stim[49] = 58'h12eb824ea6986e8;
    stim[50] = 58'h15ab0708df01b0a;
    stim[51] = 58'h0b5c6bcf6cd90be;
    stim[52] = 58'h1c0860c6e31ae08;
    stim[53] = 58'h0c42840a3971717;
    stim[54] = 58'h1db305d1a43002e;
    stim[55] = 58'h0ae47f7b8a0062e;
    stim[56] = 58'h1f69ae311d25418;
    stim[57] = 58'h17a1842819c8659;
    stim[58] = 58'h0b552aa33b7feaf;
    stim[59] = 58'h1e7fae4880612fb;
    stim[60] = 58'h133c1045bca7f51;
    stim[61] = 58'h119dd69096d0651;
    stim[62] = 58'h18b6261458e20ae;
    stim[63] = 58'h03ae1105bcb5b1c;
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
      expv[1] = 45'h0000000xxxxf;
      expv[2] = 45'h00000000000f;
      expv[3] = 45'h19800000009f;
      expv[4] = 45'h00000000008f;
      expv[5] = 45'h19000000008f;
      expv[6] = 45'h018000000b9f;
      expv[7] = 45'h000000000b8f;
      expv[8] = 45'h000000000b8f;
      expv[9] = 45'h000000000b8f;
      expv[10] = 45'h000000000b8f;
      expv[11] = 45'h00800000009f;
      expv[12] = 45'h00000000008f;
      expv[13] = 45'h00000000008f;
      expv[14] = 45'h00000000008f;
      expv[15] = 45'h0080000xxxxf;
      expv[16] = 45'h0000000xxxxf;
      expv[17] = 45'h00800024821f;
      expv[18] = 45'h00000024821f;
      expv[19] = 45'h19000024820f;
      expv[20] = 45'h0080000xxxxf;
      expv[21] = 45'h0000000xxxxf;
      expv[22] = 45'h00800000009f;
      expv[23] = 45'h00000000008f;
      expv[24] = 45'h00000000008f;
      expv[25] = 45'h008000000b9f;
      expv[26] = 45'h000000000b8f;
      expv[27] = 45'h008000000b9f;
      expv[28] = 45'h000000000b8f;
      expv[29] = 45'h000000000b8f;
      expv[30] = 45'h0080000xxxxf;
      expv[31] = 45'h0000000xxxxf;
      expv[32] = 45'h0000000xxxxf;
      expv[33] = 45'h19800024801f;
      expv[34] = 45'h01000024801f;
      expv[35] = 45'h01000024801f;
      expv[36] = 45'h00000024801f;
      expv[37] = 45'h19000024801f;
      expv[38] = 45'h00000024801f;
      expv[39] = 45'h19000024801f;
      expv[40] = 45'h00000024801f;
      expv[41] = 45'h00000024800f;
      expv[42] = 45'h19000024800f;
      expv[43] = 45'h00000024800c;
      expv[44] = 45'h19000024800c;
      expv[45] = 45'h00000024800c;
      expv[46] = 45'h00000024800c;
      expv[47] = 45'h00000024800c;
      expv[48] = 45'h00000024800c;
      expv[49] = 45'h00800024809c;
      expv[50] = 45'h00000024809c;
      expv[51] = 45'h19000024809c;
      expv[52] = 45'h01000024808c;
      expv[53] = 45'h0080002fd29c;
      expv[54] = 45'h0000002fd28c;
      expv[55] = 45'h00800024829c;
      expv[56] = 45'h00000024828c;
      expv[57] = 45'h1980000xxxxc;
      expv[58] = 45'h0100000xxxxc;
      expv[59] = 45'h0000000xxxxc;
      expv[60] = 45'h1980000eac9c;
      expv[61] = 45'h0000000eac9c;
      expv[62] = 45'h0000000eac9c;
      expv[63] = 45'h0000000eac8c;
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
