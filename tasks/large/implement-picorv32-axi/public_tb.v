// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 105;
  localparam OW = 278;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  picorv32_axi dut (
    .clk(clk),
    .resetn(in_vec[104:104]),
    .mem_axi_awready(in_vec[103:103]),
    .mem_axi_wready(in_vec[102:102]),
    .mem_axi_bvalid(in_vec[101:101]),
    .mem_axi_arready(in_vec[100:100]),
    .mem_axi_rvalid(in_vec[99:99]),
    .mem_axi_rdata(in_vec[98:67]),
    .pcpi_wr(in_vec[66:66]),
    .pcpi_rd(in_vec[65:34]),
    .pcpi_wait(in_vec[33:33]),
    .pcpi_ready(in_vec[32:32]),
    .irq(in_vec[31:0]),
    .trap(out_vec[277:277]),
    .mem_axi_awvalid(out_vec[276:276]),
    .mem_axi_awaddr(out_vec[275:244]),
    .mem_axi_awprot(out_vec[243:241]),
    .mem_axi_wvalid(out_vec[240:240]),
    .mem_axi_wdata(out_vec[239:208]),
    .mem_axi_wstrb(out_vec[207:204]),
    .mem_axi_bready(out_vec[203:203]),
    .mem_axi_arvalid(out_vec[202:202]),
    .mem_axi_araddr(out_vec[201:170]),
    .mem_axi_arprot(out_vec[169:167]),
    .mem_axi_rready(out_vec[166:166]),
    .pcpi_valid(out_vec[165:165]),
    .pcpi_insn(out_vec[164:133]),
    .pcpi_rs1(out_vec[132:101]),
    .pcpi_rs2(out_vec[100:69]),
    .eoi(out_vec[68:37]),
    .trace_valid(out_vec[36:36]),
    .trace_data(out_vec[35:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 105'h0e1c74ad7550a968443a906f1d6;
    stim[1] = 105'h001914cf38e8d6e872fb22b3db4;
    stim[2] = 105'h1a82b4650c8db35adf0fdb5b0a3;
    stim[3] = 105'h140469bbcc91e06e6ee46cb16eb;
    stim[4] = 105'h18b0339ea4fa627831a7b98ec1a;
    stim[5] = 105'h1197e4db99d2974bee4c5d12a20;
    stim[6] = 105'h12f11c2c10414f87f14da07792d;
    stim[7] = 105'h1cfaa73347665b128304a13b99e;
    stim[8] = 105'h1af4dc4c5951d71859b419f70b3;
    stim[9] = 105'h1337ddea35c5c87cbd7604f5344;
    stim[10] = 105'h13e410eea16b9cdb0f3a1b36fd8;
    stim[11] = 105'h183d240095a83bf581173b8783b;
    stim[12] = 105'h12269627a1e66aaed73c146028b;
    stim[13] = 105'h10ca1155f95c7a484e6307cf24e;
    stim[14] = 105'h1cd9b229c986e0386c1c3e09547;
    stim[15] = 105'h1a4224f2c56a1452101e5f9f31c;
    stim[16] = 105'h1447d7872b1e23b94a7808fa180;
    stim[17] = 105'h1adee4d9e0f65d1eba6d03e871f;
    stim[18] = 105'h1bd8bbfeb17fb1c220b66cc6bbe;
    stim[19] = 105'h139e7c284ea645aba0cdd56dff6;
    stim[20] = 105'h1208f2e7af827b71260b1c4308d;
    stim[21] = 105'h1159a5a9a3ef681979dc1a2826f;
    stim[22] = 105'h1e5f12b84853d8ad9d895c60560;
    stim[23] = 105'h1417f1b8c55df44aee89c91deee;
    stim[24] = 105'h135c26d8444d0ff512a235aab6d;
    stim[25] = 105'h11ec05726307fde654a30dc05df;
    stim[26] = 105'h158678b0cce882c4d432ea47984;
    stim[27] = 105'h1ee7a64636b3a25784cc686892c;
    stim[28] = 105'h198b03f5a20fe3768e18e778ea7;
    stim[29] = 105'h1e951fa2852bab2353099908576;
    stim[30] = 105'h1d615db26471f8e09ef6508463f;
    stim[31] = 105'h1400aae7ed6be68c75bc74ee67a;
    stim[32] = 105'h147eddd7ae7546debaead3e43c9;
    stim[33] = 105'h14143f4ec097a3fcd1ef12056eb;
    stim[34] = 105'h17423378dc277905b6e59836e7f;
    stim[35] = 105'h176091876726cb7abb586c4aef0;
    stim[36] = 105'h1f30b8e5cd8933c85ced4b4546d;
    stim[37] = 105'h1d7f912e8bc96ff5ade8f9ba220;
    stim[38] = 105'h1e0eb09ec7e74c095f2f9ab9c7e;
    stim[39] = 105'h1e453cb9f80c4b1873f2ba00bd5;
    stim[40] = 105'h13533ad97d9507eb41bd333f6e6;
    stim[41] = 105'h1113764a339fa98eaaea6b4b616;
    stim[42] = 105'h1eb9fc604074017f8f0f5015e87;
    stim[43] = 105'h1835cf679152255340e02a1edae;
    stim[44] = 105'h1b75a234d8ab454a92205cfa34d;
    stim[45] = 105'h1e62c5ac26dc568f37bf9771ac9;
    stim[46] = 105'h1093ab1a6926eda3391c5908c54;
    stim[47] = 105'h174a4f38cdb34aef61d498a0373;
    stim[48] = 105'h120a738ab9f32428523fcef20e0;
    stim[49] = 105'h191bc041182c5e23a9f2cd0ee55;
    stim[50] = 105'h1ca25bcbf00f69ca4d225d65439;
    stim[51] = 105'h11d6c955a7723d9d79ccab7117f;
    stim[52] = 105'h1b0e847805c695d0bea1bbcd1a8;
    stim[53] = 105'h1ff03cec20a19aa04fe6bb71bcd;
    stim[54] = 105'h1095e1c289429cbc8175e24a946;
    stim[55] = 105'h1a30b5576b1ce2c6d130abd2631;
    stim[56] = 105'h1d76ae3ba5e672804b187a53dac;
    stim[57] = 105'h128187be12a57198564611efa6b;
    stim[58] = 105'h12cf052731f36c8e14b8f225755;
    stim[59] = 105'h1a4ff7afe07e3c3e5ff8c389295;
    stim[60] = 105'h1dc4b01cdfe8cf7f897b47499e6;
    stim[61] = 105'h1ece0dc60445bd911737f5dd027;
    stim[62] = 105'h1e37334a7cc3e4ef6a824091925;
    stim[63] = 105'h1d26b684a334f53f07a3d73e371;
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
      expv[0] = 278'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 278'h0xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[2] = 278'h0xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[3] = 278'h0xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[4] = 278'h0000000000xxxxxxxx0400000002xxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[5] = 278'h0000000000xxxxxxxx0000000002xxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[6] = 278'h0000000000xxxxxxxx00000000020c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[7] = 278'h0000000040xxxxxxxx04000000126c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[8] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[9] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[10] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[11] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[12] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[13] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[14] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[15] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[16] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[17] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[18] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[19] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[20] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[21] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[22] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[23] = 278'h0000000040xxxxxxxx00000000122c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[24] = 278'h0000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[25] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[26] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[27] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[28] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[29] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[30] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[31] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[32] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[33] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[34] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[35] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[36] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[37] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[38] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[39] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[40] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[41] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[42] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[43] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[44] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[45] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[46] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[47] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[48] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[49] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[50] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[51] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[52] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[53] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[54] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[55] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[56] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[57] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[58] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[59] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[60] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[61] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[62] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[63] = 278'h2000000040xxxxxxxx00000000120c0ce7a9xxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
