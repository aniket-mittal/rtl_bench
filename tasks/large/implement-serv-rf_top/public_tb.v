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
    stim[0] = 101'h149139dd4b68650a9ce1631e98;
    stim[1] = 101'h17baeab82982400f6efa5a5ee9;
    stim[2] = 101'h027d7a38fa4ac5f275cf1c3dbc;
    stim[3] = 101'h1d1f7a243e52c89f40bfc0022d;
    stim[4] = 101'h09bb0e4fc4096410bf80159965;
    stim[5] = 101'h0e37fa5ab9457bbb7e39e8acb5;
    stim[6] = 101'h07a889b7510f0fede8b044c745;
    stim[7] = 101'h0523b2963c8ee9ffc099698d6e;
    stim[8] = 101'h0151046c888c4628aeade8c697;
    stim[9] = 101'h063a94f0fa585dcb77a3cf0a11;
    stim[10] = 101'h054205983e65fb2fc5e8bb5de0;
    stim[11] = 101'h086e1293d91ec8957995674344;
    stim[12] = 101'h07a11ee493b631bcf298a2e542;
    stim[13] = 101'h045d1fed55a78dbd182e8d1644;
    stim[14] = 101'h03e42fd95acecec55f8faeef4e;
    stim[15] = 101'h0035b70e190ee082f2dddba3e1;
    stim[16] = 101'h022110ceb4dec07627df7b675f;
    stim[17] = 101'h048b1886fa72945521ad17e63d;
    stim[18] = 101'h0fd11967b49e49422aee7c551e;
    stim[19] = 101'h0fa2766cb1b5e68019316ae33d;
    stim[20] = 101'h0478391e628cc9404bedf3cfd1;
    stim[21] = 101'h0819fa8eb25d794041a469e300;
    stim[22] = 101'h0d00b86f9cd92881ea0543e24b;
    stim[23] = 101'h0cebcc9043f0c0677044313e63;
    stim[24] = 101'h059cb7e7db5051e6d9c8bc266f;
    stim[25] = 101'h012ed9813128dee1a6a7e2006d;
    stim[26] = 101'h02a3eda8c3290b6c61bf98e6a7;
    stim[27] = 101'h01aebad9c10ab164be17ea7845;
    stim[28] = 101'h0bd5cc34d380b7805293cd1a45;
    stim[29] = 101'h076865d055f1ff49f3dab76470;
    stim[30] = 101'h0e92e8b4f60d5c49ec8eefd46d;
    stim[31] = 101'h02d0a2d32dbccc5d4051f2a8a8;
    stim[32] = 101'h04f3b4ad6c5e94904b9e9c3f6c;
    stim[33] = 101'h07d298ed0bda37621a451a8a22;
    stim[34] = 101'h0295d7a59811cbc77a7ff56607;
    stim[35] = 101'h0fe76897c4c84cc7280bd2666a;
    stim[36] = 101'h05f904e263bb3219dba1073f7c;
    stim[37] = 101'h0c10aabe4550644dc999ba642b;
    stim[38] = 101'h0047f557ee51c3b37bb16975eb;
    stim[39] = 101'h08705475e1381b2b6376940d33;
    stim[40] = 101'h04f158aa87e58e6df1a3677851;
    stim[41] = 101'h0f9d64a5b01f3ecf6ba9808fc3;
    stim[42] = 101'h09c48aa40e85456cd9720c6201;
    stim[43] = 101'h0e9540ba79018df4e201a02997;
    stim[44] = 101'h010cfd0c7f75d7bc132474be2d;
    stim[45] = 101'h060dc160d675d58de769828330;
    stim[46] = 101'h0a1e0e9cdc6de1477916f0d85a;
    stim[47] = 101'h08e69ad610cfc36bd052fc34e5;
    stim[48] = 101'h0c768cbaed37b892a657261a2a;
    stim[49] = 101'h09a49f91827e90f7924d56070c;
    stim[50] = 101'h0757918db615b637a7addc5fbe;
    stim[51] = 101'h0c7ce0370cf38e29b520e7bf7e;
    stim[52] = 101'h0adc0674bb6d8a01a2b2dc84a1;
    stim[53] = 101'h0c92f318404269cd44d16793e5;
    stim[54] = 101'h037ed693f7d16d34859a4d74d3;
    stim[55] = 101'h0c9c54e925df8878ed8755c8c1;
    stim[56] = 101'h03efff2f37aae0b2b624dc062f;
    stim[57] = 101'h01764f9266410cfe6b69c25972;
    stim[58] = 101'h041bf38fd0e15097d458aaf17f;
    stim[59] = 101'h020dcdc915cfe3c6b51df26fc7;
    stim[60] = 101'h08edecb421166a8d03f393f90d;
    stim[61] = 101'h05ac63e7dd85251c71a71dd4d1;
    stim[62] = 101'h0450074f758ab388dbc0834b4b;
    stim[63] = 101'h02c17533d2f89245e673b6e653;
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
      expv[2] = 171'h00000000xxxxxxxx182400f6xxxxxxxxxx609003dbx;
      expv[3] = 171'h00000000xxxxxxxx182400f6xxxxxxxxxx609003dbx;
      expv[4] = 171'h00000000xxxxxxxx182400f6xxxxxxxxxx609003db8;
      expv[5] = 171'h00000000xxxxxxxx0096410bxxxxxxxxxx0259042f8;
      expv[6] = 171'h00000000xxxxxxxx1457bbb7xxxxxxxxxx515eeedf8;
      expv[7] = 171'h00000000xxxxxxxxx417bbb7xxxxxxxxxxx05eeedf8;
      expv[8] = 171'h40000000xxxxxxxxx3d7bbb7xxxxxxxxxxxf5eeedfa;
      expv[9] = 171'h40000000xxxxxxxx08c4628axxxxxxxxxx23118a2ba;
      expv[10] = 171'h40000000xxxxxxxx2585dcb7xxxxxxxxxx961772dda;
      expv[11] = 171'h40000000xxxxxxxx2585dcb77xxxxxxxxx961772dd6;
      expv[12] = 171'h40000000xxxxxxxx2585dcb77xxxxxxxxx961772dd6;
      expv[13] = 171'h40000000xxxxxxxx3b631bcf3xxxxxxxxxed8c6f3c6;
      expv[14] = 171'h40000000xxxxxxxx3b631bcf3xxxxxxxxxed8c6f3ce;
      expv[15] = 171'h40000000xxxxxxxx2cecec55fxxxxxxxxxb3b3b157e;
      expv[16] = 171'h40000000xxxxxxxx10ee082f3xxxxxxxxx43b820bce;
      expv[17] = 171'h40000000xxxxxxxx0dec0762xxxxxxxxxx37b01d892;
      expv[18] = 171'h20000000xxxxxxxx0dac0762xxxxxxxxxx36b01d892;
      expv[19] = 171'h50000000xxxxxxxx09e49422bxxxxxxxxx2792508a4;
      expv[20] = 171'h28000000xxxxxxxxx4f24a117xxxxxxxxxx3c928454;
      expv[21] = 171'h14000000xxxxxxxx28cc9404bxxxxxxxxxa33250124;
      expv[22] = 171'h0a000000xxxxxxxx28cc9404bxxxxxxxxxa33250124;
      expv[23] = 171'h05000000xxxxxxxx0d92881exxxxxxxxxx364a207a0;
      expv[24] = 171'hx2800000xxxxxxxxxd52881exxxxxxxxxxx54a207a0;
      expv[25] = 171'hx1400000xxxxxxxxxd12881exxxxxxxxxxx44a207a0;
      expv[26] = 171'hx0a00000xxxxxxxx128dee1axxxxxxxxxx4a37b8690;
      expv[27] = 171'hxx500000xxxxxxxxx24dee1axxxxxxxxxxx937b8690;
      expv[28] = 171'hxx280000xxxxxxxx10ab164bxxxxxxxxxx42ac592f0;
      expv[29] = 171'hxx140000xxxxxxxx380b7805xxxxxxxxxxe02de0140;
      expv[30] = 171'hxx0a0000xxxxxxxx1f1ff49f3xxxxxxxxx7c7fd27c6;
      expv[31] = 171'hxx0a0000xxxxxxxx1f1ff49fxxxxxxxxxx7c7fd27c2;
      expv[32] = 171'hxxx50000xxxxxxxx2edff49fxxxxxxxxxxbb7fd27ca;
      expv[33] = 171'hxxx500002xxxxxxx05e94904xxxxxxxxxx17a524122;
      expv[34] = 171'hxxx500003xxxxxxx3da37621xxxxxxxxxxf68dd8862;
      expv[35] = 171'hxxx500003xxxxxxx011cbc77xxexxxxxxx0472f1de2;
      expv[36] = 171'hxxx500003xxxxxxx011cbc77xxfxxxxxxx0472f1de2;
      expv[37] = 171'hxxx280003xxxxxxx3bb3219dxxfxxxxxxxeecc86762;
      expv[38] = 171'h2xx140007exxxxxxxb73219dxxfxxxxxxxxdcc8676a;
      expv[39] = 171'h1xx0a0005fxxxxxx251c3b37bx7xxxxxxx9470ecde4;
      expv[40] = 171'h0xxx50005fxxxxxx1381b2b63x7xxxxxxx4e06cad84;
      expv[41] = 171'h0xxx28005fxxxxxx1381b2b6xx7xxxxxxx4e06cad82;
      expv[42] = 171'h02xx14005fxxxxxx01f3ecf6xx7xxxxxxx07cfb3da2;
      expv[43] = 171'h01xx0a005fxxxxxx21b3ecf6xx7xxxxxxx86cfb3daa;
      expv[44] = 171'h00xxx5005fxxxxxx1018df4exx7xxxxxxx40637d38a;
      expv[45] = 171'h00xxx2805fxxxxxx375d7bc13x7xxxxxxxdd75ef044;
      expv[46] = 171'h00xxx2802fxxxxxx275d58de78bexxxxxx9d7563794;
      expv[47] = 171'h00xxx28017xxxxxx33aeac6fx05fxxxxxxcebab1bca;
      expv[48] = 171'h00xxx2800bexxxxx33aeac6fx02fxxxxxxcebab1bca;
      expv[49] = 171'h00xxx28005fxxxxx137b892ax017xxxxxx4dee24a92;
      expv[50] = 171'h002xx14005fxxxxx27e90f79x017xxxxxx9fa43de42;
      expv[51] = 171'h001xx0a045fxxxxx215b637a7a17xxxxxx856d8de96;
      expv[52] = 171'h000xxx5045fxxxxx215b637ax217xxxxxx856d8de90;
      expv[53] = 171'h000xxx5022fxxxxx36d8a01ax28bexxxxxdb6280680;
      expv[54] = 171'hx00xxx28117xxxxxxb6c500dxx45fxxxxxxdb140340;
      expv[55] = 171'hx002xx1448bexxxxxdb62806xx22fxxxxxx6d8a01aa;
      expv[56] = 171'hx001xx0a445fxxxxxd762806xx117xxxxxx5d8a01a2;
      expv[57] = 171'hxx00xxx5445fxxxx3aae0b2b7x117xxxxxeab82cadc;
      expv[58] = 171'hxx00xxx2c22fxxxx2410cfe6bx08bexxxx90433f9ae;
      expv[59] = 171'hxx002xx14117xxxx2410cfe6bx045fxxxx90433f9ae;
      expv[60] = 171'hxx001xx0c08bexxx2410cfe6bx022fxxxx90433f9a6;
      expv[61] = 171'hxxx00xxx408bexxx1166a8d03x022fxxxx459aa3406;
      expv[62] = 171'hxxx00xxxx045fxxxx8b354683xx117xxxxx2cd51a0e;
      expv[63] = 171'hxxx00xxxx045fxxx18ab388dbxx117xxxx62ace236c;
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
