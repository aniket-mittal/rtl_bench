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
    stim[0] = 58'h2f011f1c3d0c58e;
    stim[1] = 58'h3e7fe9fe6ce96a3;
    stim[2] = 58'h0e800270f89639b;
    stim[3] = 58'h1d8652548f84888;
    stim[4] = 58'h15570216124fb09;
    stim[5] = 58'h18ef3c0b4cade45;
    stim[6] = 58'h1a76f50aa8696ac;
    stim[7] = 58'h1016ca0214d5974;
    stim[8] = 58'h0ddeae1c48547f3;
    stim[9] = 58'h0f67db7698b5f54;
    stim[10] = 58'h04e7c3abe9882c8;
    stim[11] = 58'h01b9ee5e534a123;
    stim[12] = 58'h046e75713c24f54;
    stim[13] = 58'h032e0501f37911d;
    stim[14] = 58'h09608b8efd6cdf5;
    stim[15] = 58'h062c0a70cf00c0d;
    stim[16] = 58'h07c8eec59d21833;
    stim[17] = 58'h172af9b586581b5;
    stim[18] = 58'h13dd351fe179d22;
    stim[19] = 58'h1eab36396f3673c;
    stim[20] = 58'h1f4f98eb418d5f4;
    stim[21] = 58'h17e22e0a2690a95;
    stim[22] = 58'h0528206df3c5e28;
    stim[23] = 58'h16f93f20e6a4de0;
    stim[24] = 58'h1a9d97d9a096a11;
    stim[25] = 58'h171f06a9396c3fe;
    stim[26] = 58'h0ba6820e66af66f;
    stim[27] = 58'h0e407174644739d;
    stim[28] = 58'h15dc64980fa197a;
    stim[29] = 58'h0149958ec7345e9;
    stim[30] = 58'h0d6b22a12c970f2;
    stim[31] = 58'h0b424406b335f5e;
    stim[32] = 58'h09591d00b186bde;
    stim[33] = 58'h166b4a8da400d28;
    stim[34] = 58'h2a95ff01e054955;
    stim[35] = 58'h0ff0a2608485625;
    stim[36] = 58'h00a6028502af6d5;
    stim[37] = 58'h05a3e527a51f724;
    stim[38] = 58'h0bba6ad74d0b076;
    stim[39] = 58'h0a25849e4027c7f;
    stim[40] = 58'h39919b8a2d07986;
    stim[41] = 58'h1d261af0f34cff7;
    stim[42] = 58'h150842bf805f2d4;
    stim[43] = 58'h009b84be0579cd1;
    stim[44] = 58'h1a4a1500778d3b7;
    stim[45] = 58'h0267b6699ec169c;
    stim[46] = 58'h0c4f78cea27d29e;
    stim[47] = 58'h0c5eda74c3e4f02;
    stim[48] = 58'h0920ec2ee61020a;
    stim[49] = 58'h0b13763b171a82c;
    stim[50] = 58'h0ffd6c7e7c016d2;
    stim[51] = 58'h153f428280c6902;
    stim[52] = 58'h0d81da85d7464fc;
    stim[53] = 58'h133581de38d3121;
    stim[54] = 58'h072023951633d6e;
    stim[55] = 58'h09911f58fb6ef90;
    stim[56] = 58'h098ddd68f18c4ef;
    stim[57] = 58'h0d2bb70a3b53625;
    stim[58] = 58'h0a30c4383608f06;
    stim[59] = 58'h1607c1d8165c92c;
    stim[60] = 58'h06c6fd0b9912f87;
    stim[61] = 58'h020afe0740bf6f8;
    stim[62] = 58'h0bcaf308ab30025;
    stim[63] = 58'h142c8420da6826c;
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
      expv[2] = 45'h0000000xxxxf;
      expv[3] = 45'h00800000001f;
      expv[4] = 45'h00000000001f;
      expv[5] = 45'h00000000001f;
      expv[6] = 45'h19000000000f;
      expv[7] = 45'h0180002d009f;
      expv[8] = 45'h0000002d008f;
      expv[9] = 45'h0000002d008f;
      expv[10] = 45'h1900002d008f;
      expv[11] = 45'h0180000a001f;
      expv[12] = 45'h0100000a001f;
      expv[13] = 45'h0000000a000f;
      expv[14] = 45'h19800024001c;
      expv[15] = 45'h00000024000c;
      expv[16] = 45'h0080000xxxxc;
      expv[17] = 45'h0000000xxxxc;
      expv[18] = 45'h0000000xxxxc;
      expv[19] = 45'h0000000xxxxc;
      expv[20] = 45'h0080002d009c;
      expv[21] = 45'h0000002d008c;
      expv[22] = 45'h0000002d008c;
      expv[23] = 45'h1980002d009c;
      expv[24] = 45'h0000002d009c;
      expv[25] = 45'h0000002d009c;
      expv[26] = 45'h0000002d008c;
      expv[27] = 45'h1980002d009c;
      expv[28] = 45'h0100002d008c;
      expv[29] = 45'h00800024809c;
      expv[30] = 45'h00000024809c;
      expv[31] = 45'h19000024809c;
      expv[32] = 45'h00000024808c;
      expv[33] = 45'h00800004b21c;
      expv[34] = 45'h00000004b21c;
      expv[35] = 45'h00000004b20f;
      expv[36] = 45'h19000004b20f;
      expv[37] = 45'h01000004b20f;
      expv[38] = 45'h01000004b20f;
      expv[39] = 45'h01000004b20f;
      expv[40] = 45'h0080000xxxxc;
      expv[41] = 45'h0000000xxxxf;
      expv[42] = 45'h0000000xxxxf;
      expv[43] = 45'h0000000xxxxf;
      expv[44] = 45'h0000000xxxxf;
      expv[45] = 45'h0000000xxxxf;
      expv[46] = 45'h19800000009f;
      expv[47] = 45'h01000000008f;
      expv[48] = 45'h00000000008f;
      expv[49] = 45'h00800002321f;
      expv[50] = 45'h00000002320f;
      expv[51] = 45'h19000002320f;
      expv[52] = 45'h00000002320f;
      expv[53] = 45'h0080000xxxxf;
      expv[54] = 45'h1900000xxxxf;
      expv[55] = 45'h0000000xxxxf;
      expv[56] = 45'h0000000xxxxf;
      expv[57] = 45'h0080000xxxxf;
      expv[58] = 45'h1900000xxxxf;
      expv[59] = 45'h0000000xxxxf;
      expv[60] = 45'h00800020801f;
      expv[61] = 45'h00000020800f;
      expv[62] = 45'h00800000009f;
      expv[63] = 45'h00000000008f;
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
