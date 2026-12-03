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
    stim[0] = 58'h3509ee31872ebe6;
    stim[1] = 58'h387100ed2edf2aa;
    stim[2] = 58'h149939d25fe1dd8;
    stim[3] = 58'h18f3fbd836149aa;
    stim[4] = 58'h06aa58b7a17fb4c;
    stim[5] = 58'h121fbc93d38b4f4;
    stim[6] = 58'h1908158656c85fe;
    stim[7] = 58'h0f14bb7554c6a4b;
    stim[8] = 58'h035b3e376fa21b4;
    stim[9] = 58'h1da22b022d148bb;
    stim[10] = 58'h12a581f81a96608;
    stim[11] = 58'h0bbcac0e3cc9e27;
    stim[12] = 58'h1a75e62f7bedd4c;
    stim[13] = 58'h0fe502f4b0dfaa5;
    stim[14] = 58'h0b952013f61f3dd;
    stim[15] = 58'h1d29b8308933404;
    stim[16] = 58'h1d97802e3b47620;
    stim[17] = 58'h0daab0d50779bae;
    stim[18] = 58'h1ec9ca6c4e5c9fc;
    stim[19] = 58'h00829b2d1a2ad2a;
    stim[20] = 58'h1edff2d0a58a2b4;
    stim[21] = 58'h0c2723cda1c155b;
    stim[22] = 58'h127ae68ede3d254;
    stim[23] = 58'h016850b62b77891;
    stim[24] = 58'h0feeb49215c92d1;
    stim[25] = 58'h018641cccbacbc8;
    stim[26] = 58'h0eed1c3d67e129e;
    stim[27] = 58'h0e4db5a4d9ccf50;
    stim[28] = 58'h1678fc3ea7abb50;
    stim[29] = 58'h13233cc54e61105;
    stim[30] = 58'h16f45222af1ccfc;
    stim[31] = 58'h0fed19c053b0277;
    stim[32] = 58'h0c59d419d2893d9;
    stim[33] = 58'h08d0ecb82214d3b;
    stim[34] = 58'h19dbf4d1af2b0b2;
    stim[35] = 58'h00a1a254a0af612;
    stim[36] = 58'h09f12c9145c2975;
    stim[37] = 58'h0a983210e8a9845;
    stim[38] = 58'h0a3c1e24e2fb092;
    stim[39] = 58'h17e471968a3a908;
    stim[40] = 58'h067de6a782b27e9;
    stim[41] = 58'h0686cb33a7e97cf;
    stim[42] = 58'h1cf6b90d5261d6d;
    stim[43] = 58'h0e27a31673cbd78;
    stim[44] = 58'h1be4f4cd0cbb540;
    stim[45] = 58'h1f7ef6cd1a73262;
    stim[46] = 58'h1e5cb9295f3aebd;
    stim[47] = 58'h04dc8d6edb595ec;
    stim[48] = 58'h0476ff03c949744;
    stim[49] = 58'h1d0dd237978d1c0;
    stim[50] = 58'h10a520aa4bda59a;
    stim[51] = 58'h14f966e0d6869cf;
    stim[52] = 58'h0054f7c7fd7794d;
    stim[53] = 58'h075322524b1065c;
    stim[54] = 58'h1bc5bf65cbc2305;
    stim[55] = 58'h1dca5e976ae4c22;
    stim[56] = 58'h17f77fccfadcbe5;
    stim[57] = 58'h03d4dbf1fdf4838;
    stim[58] = 58'h09ce213a43db908;
    stim[59] = 58'h18f579e79165072;
    stim[60] = 58'h1529b08bcb735a0;
    stim[61] = 58'h0a16807ad9d7a2d;
    stim[62] = 58'h02eea3684ea3076;
    stim[63] = 58'h110d73aab570795;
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
      expv[5] = 45'h1900000xxxxf;
      expv[6] = 45'h0100000xxxxf;
      expv[7] = 45'h0180000xxxxf;
      expv[8] = 45'h0000000xxxxf;
      expv[9] = 45'h0000000xxxxf;
      expv[10] = 45'h00800024801f;
      expv[11] = 45'h00000024801f;
      expv[12] = 45'h19000024800f;
      expv[13] = 45'h0080000xxxxf;
      expv[14] = 45'h1900000xxxxf;
      expv[15] = 45'h01800002831f;
      expv[16] = 45'h01000002830f;
      expv[17] = 45'h01000002830f;
      expv[18] = 45'h00800002831c;
      expv[19] = 45'h00000002830c;
      expv[20] = 45'h0080000xxxx0;
      expv[21] = 45'h0000000xxxx0;
      expv[22] = 45'h1980000xxxx0;
      expv[23] = 45'h0100000xxxx0;
      expv[24] = 45'h0000000xxxx0;
      expv[25] = 45'h1900000xxxxc;
      expv[26] = 45'h00800002831c;
      expv[27] = 45'h19000002830c;
      expv[28] = 45'h00000002830c;
      expv[29] = 45'h19000002830c;
      expv[30] = 45'h01000002830c;
      expv[31] = 45'h0080000xxxx0;
      expv[32] = 45'h0000000xxxx0;
      expv[33] = 45'h008000028310;
      expv[34] = 45'h000000028310;
      expv[35] = 45'h000000028310;
      expv[36] = 45'h19000002831c;
      expv[37] = 45'h00000002830c;
      expv[38] = 45'h00000002830c;
      expv[39] = 45'h19000002830c;
      expv[40] = 45'h008000208390;
      expv[41] = 45'h000000208390;
      expv[42] = 45'h000000208380;
      expv[43] = 45'h1980000xxxx0;
      expv[44] = 45'h0000000xxxx0;
      expv[45] = 45'h1900000xxxxc;
      expv[46] = 45'h0100000xxxxc;
      expv[47] = 45'h0000000xxxxc;
      expv[48] = 45'h0080000xxxxc;
      expv[49] = 45'h1900000xxxxc;
      expv[50] = 45'h0100000xxxx0;
      expv[51] = 45'h0180000xxxx0;
      expv[52] = 45'h0000000xxxx0;
      expv[53] = 45'h008000208390;
      expv[54] = 45'h000000208380;
      expv[55] = 45'h000000208380;
      expv[56] = 45'h000000208380;
      expv[57] = 45'h000000208380;
      expv[58] = 45'h008000208390;
      expv[59] = 45'h000000208390;
      expv[60] = 45'h190000208390;
      expv[61] = 45'h010000208390;
      expv[62] = 45'h000000208380;
      expv[63] = 45'h190000208380;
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
