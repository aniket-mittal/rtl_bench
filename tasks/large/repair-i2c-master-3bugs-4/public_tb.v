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
    stim[0] = 58'h25ceadb218e9424;
    stim[1] = 58'h3fcab066eec646b;
    stim[2] = 58'h1eaff9359d52b13;
    stim[3] = 58'h19fcbad935bbb6b;
    stim[4] = 58'h1fe3d3244d9c2cd;
    stim[5] = 58'h0188f073b77cd2f;
    stim[6] = 58'h0b42c01a9869b1d;
    stim[7] = 58'h1d3a523f0384dd3;
    stim[8] = 58'h16b29c347a89866;
    stim[9] = 58'h026e276710d892c;
    stim[10] = 58'h09350b81a856e94;
    stim[11] = 58'h1de88d74bf59b83;
    stim[12] = 58'h1b2249b5d0c42c3;
    stim[13] = 58'h043b811156e7b95;
    stim[14] = 58'h199b6bfdeeef2ac;
    stim[15] = 58'h1c7207ce385eb9d;
    stim[16] = 58'h39742d014f16e01;
    stim[17] = 58'h073a5972827d322;
    stim[18] = 58'h1f3234a1028c7f8;
    stim[19] = 58'h0d36291ce6a2442;
    stim[20] = 58'h1a2f0964128453d;
    stim[21] = 58'h1882998ece908f1;
    stim[22] = 58'h18fb5bd0a026e75;
    stim[23] = 58'h188ba2944cf735f;
    stim[24] = 58'h1c988480d8edc65;
    stim[25] = 58'h13e337aab7c52a1;
    stim[26] = 58'h0dd79d5abeeb342;
    stim[27] = 58'h0c82267cef0d487;
    stim[28] = 58'h13ebc14aef4c832;
    stim[29] = 58'h0841c92215edba9;
    stim[30] = 58'h05f75edf3d00547;
    stim[31] = 58'h1e03a7d1a49b9b7;
    stim[32] = 58'h08b0f6d7ab35a40;
    stim[33] = 58'h19464afd1d61676;
    stim[34] = 58'h3bdad2217a2c522;
    stim[35] = 58'h1185731078df514;
    stim[36] = 58'h04c66acdab24eb8;
    stim[37] = 58'h14d062c1ba1b2fb;
    stim[38] = 58'h06492c03434a273;
    stim[39] = 58'h071059bd9588849;
    stim[40] = 58'h092f7b206c5c9e3;
    stim[41] = 58'h0a62fa6979e395d;
    stim[42] = 58'h0e3038282f16a6d;
    stim[43] = 58'h152bb4820264215;
    stim[44] = 58'h0a48ea3bbb5c6c9;
    stim[45] = 58'h0e04a8bc68c4146;
    stim[46] = 58'h1fe1a9f3eb1afbb;
    stim[47] = 58'h0106e81a790ec39;
    stim[48] = 58'h0da44758670e860;
    stim[49] = 58'h146770d9dad870d;
    stim[50] = 58'h104841d92c21543;
    stim[51] = 58'h00378393c73b5de;
    stim[52] = 58'h00cd6485e4df6c3;
    stim[53] = 58'h065e0518f9a9be7;
    stim[54] = 58'h162463835055509;
    stim[55] = 58'h1751c2784c0d73b;
    stim[56] = 58'h0166945a4107494;
    stim[57] = 58'h09764b254bf1d69;
    stim[58] = 58'h0c1eefaeca5237a;
    stim[59] = 58'h07870fef985752f;
    stim[60] = 58'h14d27e5e62444fd;
    stim[61] = 58'h12964e07f7710c6;
    stim[62] = 58'h26983495deb5d69;
    stim[63] = 58'h1b0d8ba60331462;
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
      expv[4] = 45'h19800000001f;
      expv[5] = 45'h01000000000f;
      expv[6] = 45'h0080000xxxxf;
      expv[7] = 45'h0000000xxxxf;
      expv[8] = 45'h0000000xxxxf;
      expv[9] = 45'h1900000xxxxf;
      expv[10] = 45'h00800024801f;
      expv[11] = 45'h00000024800f;
      expv[12] = 45'h19000024800f;
      expv[13] = 45'h01000024800f;
      expv[14] = 45'h00000024800f;
      expv[15] = 45'h00800000001f;
      expv[16] = 45'h00000000000f;
      expv[17] = 45'h00000000000f;
      expv[18] = 45'h19000000000f;
      expv[19] = 45'h01800000009f;
      expv[20] = 45'h01000000009f;
      expv[21] = 45'h01000000008f;
      expv[22] = 45'h00000000008f;
      expv[23] = 45'h00000000008f;
      expv[24] = 45'h00800000001f;
      expv[25] = 45'h00000000000f;
      expv[26] = 45'h19000000000f;
      expv[27] = 45'h01000000000f;
      expv[28] = 45'h01000000000f;
      expv[29] = 45'h00000000000f;
      expv[30] = 45'h00800000001f;
      expv[31] = 45'h00000000000f;
      expv[32] = 45'h00000000000f;
      expv[33] = 45'h19000000000f;
      expv[34] = 45'h01000000000f;
      expv[35] = 45'h00000000000f;
      expv[36] = 45'h00000000000f;
      expv[37] = 45'h00800000009f;
      expv[38] = 45'h00000000009f;
      expv[39] = 45'h00000000009f;
      expv[40] = 45'h00000000009f;
      expv[41] = 45'h00000000009f;
      expv[42] = 45'h19000000008f;
      expv[43] = 45'h0080000ea79f;
      expv[44] = 45'h0000000ea78f;
      expv[45] = 45'h00800000009f;
      expv[46] = 45'h00000000008f;
      expv[47] = 45'h00800000009f;
      expv[48] = 45'h00000000009f;
      expv[49] = 45'h00000000009f;
      expv[50] = 45'h00000000008f;
      expv[51] = 45'h00000000008f;
      expv[52] = 45'h1980000xxxxf;
      expv[53] = 45'h0100000xxxxf;
      expv[54] = 45'h0000000xxxxf;
      expv[55] = 45'h1980000xxxxf;
      expv[56] = 45'h0100000xxxxf;
      expv[57] = 45'h0100000xxxxf;
      expv[58] = 45'h0080000xxxxf;
      expv[59] = 45'h0000000xxxxf;
      expv[60] = 45'h0000000xxxxf;
      expv[61] = 45'h0080000xxxxf;
      expv[62] = 45'h0000000xxxxf;
      expv[63] = 45'h0000000xxxxf;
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
