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
    stim[0] = 101'h170860526a0224f72bd2df4e7a;
    stim[1] = 101'h1ede78c80024aaf357cb8798ae;
    stim[2] = 101'h047e6a4e89d7fe68e26a061e62;
    stim[3] = 101'h06179292e0e90676a9bf77d95e;
    stim[4] = 101'h01b3d73050941d13ce033b3b2c;
    stim[5] = 101'h0367f261fc0855759e1159f5a6;
    stim[6] = 101'h06b5b2926ca70fca29ebc9aedc;
    stim[7] = 101'h07f634d3d7ce0854811f3733b9;
    stim[8] = 101'h05243ff0247a7bf5ebc4cff1a9;
    stim[9] = 101'h0f479fa3bb2c23f3eff0f5a1b9;
    stim[10] = 101'h0a34e94265fa189da98dff2d03;
    stim[11] = 101'h07a62a51465c5443bdea7c26c9;
    stim[12] = 101'h086f1134d0ed254edf14d9c4a4;
    stim[13] = 101'h0be9fc2980f295df97a0db091b;
    stim[14] = 101'h01d451eb156cdc19e963bee7f1;
    stim[15] = 101'h02190d8cf31da9c4077abd2d01;
    stim[16] = 101'h0c659a0e61d513fd89b52fc53f;
    stim[17] = 101'h0f8e27849d98f2fb1189235b5b;
    stim[18] = 101'h0d7e8022be1c742dd615e5eeea;
    stim[19] = 101'h0c159ce0e3193d42fea13a1f9d;
    stim[20] = 101'h08670765de5f1cc6f0a27dcc2a;
    stim[21] = 101'h017cadc111cd6165154893a673;
    stim[22] = 101'h05c1c8fbf3ae75dd9460f18166;
    stim[23] = 101'h0a40d151c7c97ba9913d131e8d;
    stim[24] = 101'h07df6eca0a68bfef4011aa92d0;
    stim[25] = 101'h0e148fa45f44e457a9f18b11fc;
    stim[26] = 101'h0c78f98ad1bb20992a376ea030;
    stim[27] = 101'h0f1ad0d5764379981049d9effb;
    stim[28] = 101'h04b88530bd9bc12da73350881d;
    stim[29] = 101'h0d32ee9def25594e8c01aeb22f;
    stim[30] = 101'h05779fa07689ee87bdbd8db7fb;
    stim[31] = 101'h0a12509d6478b6b46fafb0dcfa;
    stim[32] = 101'h131b76a173abb433b32b4c811e;
    stim[33] = 101'h08f2bc414424ad4da7b40543d2;
    stim[34] = 101'h1c3401503f9819c083cd433461;
    stim[35] = 101'h062134afe06270dae1b47078f8;
    stim[36] = 101'h0d4dfdc770d64cf2e01504d96c;
    stim[37] = 101'h0a64cb45bb3df5133b6850b7b7;
    stim[38] = 101'h0478ff9d679b9cea60d89ceebf;
    stim[39] = 101'h0f8ecd34ad30ebbb73d6c4ac5b;
    stim[40] = 101'h0be912bea06bf9d2303e09897c;
    stim[41] = 101'h0d7004341357b97357c099ea18;
    stim[42] = 101'h063454482440304cd2d08b00a7;
    stim[43] = 101'h03b8943fe3066733aa993765a2;
    stim[44] = 101'h0a20df6b6841d326d580a01c6c;
    stim[45] = 101'h0c3e3f0ca35ed3a851a06bdef0;
    stim[46] = 101'h078cdb9b4042f79e9b95aa6727;
    stim[47] = 101'h00fecff75824db97f9d692a81d;
    stim[48] = 101'h0456ff5e92d48ea7ad023512b6;
    stim[49] = 101'h002bbafac3388257439a3cba20;
    stim[50] = 101'h06583570bf88a37462789d5013;
    stim[51] = 101'h0e59ed4f3b430be5466bd68e80;
    stim[52] = 101'h08e94a4abbfbc85c4151445e7e;
    stim[53] = 101'h0a4f2fd24527eeec8cfc8cee96;
    stim[54] = 101'h07a31f8ef5ca90343ac02cae64;
    stim[55] = 101'h000c00a5bcb561b678f14f9bd7;
    stim[56] = 101'h00332c7ffff0656b4c934903de;
    stim[57] = 101'h0b159908ed0bcd56c6b238cc94;
    stim[58] = 101'h07af37b0af040c33baf2015215;
    stim[59] = 101'h0a166c8842b9eb63d47dde9c4d;
    stim[60] = 101'h0ba2dd1cf15bf339fcba27bb95;
    stim[61] = 101'h090105a2147c3b8914430023ae;
    stim[62] = 101'h046cb46c8365ff2b74a7847316;
    stim[63] = 101'h08f3eeaf5aabf12361e1e5f261;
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
      expv[1] = 171'h00000000xxxxxxxx20224f72xxxxxxxxxx80893dcax;
      expv[2] = 171'h00000000xxxxxxxx024aaf35xxxxxxxxxx092abcd5x;
      expv[3] = 171'h00000000xxxxxxxx1d7fe68exxxxxxxxxx75ff9a38x;
      expv[4] = 171'h00000000xxxxxxxx1d7fe68exxxxxxxxxx75ff9a38x;
      expv[5] = 171'h00000000xxxxxxxx0941d13cxxxxxxxxxx250744f3x;
      expv[6] = 171'h00000000xxxxxxxx00855759xxxxxxxxxx02155d678;
      expv[7] = 171'h00000000xxxxxxxxx0455759xxxxxxxxxxx1155d67a;
      expv[8] = 171'h00000000xxxxxxxxx022abacxxxxxxxxxxx08aaeb32;
      expv[9] = 171'h00000000xxxxxxxx07a7bf5ebxxxxxxxxx1e9efd7ae;
      expv[10] = 171'h000000005xxxxxxx32c23f3efxxxxxxxxxcb08fcfbe;
      expv[11] = 171'h000000000xxxxxxx32c23f3efxxxxxxxxxcb08fcfb4;
      expv[12] = 171'h000000002xxxxxxx32c23f3exx9xxxxxxxcb08fcfb8;
      expv[13] = 171'h000000001xxxxxxx0ed254edxx4xxxxxxx3b4953b78;
      expv[14] = 171'h0000000009xxxxxx0f295df9xx2xxxxxxx3ca577e58;
      expv[15] = 171'h0000000024xxxxxx0f295df97x9xxxxxxx3ca577e56;
      expv[16] = 171'h4000000012xxxxxx31da9c407x49xxxxxxc76a71016;
      expv[17] = 171'h2000000009xxxxxxx8ed4e203x24xxxxxxx3b538806;
      expv[18] = 171'h10000000449xxxxxx8ed4e203x12xxxxxxx3b53880e;
      expv[19] = 171'h08000000449xxxxx21c742ddxx12xxxxxx871d0b750;
      expv[20] = 171'hx4000000449xxxxx3193d42fxx12xxxxxxc64f50bf0;
      expv[21] = 171'hx2000000449xxxxx1153d42ffx12xxxxxx454f50bfc;
      expv[22] = 171'hx1000000449xxxxx1153d42ffx12xxxxxx454f50bfc;
      expv[23] = 171'hxx800000449xxxxx1153d42ffx12xxxxxx454f50bfc;
      expv[24] = 171'h0x400000449xxxxx1153d42ffx12xxxxxx454f50bf4;
      expv[25] = 171'h0x400000x24xxxxxx8a9ea17fxx9xxxxxxx2a7a85f4;
      expv[26] = 171'h0x400000x12xxxxxx454f50bfxx49xxxxxx153d42fe;
      expv[27] = 171'h0x400000xx9xxxxx1bb20992bxx24xxxxx6ec8264ae;
      expv[28] = 171'h0x400000xx49xxxx1bb20992xxx12xxxxx6ec8264a2;
      expv[29] = 171'h0x400000xx24xxxx19bc12da7xxx9xxxxx66f04b694;
      expv[30] = 171'h0x200000xx24xxxx19bc12daxxxx9xxxxx66f04b69a;
      expv[31] = 171'h0x100000xx24xxxxx97c12da7xxx9xxxxxx5f04b69e;
      expv[32] = 171'h0x100000xx12xxxx078b6b46xxxx49xxxx1e2dad1b2;
      expv[33] = 171'h000000005xx9xxxx3abb433bxxxx24xxxxeaed0cec2;
      expv[34] = 171'h000000001xx9xxxx024ad4daxxxx24xxxx092b53690;
      expv[35] = 171'h000000006xx49xxx39819c0838xx12xxxxe60670204;
      expv[36] = 171'h000000006xx49xxx39819c0838xx12xxxxe60670204;
      expv[37] = 171'h000000006xx49xxx39819c0838xx12xxxxe60670204;
      expv[38] = 171'h000000006xx49xxx33df5133b8xx12xxxxcf7d44ce4;
      expv[39] = 171'h000000001xx24xxx19efa899fa5xx9xxxx67bea267e;
      expv[40] = 171'h000000002xx12xxx130ebbb738axx49xxx4c3aeedc4;
      expv[41] = 171'h400000002xx12xxx29875ddbb8axx49xxxa61d776e4;
      expv[42] = 171'h200000002xx12xxx357b973578axx49xxxd5ee5cd54;
      expv[43] = 171'h100000006xx12xxx040304cd10axx49xxx100c13340;
      expv[44] = 171'h10000000x5xx9xxx3066733a90xxx24xxxc199ccea0;
      expv[45] = 171'h10000000xaxx49xx1833399d50xxx12xxx60cce6750;
      expv[46] = 171'h10000000xxxx24xx0c199cce90x5xx9xxx3066733a0;
      expv[47] = 171'h10000000xxxx12xx042f79e990xaxx49xx10bde7a60;
      expv[48] = 171'h10000000xx5xx9xx042f79e990xxxx24xx10bde7a60;
      expv[49] = 171'h10000000xxaxx49x042f79e990xxxx12xx10bde7a60;
      expv[50] = 171'h10000000xxxxx24x3388257410xx5xx9xxce2095d00;
      expv[51] = 171'h48000000xxxxx24x388a374638xx5xx9xxe228dd184;
      expv[52] = 171'h24000000xxxxx24x3430be5478xx5xx9xxd0c2f9514;
      expv[53] = 171'h12000000xxxxx24x1a185f2a38xx5xx9xx68617ca84;
      expv[54] = 171'h09000000xxxxx24x0d0c2f9538xx5xx9xx3430be54e;
      expv[55] = 171'h04800000xxxxx12x1ca90343b8xxaxx49x72a40d0ee;
      expv[56] = 171'h02400000xxxxx12x1ca90343xxxxaxx49x72a40d0e2;
      expv[57] = 171'h01200000xxx5xx9xxc690343xxxxxxx24xx1a40d0e0;
      expv[58] = 171'hx09000004xxaxx4910bcd56c7xxxxxx12x42f355b14;
      expv[59] = 171'hx04800004xxaxx493040c33bbxxxxxx12xc1030ceee;
      expv[60] = 171'hx02400004xxaxx491820619dfxxxxxx12x60818677e;
      expv[61] = 171'h1x1200004xxaxx491820619dfxxxxxx12x60818677e;
      expv[62] = 171'h0x0900004xxaxx491820619dfxxxxxx12x608186776;
      expv[63] = 171'h0x0900004xxxxx241820619dfxxxx5xx9x608186776;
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
