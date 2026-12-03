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
    stim[0] = 101'h12dfcec555f106e4a45a68fbf1;
    stim[1] = 101'h1d22a4ad0c354339cb24e94208;
    stim[2] = 101'h0029d28494a3f926857dee7407;
    stim[3] = 101'h01a7de6c808f86c6c8edda430e;
    stim[4] = 101'h0a572e8739128c1541f4f68f36;
    stim[5] = 101'h084252131bdf86a9b6c2c4a540;
    stim[6] = 101'h09204eb9617f0dd14fd99c8901;
    stim[7] = 101'h06cfb80bcb3ececd746f43683f;
    stim[8] = 101'h09e64f344c57643f20a9c82b8e;
    stim[9] = 101'h063b5e89f8ac58417428535c58;
    stim[10] = 101'h03d89f4dff60bf0204fe6ec791;
    stim[11] = 101'h0e9c84ac438288ab7b4a0136da;
    stim[12] = 101'h08b0b824839d7764012d3b844b;
    stim[13] = 101'h0fec914d23dc7b879cfea057ff;
    stim[14] = 101'h0256e2a69e11fee0e57d05b614;
    stim[15] = 101'h019244a8f5ed91ba6867d72c88;
    stim[16] = 101'h0162fc60283ab49369391bf83f;
    stim[17] = 101'h03a84b80937e3051984c971d81;
    stim[18] = 101'h0d7f31784d9fd50d3702198b9c;
    stim[19] = 101'h043d156ca1682475b9480cab6f;
    stim[20] = 101'h0575d5e653296949a97bac0a43;
    stim[21] = 101'h065e38d56c535f6474a6cc2264;
    stim[22] = 101'h093e40af81bb2651a3869abaa0;
    stim[23] = 101'h04cd86028345c68d943846a69e;
    stim[24] = 101'h07fca204445b33be4805e7a6d8;
    stim[25] = 101'h0c991afc1341121271dbf81dc4;
    stim[26] = 101'h0da606b57c0f3b168328db8046;
    stim[27] = 101'h0728eb3a19ce8f80bd6e788c9d;
    stim[28] = 101'h077773afc809ca5e2067bd58d9;
    stim[29] = 101'h0715653a06cbc2a3f349c40d55;
    stim[30] = 101'h04ccc0315ae0e3ae24882723b5;
    stim[31] = 101'h07fb4c41cbcc8e43241539f507;
    stim[32] = 101'h04bdee485335b4ec0bf4fdebd9;
    stim[33] = 101'h01da1cd9d03d7e4f6aa4146aa5;
    stim[34] = 101'h06bf335ef8678cdca66ebd270a;
    stim[35] = 101'h0e09daf4e39ebd33b2062a82c9;
    stim[36] = 101'h08227ca3a28004406884384c35;
    stim[37] = 101'h02240b3b7a144facde9e93c7d4;
    stim[38] = 101'h0672dd4c673f6a98973737ba74;
    stim[39] = 101'h09bac821873ab125d921b1e2ea;
    stim[40] = 101'h0cf420e78d51016c026c8e8d81;
    stim[41] = 101'h0255ccd117490349dee4fffc81;
    stim[42] = 101'h0d51680c493d9065b9a8053225;
    stim[43] = 101'h046727011bedad6f9c8bc82ac4;
    stim[44] = 101'h0baa9a1ad15076c38b7a47a698;
    stim[45] = 101'h0bd155e804226ab32d8e83e6db;
    stim[46] = 101'h0876703ad3f76b52098e992d9a;
    stim[47] = 101'h0785918ee1a932ea51810ad677;
    stim[48] = 101'h0ede95256e196b209b7714afe6;
    stim[49] = 101'h0de34611cecd5d5f4e61e568b1;
    stim[50] = 101'h057f0570e5079ab7bdf34425a4;
    stim[51] = 101'h0788e9b378348863657dc50d36;
    stim[52] = 101'h1c3e33f55d914647aefe0845f5;
    stim[53] = 101'h0e22af9a42943427f35099349c;
    stim[54] = 101'h0d1589632f46df87c7ae5a8fdf;
    stim[55] = 101'h0519a4d6b4a3a07bcbe5e65dee;
    stim[56] = 101'h000254af4fc6f62f52a0aabd70;
    stim[57] = 101'h081d8bffcd848ceb69643a7252;
    stim[58] = 101'h05131163e91ce49e77747034eb;
    stim[59] = 101'h0153bab5d3a73446aadcda592b;
    stim[60] = 101'h0ee3539f8561f8e7d6f8f9a88c;
    stim[61] = 101'h0c540a4df071c3440d7bc2bebb;
    stim[62] = 101'h0e9cc53c749192b2968fbfd78d;
    stim[63] = 101'h0bb4a6cf82b34260da65aeef32;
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
      expv[1] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxa;
      expv[2] = 171'h00000000xxxxxxxx0354339cxxxxxxxxxx0d50ce722;
      expv[3] = 171'h00000000xxxxxxxx0354339cxxxxxxxxxx0d50ce72a;
      expv[4] = 171'h00000000xxxxxxxx0354339cxxxxxxxxxx0d50ce72a;
      expv[5] = 171'h00000000xxxxxxxx0354339cxxxxxxxxxx0d50ce72a;
      expv[6] = 171'h00000000xxxxxxxx3df86a9bxxxxxxxxxxf7e1aa6da;
      expv[7] = 171'h00000000xxxxxxxx17f0dd14xxxxxxxxxx5fc37453a;
      expv[8] = 171'h00000000xxxxxxxx0bf86e8axxxxxxxxxx2fe1ba29a;
      expv[9] = 171'h00000000xxxxxxxx05fc37453xxxxxxxxx17f0dd14c;
      expv[10] = 171'h00000000xxxxxxxx02fe1ba2bxxxxxxxxx0bf86e8ac;
      expv[11] = 171'h00000000xxxxxxxx02fe1ba2bxxxxxxxxx0bf86e8ac;
      expv[12] = 171'h00000000xxxxxxxx38288ab7bxxxxxxxxxe0a22adec;
      expv[13] = 171'h00000000xxxxxxxx38288ab7bxxxxxxxxxe0a22adec;
      expv[14] = 171'h00000000xxxxxxxx38288ab7bxxxxxxxxxe0a22adec;
      expv[15] = 171'h00000000xxxxxxxx38288ab7xxxxxxxxxxe0a22adea;
      expv[16] = 171'h00000000xxxxxxxx37e88ab7xxxxxxxxxxdfa22ade2;
      expv[17] = 171'h00000000xxxxxxxx17a88ab7xxxxxxxxxx5ea22ade2;
      expv[18] = 171'h40000000xxxxxxxx07688ab7xxxxxxxxxx1da22ade2;
      expv[19] = 171'h20000000xxxxxxxx19fd50d37xxxxxxxxx67f5434d4;
      expv[20] = 171'h20000000xxxxxxxx19fd50d37xxxxxxxxx67f5434d4;
      expv[21] = 171'h20000000xxxxxxxx19fd50d37xxxxxxxxx67f5434d4;
      expv[22] = 171'h20000000xxxxxxxx19fd50d3xxxxxxxxxx67f5434d2;
      expv[23] = 171'h20000000xxxxxxxx1bb2651axxxxxxxxxx6ec994682;
      expv[24] = 171'h20000000xxxxxxxx1bb2651axxxxxxxxxx6ec994682;
      expv[25] = 171'h20000000xxxxxxxx1bb2651axxxxxxxxxx6ec994688;
      expv[26] = 171'h50000000xxxxxxxx2dd9328dxxxxxxxxxxb764ca348;
      expv[27] = 171'h28000000xxxxxxxx00f3b168xxxxxxxxxx03cec5a0a;
      expv[28] = 171'h14000000xxxxxxxx00f3b168xxxxxxxxxx03cec5a0a;
      expv[29] = 171'h0a000000xxxxxxxx00f3b168xxxxxxxxxx03cec5a0a;
      expv[30] = 171'h05000000xxxxxxxx2cbc2a3f3xxxxxxxxxb2f0a8fc4;
      expv[31] = 171'h02800000xxxxxxxx2cbc2a3f3xxxxxxxxxb2f0a8fc4;
      expv[32] = 171'h01400000xxxxxxxx2cbc2a3f3xxxxxxxxxb2f0a8fc4;
      expv[33] = 171'h00a00000xxxxxxxx335b4ec0bxxxxxxxxxcd6d3b024;
      expv[34] = 171'h00500000xxxxxxxx03d7e4f6bxxxxxxxxx0f5f93da4;
      expv[35] = 171'h00500000xxxxxxxx0678cdca7xxxxxxxxx19e337294;
      expv[36] = 171'h005000006xxxxxxx39ebd33b3xxxxxxxxxe7af4cec4;
      expv[37] = 171'h005000005xxxxxxx1cf5e99dbxxxxxxxxx73d7a6764;
      expv[38] = 171'h005000004xxxxxxx2144facdfx2xxxxxxx8513eb374;
      expv[39] = 171'h005000000xxxxxxx33f6a9897x1xxxxxxxcfdaa6254;
      expv[40] = 171'h00500000x2xxxxxx39fb54c48xxxxxxxxxe7ed53120;
      expv[41] = 171'h00280000x2xxxxxx151016c00xxxxxxxxx54405b002;
      expv[42] = 171'h00140000x2xxxxxx3490349dcxxxxxxxxxd240d2772;
      expv[43] = 171'h00140000x1xxxxxxxa481a4ecexxxxxxxxx920693b2;
      expv[44] = 171'h001400004xxxxxxxxd240d274ex2xxxxxxx490349d2;
      expv[45] = 171'h00140000xxxxxxxx15076c388ex1xxxxxx541db0e22;
      expv[46] = 171'h00140000xx2xxxxxxa83b61c7cxxxxxxxxxa0ed8716;
      expv[47] = 171'h00140000xx1xxxxxx541db0e3cxxxxxxxxx5076c386;
      expv[48] = 171'h00140000xxxxxxxx2xa0ed873cxx2xxxxxxa83b61c6;
      expv[49] = 171'h00140000xxxxxxxx2196b209bexx1xxxxx865ac8264;
      expv[50] = 171'h00140000xxx2xxxx2cd5d5f4c6xxxxxxxxb35757d38;
      expv[51] = 171'h400a0000xxx1xxxxxc95d5f4fxxxxxxxxxx25757d34;
      expv[52] = 171'h20050000xxx1xxxxxe4aeafa7xxxxxxxxxx92babe94;
      expv[53] = 171'h00000000xxx1xxxx1914647afxxxxxxxxx645191ebe;
      expv[54] = 171'h00000000xxx1xxxx2943427f3xxxxxxxxxa50d09fce;
      expv[55] = 171'h00000000xxxxxxxx346df87c7xxxx2xxxxd1b7e1f14;
      expv[56] = 171'h00000000xxxxxxxx0a3a07bcxxxxx1xxxx28e81ef22;
      expv[57] = 171'h40000000xxxxxxxx3c6f62f5xxxxx1xxxxf1bd8bd42;
      expv[58] = 171'h40000000xxxx2xxxxe37b17abxxxxxxxxxx8dec5eae;
      expv[59] = 171'h20000000xxxx2xxx11ce49e77xxxxxxxxx4739279de;
      expv[60] = 171'h10000000xxxx2xxx3a73446abxxxxxxxxxe9cd11aae;
      expv[61] = 171'h08000000xxxx2xxx161f8e7d7xxxxxxxxx587e39f5e;
      expv[62] = 171'h04000000xxxx2xxxxb0fc73ebxxxxxxxxxxc3f1cfae;
      expv[63] = 171'h02000000xxxx2xxx09192b297xxxxxxxxx2464aca54;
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
