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
    stim[0] = 58'h25bcf7cb841b3ac;
    stim[1] = 58'h2a496dbc5bd3d3d;
    stim[2] = 58'h0ce04ffb7f54d32;
    stim[3] = 58'h05d4973d43a7961;
    stim[4] = 58'h02e1ae1f90614b9;
    stim[5] = 58'h0ed666d914dc865;
    stim[6] = 58'h0dd48592f466e1a;
    stim[7] = 58'h0694516433755ea;
    stim[8] = 58'h17524f67e3b2682;
    stim[9] = 58'h08ad8bcc9164fb5;
    stim[10] = 58'h0588d19142a885b;
    stim[11] = 58'h1f9b54212308195;
    stim[12] = 58'h0e8d5199547359d;
    stim[13] = 58'h18cbc71ecdaeeb3;
    stim[14] = 58'h08194345a7d5c32;
    stim[15] = 58'h017649957541a9a;
    stim[16] = 58'h16955d4f7d59f10;
    stim[17] = 58'h0374cd9f69d3050;
    stim[18] = 58'h0b0fb6f0050d8d7;
    stim[19] = 58'h016719b1fe504db;
    stim[20] = 58'h10bd1420f1de4c0;
    stim[21] = 58'h180dcff765b3c31;
    stim[22] = 58'h00ad05be263622e;
    stim[23] = 58'h1ed5dc4b8e60bfe;
    stim[24] = 58'h1526530f7635d38;
    stim[25] = 58'h1c0e05117802e6e;
    stim[26] = 58'h103442b12e39af4;
    stim[27] = 58'h0a7d8c7d26aaa02;
    stim[28] = 58'h1f0ccf9cb24e8f9;
    stim[29] = 58'h26330a1ba0f1c49;
    stim[30] = 58'h1cd62861bfd377f;
    stim[31] = 58'h2065369d7d3b425;
    stim[32] = 58'h163f62b8849bf7c;
    stim[33] = 58'h0120ecc9bb29485;
    stim[34] = 58'h0acf7601acd35ec;
    stim[35] = 58'h0f1957b4af36c8c;
    stim[36] = 58'h08eb7bcbfb7961c;
    stim[37] = 58'h1645fdc8cf4abe4;
    stim[38] = 58'h0347983c7cbbd81;
    stim[39] = 58'h09547ced0d6b986;
    stim[40] = 58'h1d74e11aa98af50;
    stim[41] = 58'h1ffb46b2b83607e;
    stim[42] = 58'h0c1c70ff825d7d1;
    stim[43] = 58'h0cf4137f9363ac3;
    stim[44] = 58'h1ab06ab2a28bd60;
    stim[45] = 58'h098773cf741f48e;
    stim[46] = 58'h0fbf1e5abf401e9;
    stim[47] = 58'h0f29c4ef12581c9;
    stim[48] = 58'h130250714445a30;
    stim[49] = 58'h15e074638037462;
    stim[50] = 58'h1d72208e8eced82;
    stim[51] = 58'h0cf7f3493b62457;
    stim[52] = 58'h18e54586da0eadc;
    stim[53] = 58'h1f10080aceeb2ab;
    stim[54] = 58'h03712cdb49f51de;
    stim[55] = 58'h11c50bd780f9d0a;
    stim[56] = 58'h004cba731122a2e;
    stim[57] = 58'h134be00a8c36d72;
    stim[58] = 58'h11044db815b3c2f;
    stim[59] = 58'h12ac492b0e89c9b;
    stim[60] = 58'h1f8c074d2f5839c;
    stim[61] = 58'h1f5702cbb8be8c7;
    stim[62] = 58'h03b3959f72aa89f;
    stim[63] = 58'h06e6812985aaf23;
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
      expv[3] = 45'h0000000xxxxf;
      expv[4] = 45'h0000000xxxxf;
      expv[5] = 45'h1980000xxxxf;
      expv[6] = 45'h0000000xxxxf;
      expv[7] = 45'h00800000009f;
      expv[8] = 45'h00000000009f;
      expv[9] = 45'h00000000009f;
      expv[10] = 45'h00000000008f;
      expv[11] = 45'h00800024821f;
      expv[12] = 45'h00000024820f;
      expv[13] = 45'h0080000xxxxf;
      expv[14] = 45'h0000000xxxxf;
      expv[15] = 45'h0000000xxxxf;
      expv[16] = 45'h1900000xxxxf;
      expv[17] = 45'h0000000xxxxf;
      expv[18] = 45'h1900000xxxxf;
      expv[19] = 45'h0000000xxxxf;
      expv[20] = 45'h0080000xxxxf;
      expv[21] = 45'h0000000xxxxf;
      expv[22] = 45'h0000000xxxxf;
      expv[23] = 45'h0000000xxxxf;
      expv[24] = 45'h00800000001f;
      expv[25] = 45'h19000000001f;
      expv[26] = 45'h00000000000f;
      expv[27] = 45'h19000000000f;
      expv[28] = 45'h00000000000f;
      expv[29] = 45'h00800024821f;
      expv[30] = 45'h00000024820f;
      expv[31] = 45'h00800000009f;
      expv[32] = 45'h00000000008f;
      expv[33] = 45'h19800000009f;
      expv[34] = 45'h01000000008f;
      expv[35] = 45'h0180000xxxxf;
      expv[36] = 45'h0000000xxxxf;
      expv[37] = 45'h19800000009f;
      expv[38] = 45'h00000000008f;
      expv[39] = 45'h00000000008f;
      expv[40] = 45'h00000000008f;
      expv[41] = 45'h00000000008f;
      expv[42] = 45'h00800020821f;
      expv[43] = 45'h00000020821f;
      expv[44] = 45'h19000020821f;
      expv[45] = 45'h00000020821f;
      expv[46] = 45'h00000020820f;
      expv[47] = 45'h00800020821f;
      expv[48] = 45'h00000020821f;
      expv[49] = 45'h00000020821f;
      expv[50] = 45'h19000020821f;
      expv[51] = 45'h00000020821f;
      expv[52] = 45'h00000020820f;
      expv[53] = 45'h008000000d9f;
      expv[54] = 45'h000000000d9f;
      expv[55] = 45'h190000000d8f;
      expv[56] = 45'h0080000xxxxf;
      expv[57] = 45'h0000000xxxxf;
      expv[58] = 45'h0000000xxxxf;
      expv[59] = 45'h0080000xxxxf;
      expv[60] = 45'h1900000xxxxf;
      expv[61] = 45'h0100000xxxxf;
      expv[62] = 45'h0000000xxxxf;
      expv[63] = 45'h00800020801f;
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
