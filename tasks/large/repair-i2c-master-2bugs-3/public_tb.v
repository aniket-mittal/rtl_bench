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
    stim[0] = 58'h28bd9b676db9c58;
    stim[1] = 58'h3e69a9862f8c4e4;
    stim[2] = 58'h1b895b2370c4bce;
    stim[3] = 58'h2307b10ce6d33d7;
    stim[4] = 58'h09eed436c67d2de;
    stim[5] = 58'h14745c26990dea7;
    stim[6] = 58'h0eefe68dc11502e;
    stim[7] = 58'h0fb653f1f19f5cc;
    stim[8] = 58'h1d9bfb4002aa764;
    stim[9] = 58'h0a9b2da2911c164;
    stim[10] = 58'h10dc943c2a19301;
    stim[11] = 58'h16d2478981e156a;
    stim[12] = 58'h1c6fb957d6380bf;
    stim[13] = 58'h052ef0413c3af9b;
    stim[14] = 58'h1f6b49207e062e8;
    stim[15] = 58'h194ff076ebda8d9;
    stim[16] = 58'h0bb355aafba5760;
    stim[17] = 58'h0041e478a391740;
    stim[18] = 58'h19d1eb241c23f64;
    stim[19] = 58'h14f129a920ba97d;
    stim[20] = 58'h176c3635705263c;
    stim[21] = 58'h0546ab11e9b92b7;
    stim[22] = 58'h02bea65721fab1a;
    stim[23] = 58'h1b5cafee923dbea;
    stim[24] = 58'h1428f67588b59bd;
    stim[25] = 58'h01a806e79516fbe;
    stim[26] = 58'h03272f71f95ef52;
    stim[27] = 58'h07e3c58bade8366;
    stim[28] = 58'h258fa13cb74da4b;
    stim[29] = 58'h0d70f0b6d94350f;
    stim[30] = 58'h1163730bbdac302;
    stim[31] = 58'h16ff820b2db8088;
    stim[32] = 58'h1920c51a71ed146;
    stim[33] = 58'h1156e0f6690754d;
    stim[34] = 58'h0a2c7092a274704;
    stim[35] = 58'h15ac4f6260e6dca;
    stim[36] = 58'h0afd24be4ebaf52;
    stim[37] = 58'h09c1cd06934346d;
    stim[38] = 58'h319f6fa1cfacdb7;
    stim[39] = 58'h03936250e4ff939;
    stim[40] = 58'h12ee7cf429c962c;
    stim[41] = 58'h1392b9a1012e18a;
    stim[42] = 58'h00cd3fd0695e636;
    stim[43] = 58'h1e5730c4befd3b5;
    stim[44] = 58'h10dd699f241d5ff;
    stim[45] = 58'h0dd1d484733f9e5;
    stim[46] = 58'h063d3ded1c6c7b2;
    stim[47] = 58'h0b600aa19f8bf59;
    stim[48] = 58'h0c931664a8c31d1;
    stim[49] = 58'h12cf1b4e46fffe1;
    stim[50] = 58'h14a248d2113a55d;
    stim[51] = 58'h00773f1c6c1d277;
    stim[52] = 58'h0959cce63cced00;
    stim[53] = 58'h0c694389210c295;
    stim[54] = 58'h1fd42b274e3379e;
    stim[55] = 58'h1241beed12f6398;
    stim[56] = 58'h09f89abf7765451;
    stim[57] = 58'h0fc7326a02befa9;
    stim[58] = 58'h0bf63b992f740eb;
    stim[59] = 58'h0596098fb66ec5a;
    stim[60] = 58'h092dd0dfbdf9c4a;
    stim[61] = 58'h17c261de28bf064;
    stim[62] = 58'h150bc7f7c0e784b;
    stim[63] = 58'h057e4fd0a1bf24a;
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
      expv[4] = 45'h00000000000f;
      expv[5] = 45'h19800000001f;
      expv[6] = 45'h00000000000f;
      expv[7] = 45'h19800024821f;
      expv[8] = 45'h01000024820f;
      expv[9] = 45'h01000024820f;
      expv[10] = 45'h01000024820f;
      expv[11] = 45'h01000024820f;
      expv[12] = 45'h0180000xxxxf;
      expv[13] = 45'h0100000xxxxf;
      expv[14] = 45'h00800000009f;
      expv[15] = 45'h00000000009f;
      expv[16] = 45'h00000000009f;
      expv[17] = 45'h19000000009f;
      expv[18] = 45'h01000000009f;
      expv[19] = 45'h00000000008f;
      expv[20] = 45'h00800024801f;
      expv[21] = 45'h00000024800f;
      expv[22] = 45'h00000024800f;
      expv[23] = 45'h0080000b801f;
      expv[24] = 45'h0000000b801f;
      expv[25] = 45'h1900000b800f;
      expv[26] = 45'h00800000009f;
      expv[27] = 45'h00000000009f;
      expv[28] = 45'h00000000008f;
      expv[29] = 45'h0000000b800f;
      expv[30] = 45'h1980000xxxxf;
      expv[31] = 45'h0100000xxxxf;
      expv[32] = 45'h0100000xxxxf;
      expv[33] = 45'h0100000xxxxf;
      expv[34] = 45'h0180000xxxxf;
      expv[35] = 45'h0100000xxxxf;
      expv[36] = 45'h0080000xxxxf;
      expv[37] = 45'h0000000xxxxf;
      expv[38] = 45'h0000000xxxxf;
      expv[39] = 45'h0000000xxxxf;
      expv[40] = 45'h00800024801f;
      expv[41] = 45'h19000024800f;
      expv[42] = 45'h01800024801f;
      expv[43] = 45'h01000024800f;
      expv[44] = 45'h01000024800f;
      expv[45] = 45'h0180000xxxxf;
      expv[46] = 45'h0000000xxxxf;
      expv[47] = 45'h0000000xxxxf;
      expv[48] = 45'h19800000009f;
      expv[49] = 45'h01000000009f;
      expv[50] = 45'h00000000009f;
      expv[51] = 45'h00000000008f;
      expv[52] = 45'h19000000008f;
      expv[53] = 45'h00000000008f;
      expv[54] = 45'h00000000008f;
      expv[55] = 45'h00800000009f;
      expv[56] = 45'h00000000009f;
      expv[57] = 45'h19000000009f;
      expv[58] = 45'h00000000009f;
      expv[59] = 45'h00000000009f;
      expv[60] = 45'h00000000009f;
      expv[61] = 45'h19000000009f;
      expv[62] = 45'h01000000008f;
      expv[63] = 45'h00800024821f;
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
