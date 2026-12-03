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
    stim[0] = 101'h192a4fad9494cdae63e5aec683;
    stim[1] = 101'h1df4141cd7fc6000093f6c72db;
    stim[2] = 101'h0aa7b4e9016eaaf0dfa3a06013;
    stim[3] = 101'h037bd33209256932a4d7561be9;
    stim[4] = 101'h00f586e8b6d10b2c1667d10772;
    stim[5] = 101'h09b6e5dd28fd78e1cd579ab111;
    stim[6] = 101'h0ea82e859819a7020a6139533c;
    stim[7] = 101'h0be6f35b920b6c19ebbe9a61dc;
    stim[8] = 101'h0345ddf5303dfbbcd94c96262d;
    stim[9] = 101'h0a90a4a3fe58b00894e25b1a61;
    stim[10] = 101'h04ca40480731b92e4c4180010f;
    stim[11] = 101'h01100bbf89c80772455b73b9a3;
    stim[12] = 101'h0ba5952befebf3aab123554dba;
    stim[13] = 101'h0da4e821270a7b0646256604bf;
    stim[14] = 101'h0c0831b3aec9763e09a8400e5f;
    stim[15] = 101'h05ade9d4feb8d02f85e018a160;
    stim[16] = 101'h0729f073e801ce56b7fc2e54fc;
    stim[17] = 101'h07318855ee56dac5e7409dabc5;
    stim[18] = 101'h02ae668686efad5fd6be939527;
    stim[19] = 101'h0bd5b15f0688569c7c50a0194e;
    stim[20] = 101'h0d5be62978bcfb800a082a909e;
    stim[21] = 101'h094696c22118e5f7abc33a52fa;
    stim[22] = 101'h19495172236d3bff08fffd5906;
    stim[23] = 101'h0a30d6ff0cef049ddc35fe1385;
    stim[24] = 101'h0350fb2bfba2d83892e809984c;
    stim[25] = 101'h0bcdbc073416adeadd16645240;
    stim[26] = 101'h0a26e2c214f17360d9950b3c9f;
    stim[27] = 101'h09fa46cd871674c092def2998c;
    stim[28] = 101'h0a2ad22c09fb845080f0470e67;
    stim[29] = 101'h0b4e4a1a327fb0faa62bdaf898;
    stim[30] = 101'h02720c895cbaf3ee34f821c024;
    stim[31] = 101'h0dcb9507445987805999f4b527;
    stim[32] = 101'h0dcaefe8a2a863ab9604095b7b;
    stim[33] = 101'h083239a917ea9864c0593f1f27;
    stim[34] = 101'h048f4977798dff442d94fe69ec;
    stim[35] = 101'h03f7bba1b25f2baa8e220a0c86;
    stim[36] = 101'h0efe1eb297e13ccb23d3808fba;
    stim[37] = 101'h04d9a8942b13b2dbc28615e39b;
    stim[38] = 101'h19ea5890968cff378cd7f1b132;
    stim[39] = 101'h0816a05c403a17a59cf6378144;
    stim[40] = 101'h15b572bf2f3323261828780320;
    stim[41] = 101'h0ac1efafad70fa3aa9160b2814;
    stim[42] = 101'h031c114420a4b1b6038cf365a9;
    stim[43] = 101'h0dec54e2f3156330ee07f946de;
    stim[44] = 101'h049545c599c86b88540735aa10;
    stim[45] = 101'h072227d8a23797ccfba3f11c91;
    stim[46] = 101'h019e79bf6121cf80b1db7bcc5d;
    stim[47] = 101'h0f8c748d7f67b4494376282daa;
    stim[48] = 101'h0a2433beb68e3969cc385db5cb;
    stim[49] = 101'h017571657c04010eea4bde1954;
    stim[50] = 101'h07de3c5dd5a842cd63a4a2c983;
    stim[51] = 101'h0df55aa6bcc0f6ec84c8b7ccf2;
    stim[52] = 101'h0380068a0e7528ddf2064ecdf9;
    stim[53] = 101'h029a99439bfe6ba3ab2e97908f;
    stim[54] = 101'h0986b49a87265b239cfcf61d8a;
    stim[55] = 101'h0cc152c611bb3cb42404441e62;
    stim[56] = 101'h0e297069ba15ad3eb8bbfc7d2d;
    stim[57] = 101'h0fcc0b04b0ec0254d44dd760aa;
    stim[58] = 101'h06cfac7af7e74bec9e1e2df454;
    stim[59] = 101'h06831a6c7834fdef7395e7066e;
    stim[60] = 101'h0fad0f53bb770b47caa3d870d6;
    stim[61] = 101'h0112491af689ebd4c7c365f78d;
    stim[62] = 101'h004155b79c33bc49e404a67f55;
    stim[63] = 101'h0612a8cc77613441ad8b223922;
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
      expv[1] = 171'h00000000xxxxxxxx094cdae63xxxxxxxxx25336b98e;
      expv[2] = 171'h00000000xxxxxxxx094cdae6xxxxxxxxxx25336b980;
      expv[3] = 171'h00000000xxxxxxxx16eaaf0dxxxxxxxxxx5baabc370;
      expv[4] = 171'h00000000xxxxxxxx06aaaf0dxxxxxxxxxx1aaabc370;
      expv[5] = 171'h00000000xxxxxxxx2d10b2c1xxxxxxxxxxb442cb05a;
      expv[6] = 171'h40000000xxxxxxxx3cd0b2c1xxxxxxxxxxf342cb05a;
      expv[7] = 171'h20000000xxxxxxxx019a7020xxxxxxxxxx0669c082a;
      expv[8] = 171'h10000000xxxxxxxx20b6c19exxxxxxxxxx82db067aa;
      expv[9] = 171'h08000000xxxxxxxx3076c19exxxxxxxxxxc1db067aa;
      expv[10] = 171'h04000000xxxxxxxx1036c19exxxxxxxxxx40db067a2;
      expv[11] = 171'h02000000xxxxxxxxxff6c19exxxxxxxxxxxfdb067a0;
      expv[12] = 171'h02000000xxxxxxxxxff6c19exxxxxxxxxxxfdb067a0;
      expv[13] = 171'h02000000xxxxxxxxxff6c19ebxxxxxxxxxxfdb067a4;
      expv[14] = 171'h01000000xxxxxxxx30a7b064xxxxxxxxxxc29ec1910;
      expv[15] = 171'h01000000xxxxxxxx30a7b0647xxxxxxxxxc29ec1916;
      expv[16] = 171'h00800000xxxxxxxx30a7b0647xxxxxxxxxc29ec1916;
      expv[17] = 171'h00400000xxxxxxxx001ce56b7xxxxxxxxx007395ad6;
      expv[18] = 171'h40200000xxxxxxxx256dac5exxxxxxxxxx95b6b1790;
      expv[19] = 171'h20100000xxxxxxxx2efad5fdxxxxxxxxxxbbeb57f5a;
      expv[20] = 171'h10080000xxxxxxxx1ebad5fd7xxxxxxxxx7aeb57f54;
      expv[21] = 171'h10080000xxxxxxxx0bcfb800bxxxxxxxxx2f3ee0024;
      expv[22] = 171'h100800003xxxxxxx118e5f7abxxxxxxxxx46397dea4;
      expv[23] = 171'h000000007xxxxxxx118e5f7abxxxxxxxxx46397dea4;
      expv[24] = 171'h000000003xxxxxxx118e5f7axxxxxxxxxx46397deaa;
      expv[25] = 171'h000000003xxxxxxx3a2d8389xxxxxxxxxxe8b60e24a;
      expv[26] = 171'h000000001xxxxxxxxd16c1c48x7xxxxxxxx45b07120;
      expv[27] = 171'h000000002xxxxxxxxe8b60e270bxxxxxxxxa2d8389a;
      expv[28] = 171'h0000000037xxxxxx31674c0922dxxxxxxxc59d3024a;
      expv[29] = 171'h000000001bxxxxxxx8b3a6048a6xxxxxxxx2ce9812a;
      expv[30] = 171'h000000000dxxxxxx27fb0faa4a37xxxxxx9fec3ea9a;
      expv[31] = 171'h00000000x6xxxxxx27fb0faa4axbxxxxxx9fec3ea92;
      expv[32] = 171'h00000000x37xxxxxx3fd87d53axdxxxxxxxff61f544;
      expv[33] = 171'h00000000xxbxxxxx2a863ab97ax6xxxxxxaa18eae54;
      expv[34] = 171'h00000000xxdxxxxxx5431d5cbax37xxxxxx50c75726;
      expv[35] = 171'h00000000xx6xxxxxxaa18eae7axxbxxxxxxa863ab96;
      expv[36] = 171'h00000000xx37xxxx25f2baa8faxxdxxxxx97caeaa36;
      expv[37] = 171'h00000000xxxbxxxx3e13ccb208xx6xxxxxf84f32c8a;
      expv[38] = 171'h00000000xxxbxxxx313b2dbc08xx6xxxxxc4ecb6f0a;
      expv[39] = 171'h00000000xxxbxxxx10fb2dbc08xx6xxxxx43ecb6f02;
      expv[40] = 171'h00000000xxxbxxxx10fb2dbc08xx6xxxxx43ecb6f02;
      expv[41] = 171'h00000000xxxbxxxx10fb2dbc0axx6xxxxx43ecb6f0a;
      expv[42] = 171'h00000000xxxbxxxx10fb2dbc3axx6xxxxx43ecb6f0e;
      expv[43] = 171'h00000000xxxbxxxx0a4b1b603axx6xxxxx292c6d80e;
      expv[44] = 171'h00000000xxxbxxxx3156330efaxx6xxxxxc558cc3be;
      expv[45] = 171'h00000000xxxbxxxxx8ab19877axx6xxxxxx2ac661de;
      expv[46] = 171'h40000000xxxbxxxx23797ccfbaxx6xxxxx8de5f33ee;
      expv[47] = 171'h60000000xxxbxxxxx1bcbe67faxx6xxxxxx6f2f99fe;
      expv[48] = 171'h30000000xxxbxxxx367b44940axx6xxxxxd9ed12502;
      expv[49] = 171'h30000000xxxdxxxxxb3da24a38xx37xxxxxcf68928e;
      expv[50] = 171'h18000000xxxdxxxx004010eebaxx37xxxx010043ba4;
      expv[51] = 171'h18000000xxx6xxxx1a842cd60axxxbxxxx6a10b3580;
      expv[52] = 171'h0c000000xxx6xxxxxa442cd608xxxbxxxxx910b358a;
      expv[53] = 171'h06000000xxx6xxxx27528ddf08xxxbxxxx9d4a377ca;
      expv[54] = 171'h060000004xx37xxx3fe6ba3a88xxxdxxxxff9ae8eaa;
      expv[55] = 171'h060000000xxxbxxx3fe6ba3a88xxx6xxxxff9ae8ea2;
      expv[56] = 171'h030000004xxxbxxx1fa6ba3a88xxx6xxxx7e9ae8ea2;
      expv[57] = 171'h418000004xxxbxxx0f66ba3a88xxx6xxxx3d9ae8ea2;
      expv[58] = 171'h20c000004xxxbxxx2f26ba3a88xxx6xxxxbc9ae8ea2;
      expv[59] = 171'h106000004xxxbxxx3e74bec9c8xxx6xxxxf9d2fb270;
      expv[60] = 171'hx83000004xxxbxxx034fdef708xxx6xxxx0d3f7bdc0;
      expv[61] = 171'hx41800004xxxbxxx3770b47c88xxx6xxxxddc2d1f20;
      expv[62] = 171'hx20c00004xxxbxxx289ebd4c78xxx6xxxxa27af5314;
      expv[63] = 171'hxx0600004xxxbxxx144f5ea63axxx6xxxx513d7a986;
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
