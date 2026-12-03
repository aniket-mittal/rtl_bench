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
    stim[0] = 101'h1aa5f1d1af33e1e525a1807c08;
    stim[1] = 101'h14e2dbac96e6eaca412fbd0c48;
    stim[2] = 101'h0443fde4717c5862976a2ac20b;
    stim[3] = 101'h0510c83b6e4178de2d083a8c0e;
    stim[4] = 101'h0abf14e576b757463cd7ea018a;
    stim[5] = 101'h05bf0db050181418810c959899;
    stim[6] = 101'h06f6459a82096722f1551d879c;
    stim[7] = 101'h05c1e273af396b3d0734688c24;
    stim[8] = 101'h0022561f0cad86c89f11435c63;
    stim[9] = 101'h0c54e3bd29a5ddf6d8d71cad4d;
    stim[10] = 101'h04d88bda901dca57be24480c59;
    stim[11] = 101'h0236cc8f39571e883225779671;
    stim[12] = 101'h0e01929cf87aa3eb88ecb13d8a;
    stim[13] = 101'h0b84d285adbd62a6a1135d765d;
    stim[14] = 101'h0f5f66f6a85d5ecedda8ca0376;
    stim[15] = 101'h0fce75a4175cde761216abfb93;
    stim[16] = 101'h0c6142350f1f63d7d02b6f9109;
    stim[17] = 101'h023b46871e5e7fb7fb0b968915;
    stim[18] = 101'h0495dcaaee11a047a814255fe3;
    stim[19] = 101'h01f4247978cd468aaefe9efa06;
    stim[20] = 101'h0a5a1c94948fa87b8c2b56568e;
    stim[21] = 101'h03c787aec5670f35304a39cf8f;
    stim[22] = 101'h0f74b27417dc8ae41653d0af9e;
    stim[23] = 101'h0afc1b6c11e6124308c0c4fa55;
    stim[24] = 101'h06f9c8093dd8cb999d39176ef6;
    stim[25] = 101'h089117910f8034ce599e0422ae;
    stim[26] = 101'h00169fb7602071a6a08a2f85d9;
    stim[27] = 101'h0d04e67754be9e9e85cabceced;
    stim[28] = 101'h02937d49c2e8ae4df95cd4c1e8;
    stim[29] = 101'h02f1ec19d5938a019e0b1ec87b;
    stim[30] = 101'h03ce05dde653d83a476ece7338;
    stim[31] = 101'h07ced8e31bad9025bbf53e2a51;
    stim[32] = 101'h09039c9a19353ae8c2c6c6ef44;
    stim[33] = 101'h058a80c2d1599cd622951ccf51;
    stim[34] = 101'h0c1901994cf610e14d3e7865c4;
    stim[35] = 101'h0f488ff467b7512dc4665addb2;
    stim[36] = 101'h05ae273fc3d62671b3a5841f64;
    stim[37] = 101'h00d53f421c5375501c98103787;
    stim[38] = 101'h0edc83351b944c51b2057ba016;
    stim[39] = 101'h0379434096c61e033555812eda;
    stim[40] = 101'h0666f9e5a845abfc2b27e0c23b;
    stim[41] = 101'h0bda5c157c0ef7293e502b842d;
    stim[42] = 101'h08d8db2e5ddf699b1b1547549a;
    stim[43] = 101'h0733469c9726db9a11da7f7180;
    stim[44] = 101'h0ba35d078aa0a0fdab33b60a21;
    stim[45] = 101'h037b68597999367daac54dc626;
    stim[46] = 101'h082d30f2e50a4bd015bb6f0b61;
    stim[47] = 101'h04245b0794fbb166f698bb4685;
    stim[48] = 101'h0f83eefbaad9e638b7a3ecc7c1;
    stim[49] = 101'h0af3a069b8826fb31b84c83564;
    stim[50] = 101'h040294bb3d23e4988800a39c5b;
    stim[51] = 101'h0562c1fc81b5424aeefbb8e6c4;
    stim[52] = 101'h0168edd50da54d83c89a8f2c2d;
    stim[53] = 101'h01e5afcf3ec5e345b79db14b6a;
    stim[54] = 101'h0afcb7ffc8006957501b1cb868;
    stim[55] = 101'h0847721ba093c9bbce98f8e434;
    stim[56] = 101'h0e835e81b35c8f1d90237b17e9;
    stim[57] = 101'h059b4d733baba3d3a9a4891ca2;
    stim[58] = 101'h02a054794767253ddb75e4a297;
    stim[59] = 101'h02adac75bbe4812f4f89f6af95;
    stim[60] = 101'h0eded8fef55ebf518eb0f4d86c;
    stim[61] = 101'h056c6ff94b3d6557142fd80615;
    stim[62] = 101'h09efd00747f84478fcb7e6f64c;
    stim[63] = 101'h0e09c0b75225af5070ff70c7e2;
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
      expv[1] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx6;
      expv[2] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxe;
      expv[3] = 171'h00000000xxxxxxxx17c586297xxxxxxxxx5f1618a5e;
      expv[4] = 171'h00000000xxxxxxxx2be2c314xxxxxxxxxxaf8b0c520;
      expv[5] = 171'h00000000xxxxxxxxx5f1618ax2xxxxxxxxx7c586292;
      expv[6] = 171'h000000001xxxxxxxxaf8b0c5x2xxxxxxxxxbe2c3142;
      expv[7] = 171'h000000002xxxxxxxxx7c5862a2xxxxxxxxx5f1618a2;
      expv[8] = 171'h00000000xxxxxxxx3396b3d062xxxxxxxxce5acf418;
      expv[9] = 171'h00000000xxxxxxxx0ad86c89e2xxxxxxxx2b61b2278;
      expv[10] = 171'h00000000xxxxxxxxx56c3644e2xxxxxxxxx5b0d9138;
      expv[11] = 171'h000000007xxxxxxx01dca57be2xxxxxxxx077295ef8;
      expv[12] = 171'h000000007xxxxxxx1571e88322xxxxxxxx55c7a20c8;
      expv[13] = 171'h000000005xxxxxxx1571e883227xxxxxxx55c7a20c8;
      expv[14] = 171'h000000000xxxxxxx1571e883223xxxxxxx55c7a20ca;
      expv[15] = 171'h000000000xxxxxxxx531e883223xxxxxxxx4c7a20ca;
      expv[16] = 171'h000000004xxxxxxx35cde761383xxxxxxxd7379d846;
      expv[17] = 171'h00000000x7xxxxxx1ae6f3b0xxxxxxxxxx6b9bcec28;
      expv[18] = 171'h00000000x3xxxxxx25e7fb7fxxxxxxxxxx979fedfea;
      expv[19] = 171'h00000000xxxxxxxx25e7fb7fxxx7xxxxxx979fedfe2;
      expv[20] = 171'h00000000xxxxxxxx0cd468aaxxx7xxxxxx3351a2ab2;
      expv[21] = 171'h00000000xxxxxxxx2c9468aaxxx7xxxxxxb251a2ab2;
      expv[22] = 171'h00000000xxxxxxxx2c9468aaf8x3xxxxxxb251a2abe;
      expv[23] = 171'h00000000xxxxxxxx3dc8ae41xxx3xxxxxxf722b9058;
      expv[24] = 171'h000000002x7xxxxx3dc8ae41xxxxxxxxxxf722b9058;
      expv[25] = 171'h400000006x7xxxxx1ee45720xxxxxxxxxx7b915c820;
      expv[26] = 171'h200000006x7xxxxxxf722b907axxxxxxxxxdc8ae41e;
      expv[27] = 171'h100000006x7xxxxxxf722b907axxxxxxxxxdc8ae41e;
      expv[28] = 171'h080000006x7xxxxxxf722b90xxxxxxxxxxxdc8ae418;
      expv[29] = 171'h040000005x3xxxxxxf722b90xxxxxxxxxxxdc8ae418;
      expv[30] = 171'h020000004xxxxxxx1938a019xx2x7xxxxx64e280670;
      expv[31] = 171'h010000004xxxxxxx253d83a47x1x3xxxxx94f60e916;
      expv[32] = 171'h008000004xxxxxxx3ad9025bbx1x3xxxxxeb64096e6;
      expv[33] = 171'h404000004xxxxxxx1353ae8c3x1x3xxxxx4d4eba306;
      expv[34] = 171'h202000004xxxxxxx1599cd623x1x3xxxxx566735886;
      expv[35] = 171'h101000004xxxxxxx1599cd623x1x3xxxxx566735886;
      expv[36] = 171'h1010000002x7xxxx1599cd623x0xxxxxxx56673588e;
      expv[37] = 171'h1010000021x3xxxx3d62671b3x8xxxxxxxf5899c6ce;
      expv[38] = 171'h1010000010xxxxxx3d62671b3x42x7xxxxf5899c6cc;
      expv[39] = 171'h1010000008xxxxxx3944c51b3x21x3xxxxe513146cc;
      expv[40] = 171'h10100000042x7xxx3944c51b3x10xxxxxxe513146cc;
      expv[41] = 171'hx8080000042x7xxx045abfc2bx10xxxxxx116aff0ac;
      expv[42] = 171'hx4040000442x7xxx00ef7293xx10xxxxxx03bdca4f0;
      expv[43] = 171'hx2020000442x7xxx1df699b1bx10xxxxxx77da66c6c;
      expv[44] = 171'hxx010000421x3xxx1df699b1xx08xxxxxx77da66c6a;
      expv[45] = 171'hxx808000410xxxxx2a0a0fdaxx042x7xxxa8283f6aa;
      expv[46] = 171'hxx404000408xxxxx199367daxx021x3xxx664d9f6aa;
      expv[47] = 171'hxx2020004042x7xx295367daxx010xxxxxa54d9f6a2;
      expv[48] = 171'hxxx010004021x3xx0fbb166f7x008xxxxx3eec59bdc;
      expv[49] = 171'hxxx808004021x3xx2d9e638b7x008xxxxxb6798e2dc;
      expv[50] = 171'hxxx404004021x3xx0826fb31bx008xxxxx209becc6c;
      expv[51] = 171'h1xx202004021x3xx0826fb31xx008xxxxx209becc62;
      expv[52] = 171'h1xx202006010xxxx1b5424aexx8042x7xx6d5092bb2;
      expv[53] = 171'h1xx202001008xxxx1b5424aefx4021x3xx6d5092bb6;
      expv[54] = 171'h1xx2020028042x7x2c5e345b7xa010xxxxb178d16de;
      expv[55] = 171'h1xx2020034021x3x2c5e345b7xd008xxxxb178d16de;
      expv[56] = 171'h1xx202001a010xxx093c9bbcfx68042x7x24f26ef3e;
      expv[57] = 171'h0xxx01000d008xxxx49e4dde7a34021x3xx2793779e;
      expv[58] = 171'hxxxx8080068042x7x24f26ef3a1a010xxxx93c9bbce;
      expv[59] = 171'hxxxx4040434021x3367253ddx20d008xxxd9c94f760;
      expv[60] = 171'hx1xx2020434021x33e4812f4x20d008xxxf9204bd30;
      expv[61] = 171'hxxxxx010434021x315ebf518x00d008xxx57afd4632;
      expv[62] = 171'hxxxxx808434021x325abf518x00d008xxx96afd4632;
      expv[63] = 171'hxxxxx404434021x3156bf518x20d008xxx55afd4630;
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
