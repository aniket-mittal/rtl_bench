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
    stim[0] = 58'h38386f22ab059f1;
    stim[1] = 58'h2f1fe3e02370acd;
    stim[2] = 58'h02d1603356f2e41;
    stim[3] = 58'h0443dc23800c11c;
    stim[4] = 58'h0db86140d593d40;
    stim[5] = 58'h143df305d6251f5;
    stim[6] = 58'h0e8028f80c51363;
    stim[7] = 58'h0c5954a515e1640;
    stim[8] = 58'h01c62ab898b5bd6;
    stim[9] = 58'h0f5cae22214dde9;
    stim[10] = 58'h0970d4458dc9847;
    stim[11] = 58'h1878ae211058e29;
    stim[12] = 58'h0a93106bc5b9986;
    stim[13] = 58'h1a6e91a55b9e6e9;
    stim[14] = 58'h1b2b783a0fbfc06;
    stim[15] = 58'h0ec92e555d57d74;
    stim[16] = 58'h15134d46e1334bf;
    stim[17] = 58'h13e7067f0c71591;
    stim[18] = 58'h173cc7e523cb35c;
    stim[19] = 58'h0f1dc28e431f21b;
    stim[20] = 58'h05c2232507b2aa4;
    stim[21] = 58'h048c5a60bdcc8ef;
    stim[22] = 58'h0edfb2596cadd15;
    stim[23] = 58'h093350998c42912;
    stim[24] = 58'h197df57d27f62cb;
    stim[25] = 58'h1164e6dd1ca41cf;
    stim[26] = 58'h0537168374014db;
    stim[27] = 58'h0de17398b4d65ce;
    stim[28] = 58'h08235a6f0e4077e;
    stim[29] = 58'h2defb6fa0f87040;
    stim[30] = 58'h1d909e29e6a1a16;
    stim[31] = 58'h05afe0253ddc66f;
    stim[32] = 58'h020c45ffeffb9f8;
    stim[33] = 58'h16937a4ae0d0b4e;
    stim[34] = 58'h13ba2930c1efa79;
    stim[35] = 58'h1d2212dd035a175;
    stim[36] = 58'h1ad30dca48ff508;
    stim[37] = 58'h1393a46a3fe8d59;
    stim[38] = 58'h1bd035ed6d0b239;
    stim[39] = 58'h1328e3c616f3943;
    stim[40] = 58'h1519c5ea3d79dd2;
    stim[41] = 58'h038cf82e7b5f472;
    stim[42] = 58'h00b224f31a9a9d3;
    stim[43] = 58'h07c612cd912eab7;
    stim[44] = 58'h1d26694273b3890;
    stim[45] = 58'h1642ea544973989;
    stim[46] = 58'h39b024ba3cef49b;
    stim[47] = 58'h1884ecfb5fc7c2d;
    stim[48] = 58'h3d337ad103436e5;
    stim[49] = 58'h1568a22b4c1d649;
    stim[50] = 58'h18fa2d3d6275f6a;
    stim[51] = 58'h0d2ca09846d7a33;
    stim[52] = 58'h05af9620049f10a;
    stim[53] = 58'h174c1e2cab53762;
    stim[54] = 58'h05726107a1adc08;
    stim[55] = 58'h15658e56ec2fcc9;
    stim[56] = 58'h16ba47fb0350d47;
    stim[57] = 58'h0f5a78cd867bca3;
    stim[58] = 58'h06e17f711003fa9;
    stim[59] = 58'h17a375f2f635a91;
    stim[60] = 58'h123768406414151;
    stim[61] = 58'h081e79a798d5180;
    stim[62] = 58'h131bc9c0e2e8910;
    stim[63] = 58'h00c94f95315c8c2;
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
      expv[3] = 45'h00000000000f;
      expv[4] = 45'h00800024801f;
      expv[5] = 45'h19000024801f;
      expv[6] = 45'h01000024800f;
      expv[7] = 45'h01000024800f;
      expv[8] = 45'h01000024800f;
      expv[9] = 45'h00000024800f;
      expv[10] = 45'h0080000xxxxf;
      expv[11] = 45'h1900000xxxxf;
      expv[12] = 45'h00800000009f;
      expv[13] = 45'h00000000008f;
      expv[14] = 45'h00800000009f;
      expv[15] = 45'h19000000008f;
      expv[16] = 45'h00000000008f;
      expv[17] = 45'h0080000xxxxf;
      expv[18] = 45'h1900000xxxxf;
      expv[19] = 45'h0100000xxxxf;
      expv[20] = 45'h01800000161f;
      expv[21] = 45'h00000000160f;
      expv[22] = 45'h00800024801f;
      expv[23] = 45'h00000024800f;
      expv[24] = 45'h00000024800f;
      expv[25] = 45'h00800000161f;
      expv[26] = 45'h00000000160f;
      expv[27] = 45'h1980000xxxxf;
      expv[28] = 45'h0100000xxxxf;
      expv[29] = 45'h018000683e9f;
      expv[30] = 45'h000000683e8f;
      expv[31] = 45'h000000683e8f;
      expv[32] = 45'h00800000009f;
      expv[33] = 45'h00000000009f;
      expv[34] = 45'h00000000008f;
      expv[35] = 45'h19800000161f;
      expv[36] = 45'h01000000160f;
      expv[37] = 45'h0180000xxxxf;
      expv[38] = 45'h0000000xxxxf;
      expv[39] = 45'h0000000xxxxf;
      expv[40] = 45'h1900000xxxxf;
      expv[41] = 45'h0000000xxxxf;
      expv[42] = 45'h0000000xxxxf;
      expv[43] = 45'h0000000xxxxf;
      expv[44] = 45'h0000000xxxxf;
      expv[45] = 45'h1900000xxxxf;
      expv[46] = 45'h00800020801f;
      expv[47] = 45'h00000020800f;
      expv[48] = 45'h0080000xxxxf;
      expv[49] = 45'h0000000xxxxf;
      expv[50] = 45'h19800000009f;
      expv[51] = 45'h00000000009f;
      expv[52] = 45'h19000000009f;
      expv[53] = 45'h01000000009f;
      expv[54] = 45'h01000000009f;
      expv[55] = 45'h00000000009f;
      expv[56] = 45'h19000000009f;
      expv[57] = 45'h00000000008f;
      expv[58] = 45'h00000000008f;
      expv[59] = 45'h19800000009f;
      expv[60] = 45'h00000000009f;
      expv[61] = 45'h00000000009f;
      expv[62] = 45'h00000000009f;
      expv[63] = 45'h00000000009f;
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
