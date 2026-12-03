// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 101;
  localparam OW = 171;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_rf_top dut (
    .clk(clk),
    .i_rst(in_vec[100:100]),
    .i_timer_irq(in_vec[99:99]),
    .i_ibus_rdt(in_vec[98:67]),
    .i_ibus_ack(in_vec[66:66]),
    .i_dbus_rdt(in_vec[65:34]),
    .i_dbus_ack(in_vec[33:33]),
    .i_ext_rd(in_vec[32:1]),
    .i_ext_ready(in_vec[0:0]),
    .o_ibus_adr(out_vec[170:139]),
    .o_ibus_cyc(out_vec[138:138]),
    .o_dbus_adr(out_vec[137:106]),
    .o_dbus_dat(out_vec[105:74]),
    .o_dbus_sel(out_vec[73:70]),
    .o_dbus_we(out_vec[69:69]),
    .o_dbus_cyc(out_vec[68:68]),
    .o_ext_rs1(out_vec[67:36]),
    .o_ext_rs2(out_vec[35:4]),
    .o_ext_funct3(out_vec[3:1]),
    .o_mdu_valid(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 101'h19db24be5b48af3ee8b3f725d9;
    stim[1] = 101'h1938500aa41a1e1c2804e26654;
    stim[2] = 101'h05e396b2a20737567be0c6d40b;
    stim[3] = 101'h0d49a6956758920088269933ff;
    stim[4] = 101'h0b9d4192cb0077963b29116c6a;
    stim[5] = 101'h01963738aeb975fcfa25edb349;
    stim[6] = 101'h09821a8aec8a75e2d22674b7d8;
    stim[7] = 101'h0631df2e7fa0d22234237aba07;
    stim[8] = 101'h0e0957e39348051256d7faa8d7;
    stim[9] = 101'h050a1616c4e7881d3eb0c76999;
    stim[10] = 101'h14ec2b1182eb6ec25f7853b7a1;
    stim[11] = 101'h01d02798065e0a03201abc662a;
    stim[12] = 101'h049c4c5cbb52020112ab9ed2bf;
    stim[13] = 101'h0b85b99480fded4b9f46b1cc75;
    stim[14] = 101'h0d0365e46a39e48f14e64b3222;
    stim[15] = 101'h05e547b0da9d7391bd1a1bc469;
    stim[16] = 101'h058455ec07ff461e434258d256;
    stim[17] = 101'h0469236455f5ff39771751be86;
    stim[18] = 101'h0bcd052824f9583a814b0c72e1;
    stim[19] = 101'h0fed18f5c7755134baf8040977;
    stim[20] = 101'h01c179bb0d5cafadf942442bd1;
    stim[21] = 101'h0573b6730f2abcabe96756876f;
    stim[22] = 101'h0091c30ac15b80f47f096177bf;
    stim[23] = 101'h0eba6cc428858a47d5f78c203b;
    stim[24] = 101'h0ccd49306999e91fe2951333b8;
    stim[25] = 101'h0c69a4a2ae2a2d4f12fe3e9c63;
    stim[26] = 101'h0ec02415198a2e7e5e3595d2dd;
    stim[27] = 101'h07279cdcb36b3cd9793e6ca2f4;
    stim[28] = 101'h074f11125198fdc900b76c3418;
    stim[29] = 101'h08fc95e476581935c5eee03361;
    stim[30] = 101'h02f72f1e50583d73926a3f43b7;
    stim[31] = 101'h0b37c8c4578092444be9c17bf4;
    stim[32] = 101'h0ec22146ef71c3dea592ea4d97;
    stim[33] = 101'h0e1dd0ee71c23acf6081c97ae9;
    stim[34] = 101'h07481913e6081c0100022d9669;
    stim[35] = 101'h067ad3fb9a90b3123e00d4c628;
    stim[36] = 101'h0bea64501afc3453f2fda95ed8;
    stim[37] = 101'h08d10263931e05c94058401665;
    stim[38] = 101'h08538c2373f7990771320404c2;
    stim[39] = 101'h0ebfe66610eb2a6f6d4904cf4b;
    stim[40] = 101'h04e7e9525303f6a96e42f33531;
    stim[41] = 101'h03f4aa61c8d1e8c43c94f10ad3;
    stim[42] = 101'h0cb10c8ec30d5e7dcb03c7f332;
    stim[43] = 101'h029e29ee71bc9fea587d8650eb;
    stim[44] = 101'h0f017b0d0b66c1face3eb558e2;
    stim[45] = 101'h062c46ae827206bb41c67d4bb0;
    stim[46] = 101'h0836a8e6289c57daae9fbf1582;
    stim[47] = 101'h06486b85d2c338a515b085a9c2;
    stim[48] = 101'h09d2afb24560ea80c40b51434b;
    stim[49] = 101'h1ecde7dc8246517e12e89d63d7;
    stim[50] = 101'h0e1dd01ba10bdf7c9edba3885d;
    stim[51] = 101'h0dc40838a5950639db4c5ddf96;
    stim[52] = 101'h03d224e61bc22a5dff9713834c;
    stim[53] = 101'h087b48f349c18cbaacc4fa3156;
    stim[54] = 101'h0323d79b4ca9ec601ae61533bf;
    stim[55] = 101'h066efdc2d9eb4568b49273af51;
    stim[56] = 101'h03eb844db917841faadacfd0d1;
    stim[57] = 101'h0adc8f6c34c32d75bbd0cb1e72;
    stim[58] = 101'h07a999183d51b0f73640afae4c;
    stim[59] = 101'h09108867d7660ea480a1eb2bef;
    stim[60] = 101'h04bc60960ee6b89185d60cb4d7;
    stim[61] = 101'h036d171dca1f2b7bb49de3eaea;
    stim[62] = 101'h07c4eccf4388b38baaebf3d40b;
    stim[63] = 101'h0d195962e6aaef9f195ee50516;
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
      expv[0] = 171'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[2] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx0;
      expv[3] = 171'h00000000xxxxxxxx20737567xxxxxxxxxx81cdd59e0;
      expv[4] = 171'h00000000xxxxxxxx10337567xxxxxxxxxx40cdd59ea;
      expv[5] = 171'h00000000xxxxxxxx30077963x2xxxxxxxxc01de58ea;
      expv[6] = 171'h000000003xxxxxxx2b975fcfb8xxxxxxxxae5d7f3ec;
      expv[7] = 171'h000000007xxxxxxx08a75e2d20xxxxxxxx229d78b4a;
      expv[8] = 171'h000000007xxxxxxx08675e2d38xxxxxxxx219d78b4c;
      expv[9] = 171'h000000007xxxxxxx3480512578xxxxxxxxd2014495c;
      expv[10] = 171'h000000003xxxxxxx0e7881d3e0fxxxxxxx39e2074f8;
      expv[11] = 171'h000000007xxxxxxx2eb6ec25e0fxxxxxxxbadbb0978;
      expv[12] = 171'h000000003xxxxxxx1e76ec25f8fxxxxxxx79dbb097e;
      expv[13] = 171'h000000003xxxxxxx3520201138fxxxxxxxd4808044e;
      expv[14] = 171'h000000001xxxxxxx0fded4b9f87xxxxxxx3f7b52e7e;
      expv[15] = 171'h000000000fxxxxxx07ef6a5cfc3xxxxxxx1fbda973e;
      expv[16] = 171'h0000000007xxxxxx03f7b52e7c1xxxxxxx0fded4b9e;
      expv[17] = 171'h00000000x3xxxxxx3ff461e43cxfxxxxxxffd187906;
      expv[18] = 171'h00000000x1xxxxxx1f5ff3977cx7xxxxxx7d7fce5dc;
      expv[19] = 171'h00000000xxfxxxxx0faff9cbbcx3xxxxxx3ebfe72e4;
      expv[20] = 171'h00000000xx7xxxxx3755134b8ex1xxxxxxdd544d2e2;
      expv[21] = 171'h00000000xx3xxxxx3755134bbexxfxxxxxdd544d2e6;
      expv[22] = 171'h00000000xx1xxxxxxbaa89a5c6xx7xxxxxxeaa26978;
      expv[23] = 171'h00000000xxxfxxxx15b80f47c6xx3xxxxx56e03d1f8;
      expv[24] = 171'h00000000xxx7xxxxxadc07a3c6xx1xxxxxxb701e8f8;
      expv[25] = 171'h00000000xxx3xxxx199e91fe06xxxfxxxx667a47f88;
      expv[26] = 171'h00000000xxx1xxxx22a2d4f10cxxx7xxxx8a8b53c42;
      expv[27] = 171'hx0000000xxx1xxxx18a2e7e5ccxxx7xxxx628b9f972;
      expv[28] = 171'hx0000000xxxxfxxx2862e7e5xxxxx3xxxxa18b9f972;
      expv[29] = 171'hx00000000xxx7xxx1822e7e5xxxxx1xxxx608b9f972;
      expv[30] = 171'h0x0000004xxx7xxx07e2e7e5fxxxx1xxxx1f8b9f976;
      expv[31] = 171'h0x0000004xxx7xxx0583d7393xxxx1xxxx160f5ce46;
      expv[32] = 171'h0x0000004xxx7xxx38092444xxxxx1xxxxe02491122;
      expv[33] = 171'h0x0000004xxx7xxx38092444bxxxx1xxxxe02491124;
      expv[34] = 171'h00x000004xxx7xxx38092444bxxxx1xxxxe02491124;
      expv[35] = 171'h40x000004xxx7xxx1c0492227xxxx1xxxx701248894;
      expv[36] = 171'h20x000004xxx7xxx290b3123fxxxx1xxxxa42cc48f4;
      expv[37] = 171'h10x000004xxx7xxx2fc3453f3xxxx1xxxxbf0d14fc4;
      expv[38] = 171'h080x00004xxx7xxx2fc3453f3xxxx1xxxxbf0d14fc4;
      expv[39] = 171'h040x00004xxx7xxx2fc3453f3xxxx1xxxxbf0d14fc4;
      expv[40] = 171'h020x00004xxx7xxx2fc3453f3xxxx1xxxxbf0d14fc4;
      expv[41] = 171'h010x00004xxx7xxx303f6a96fxxxx1xxxxc0fdaa5b4;
      expv[42] = 171'h0080x0004xxx7xxx303f6a96fxxxx1xxxxc0fdaa5b4;
      expv[43] = 171'h4040x0004xxx7xxx30d5e7dcbxxxx1xxxxc3579f724;
      expv[44] = 171'h2020x0004xxx7xxxx86af3ee7xxxx1xxxxx1abcfb94;
      expv[45] = 171'h1010x0004xxx7xxx366c1facfxxxx1xxxxd9b07eb34;
      expv[46] = 171'h08080x004xxx7xxx366c1facfxxxx1xxxxd9b07eb34;
      expv[47] = 171'h04040x004xxx7xxx09c57daafxxxx1xxxx2715f6ab4;
      expv[48] = 171'h02020x004xxx7xxx09c57daafxxxx1xxxx2715f6ab4;
      expv[49] = 171'h01010x000xxx7xxx09c57daafxxxx1xxxx2715f6abe;
      expv[50] = 171'h000000006xxx3xxx246517e13xxxxxfxxx91945f84e;
      expv[51] = 171'h000000006xxx3xxx10bdf7c9fxxxxxfxxx42f7df27e;
      expv[52] = 171'h000000001xxx1xxx1950639d8x4xxx7xxx65418e760;
      expv[53] = 171'h000000001xxx1xxx3c22a5dfcx4xxx7xxxf08a977f0;
      expv[54] = 171'h400000001xxx1xxx1be2a5dfcx4xxx7xxx6f8a977f0;
      expv[55] = 171'h600000005xxx1xxx0a9ec601bx4xxx7xxx2a7b1806e;
      expv[56] = 171'h600000006xxxxfxxx54f6300fxaxxx3xxxx53d8c03e;
      expv[57] = 171'h6000000074xxx7xx117841fabxdxxx1xxx45e107eae;
      expv[58] = 171'h600000003axxx3xx0c32d75bbxexxxxfxx30cb5d6ec;
      expv[59] = 171'h60000000xdxxx1xx151b0f737xx4xxx7xx546c3dcd4;
      expv[60] = 171'h60000000xexxxxfx2a8d87b98xxaxxx3xxaa361ee60;
      expv[61] = 171'hx0000000xexxxxfxxa4d87b98xxaxxx3xxx9361ee62;
      expv[62] = 171'hx0000000xx4xxx7xxa4d87b98xxdxxx1xxx9361ee62;
      expv[63] = 171'hx80000001xaxxx3x388b38baxxxexxxxfxe22ce2ea2;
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
