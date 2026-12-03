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
    stim[0] = 101'h18d449e48b1179e3f2cf40b965;
    stim[1] = 101'h1d8cef97b6b4c4fac5379f2de5;
    stim[2] = 101'h0bfd98f0c851fb16f8993787d6;
    stim[3] = 101'h031015af842774f8b891ac8708;
    stim[4] = 101'h0f8cee1ec918b0a4e596e783be;
    stim[5] = 101'h0cdf78a3867c6298d5d1c7de27;
    stim[6] = 101'h0a309d1605f64abec111c49058;
    stim[7] = 101'h0287816098b32725be1d0e9dd9;
    stim[8] = 101'h0c8bd4323c9b096e880274a933;
    stim[9] = 101'h0efe11aeb032c7e590de0f178a;
    stim[10] = 101'h0c85f5b15dbf81916a60276e45;
    stim[11] = 101'h0675ae80a05f76a32fe377cd08;
    stim[12] = 101'h06376406489a40cde5e0b2a3c4;
    stim[13] = 101'h0ef32fcdec444f3cc713bdd354;
    stim[14] = 101'h0ab5a759feb4a7d06e428e2d80;
    stim[15] = 101'h0876d71c9d49c67421e7b69462;
    stim[16] = 101'h0f5201ec34ef4cda1fac5ae764;
    stim[17] = 101'h0319d651fbce27917cca58af79;
    stim[18] = 101'h0af6f041317ebe61a932bad6c4;
    stim[19] = 101'h0fb5568cb830b841ad9febd955;
    stim[20] = 101'h09f9b501c0b6da0309bafe3d13;
    stim[21] = 101'h07d9d190031a0962853ce51d9f;
    stim[22] = 101'h08e9f640cd7c29c5d8166891bf;
    stim[23] = 101'h01df54dd9ab0b17c2c42c494a1;
    stim[24] = 101'h074f27e4953a82a046682869a9;
    stim[25] = 101'h08a01e6017ecc498427a1f12a4;
    stim[26] = 101'h0e2c4ffcde0ba848e06ab3a069;
    stim[27] = 101'h0de33b59da1904f870dbb4c43d;
    stim[28] = 101'h053c92b34f8f9c1e2d82544d10;
    stim[29] = 101'h02e93115970abe1b335d4b919f;
    stim[30] = 101'h0cdc913a0f6f9fe3aa19d8b0fa;
    stim[31] = 101'h007d7bcf8f513d7b7a3581e1dc;
    stim[32] = 101'h00158f91a1fc7ba18ee37cb44c;
    stim[33] = 101'h01a321106a8277dd0e53adcc8a;
    stim[34] = 101'h0dca3b29bb89a5d5856e20a71b;
    stim[35] = 101'h04ac34dbd584f48c574c1dcafe;
    stim[36] = 101'h0a48f89334539f306c45e00adb;
    stim[37] = 101'h0bd62988d1e39644505736e9e5;
    stim[38] = 101'h0a0ce5fec5a4a27954c307c558;
    stim[39] = 101'h0a61ed1c7eba40b47f14b9747d;
    stim[40] = 101'h09390c84df39ba5ca11bd4336a;
    stim[41] = 101'h0e2f2ea833be6e5c36db5d7f95;
    stim[42] = 101'h0801e7dbfb1fd50222dd1ce1a2;
    stim[43] = 101'h03e31da69836a8a7cbc209b8f6;
    stim[44] = 101'h0f9af2a723d9cec8429cb3008a;
    stim[45] = 101'h01cb908ea168242fa79ef985b1;
    stim[46] = 101'h0ad8d4d84da5e2f64700bb11dc;
    stim[47] = 101'h0b623f48a191afff78fd8e1ead;
    stim[48] = 101'h0da30aa409f657c737b7a0eca3;
    stim[49] = 101'h0484bb0e4ac3726efdc2140418;
    stim[50] = 101'h05c4b035a8df2eef9b57a5b84c;
    stim[51] = 101'h00006fa21f158c7aa85a0b038c;
    stim[52] = 101'h0a51abf3549ddd36c46d2639eb;
    stim[53] = 101'h0f903d847c758131bba6078de4;
    stim[54] = 101'h0d1e9022778364b44e4aa41caa;
    stim[55] = 101'h0ca6b433f52515b91b0bcdc009;
    stim[56] = 101'h03fc1414519247b6dab072fcde;
    stim[57] = 101'h0a4e3a88ec33f4e90b5ebbfd5f;
    stim[58] = 101'h07c684fa6f25538bcff30ae457;
    stim[59] = 101'h0106ee0e1d84a2b9639cfb1d2f;
    stim[60] = 101'h07b95228346f1a1768c067bc4c;
    stim[61] = 101'h01580450eb05cba3815a155491;
    stim[62] = 101'h0448c672ef757a4e54f6723ace;
    stim[63] = 101'h026ff594abaf85015690422588;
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
      expv[1] = 171'h00000000xxxxxxxx31179e3fxxxxxxxxxxc45e78fcx;
      expv[2] = 171'h00000000xxxxxxxx31179e3f3xxxxxxxxxc45e78fce;
      expv[3] = 171'h00000000xxxxxxxx31179e3f3xxxxxxxxxc45e78fce;
      expv[4] = 171'h00000000xxxxxxxx31179e3f3xxxxxxxxxc45e78fc6;
      expv[5] = 171'h00000000xxxxxxxx31179e3f3xxxxxxxxxc45e78fc6;
      expv[6] = 171'h00000000xxxxxxxx31179e3fxxxxxxxxxxc45e78fc2;
      expv[7] = 171'h00000000xxxxxxxx10d79e3f3xxxxxxxxx435e78fc4;
      expv[8] = 171'h00000000xxxxxxxx0b32725bf8xxxxxxxx2cc9c96f4;
      expv[9] = 171'h000000001xxxxxxx0599392dc8xxxxxxxx1664e4b70;
      expv[10] = 171'h000000002xxxxxxx22cc9c96d0xxxxxxxx8b32725b0;
      expv[11] = 171'h000000003xxxxxxx1bf81916badxxxxxxx6fe0645a6;
      expv[12] = 171'h00000000xxxxxxxx05f76a32faxxxxxxxx17dda8cb6;
      expv[13] = 171'h00000000xdxxxxxxx2fbb5197axxxxxxxxxbeed4656;
      expv[14] = 171'h00000000xxxxxxxx0444f3cc7axxxxxxxx1113cf31e;
      expv[15] = 171'h00000000xxxxxxxx2b4a7d06faxxxxxxxxad29f41bc;
      expv[16] = 171'h00000000xxxxxxxx2b4a7d06f8xxxxxxxxad29f41bc;
      expv[17] = 171'h00000000xxxxxxxx0ef4cda1f8xxxxxxxx3bd336876;
      expv[18] = 171'h00000000xxxxxxxx0ef4cda1f8xdxxxxxx3bd336876;
      expv[19] = 171'h000000003xxxxxxx077a66d0f8xxxxxxxx1de99b436;
      expv[20] = 171'hx00000003xdxxxxx23bd33687xxxxxxxxx8ef4cda16;
      expv[21] = 171'hx00000003xxxxxxx23bd33687xfxxxxxxx8ef4cda16;
      expv[22] = 171'hx00000003xxxxxxx23bd33687xfxdxxxxx8ef4cda16;
      expv[23] = 171'hxx0000007fxxxxxx23bd3368xxfxxxxxxx8ef4cda18;
      expv[24] = 171'hxx0000005fxdxxxx337d3368xx7xxxxxxxcdf4cda18;
      expv[25] = 171'hxx0000004fxxxxxx13a82a047x3fxxxxxx4ea0a811e;
      expv[26] = 171'h0x0000004fxxxxxx3ecc4984xx3fxxxxxxfb3126108;
      expv[27] = 171'h0x000000x7xxxxxx1f6624c23xxfxdxxxx7d989308e;
      expv[28] = 171'h0xx00000x7xxxxxx0fb312613xxfxdxxxx3ecc4984e;
      expv[29] = 171'h0xx00000x7xxxxxx0fb31261xxxfxdxxxx3ecc4984a;
      expv[30] = 171'h0xx00000x3fxxxxx30abe1b33xxfxxxxxxc2af86cc4;
      expv[31] = 171'h0xx00000xxfxdxxx36f9fe3abxx7xxxxxxdbe7f8ea4;
      expv[32] = 171'h0xx00000xxfxxxxx3513d7b7bxx3fxxxxxd44f5edee;
      expv[33] = 171'h0xx00000xxfxxxxx1fc7ba18fxx3fxxxxx7f1ee863e;
      expv[34] = 171'h00x00000xxfxxxxx28277dd0fxx3fxxxxxa09df743e;
      expv[35] = 171'h40xx0000xxfxxxxxx413bee87xx3fxxxxxx04efba1e;
      expv[36] = 171'h20xx0000xxfxxxxx184f48c5xxx3fxxxxx613d23152;
      expv[37] = 171'h10xx0000xxfxxxxxx80f48c5xxx3fxxxxxx03d23152;
      expv[38] = 171'h10xx0000xx7xxxxxx80f48c5xxxxfxdxxxx03d23152;
      expv[39] = 171'h10xx0000xx3fxxxxx80f48c57xxxfxxxxxx03d23156;
      expv[40] = 171'h080x0000xx3fxxxx2ba40b47fxxxfxxxxxae902d1f4;
      expv[41] = 171'h080x0000xxxfxdxx2ba40b47xxxx7xxxxxae902d1f2;
      expv[42] = 171'h080x0000xxxfxxxx3be6e5c3xxxx3fxxxxef9b970d2;
      expv[43] = 171'h440xx000xxx7xxxx31fd5022xxxxxfxdxxc7f540882;
      expv[44] = 171'h220xx000xxx7xxxx036a8a7cxxxxxfxdxx0daa29f22;
      expv[45] = 171'h110xx000xxx7xxxx3d9cec84xxxxxfxdxxf673b2102;
      expv[46] = 171'h0880x0000xx3fxxx168242faxxxxxfxxxx5a090be92;
      expv[47] = 171'h0440xx004xx3fxxx1a5e2f64xxxxxfxxxx6978bd912;
      expv[48] = 171'h0220xx004xx3fxxx1a5e2f64xxxxxfxxxx6978bd912;
      expv[49] = 171'h0110xx004xx3fxxx1f657c73xxxxxfxxxx7d95f1cd2;
      expv[50] = 171'h00880x004xx3fxxx1f657c73xxxxxfxxxx7d95f1cd2;
      expv[51] = 171'h00880x00xxxxfxdx0df2eef9xxxxx7xxxx37cbbbe62;
      expv[52] = 171'h00880x00xxxxfxxx26f9777cfxxxx3fxxx9be5ddf3e;
      expv[53] = 171'h00880x00xxxx7xxx26f9777cfxxxxxfxdx9be5ddf3e;
      expv[54] = 171'h00880x00xxxx3fxx0758131bbxxxxxfxxx1d604c6e6;
      expv[55] = 171'h00880x00xxxxxfxd38364b44xxxxxx7xxxe0d92d130;
      expv[56] = 171'h00880x00xxxxxfxx12515b91xxxxxx3fxx49456e460;
      expv[57] = 171'hx0440xx0xxxxxfxx19247b6dxxxxxx3fxx6491edb60;
      expv[58] = 171'hx0220xx0xxxxxfxx033f4e90xxxxxx3fxx0cfd3a42a;
      expv[59] = 171'hx0110xx0xxxxxfxx325538bcxxxxxx3fxxc954e2f32;
      expv[60] = 171'hx0110xx0xxxxx7xx184a2b960xxxxxxfxx6128ae588;
      expv[61] = 171'hx0110xx02xxxx3fx2c2515cb0xxxxxxfxxb094572c8;
      expv[62] = 171'hx0110xx01xxxxxfx16128ae58xxxxxx7xx584a2b968;
      expv[63] = 171'hx0110xx02xxxxxfx2b094572cxaxxxx3fxac2515cb8;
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
