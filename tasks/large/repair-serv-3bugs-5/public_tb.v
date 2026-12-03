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
    stim[0] = 101'h119bdabd3136e5561ac8846f74;
    stim[1] = 101'h1bc792a61592537248bf0b4024;
    stim[2] = 101'h0caca8bfcb30f598d078f04383;
    stim[3] = 101'h09450f77cab6aef2845046ea44;
    stim[4] = 101'h0b636c10a97e3ae7baf925778c;
    stim[5] = 101'h0b7de4ead4f534d8e0b7043220;
    stim[6] = 101'h0ff9ba86b78b7cba8654c8b6ee;
    stim[7] = 101'h0ac735b388e9c147fc7fc86bfd;
    stim[8] = 101'h04473cb1caec78ba99e8d0a17c;
    stim[9] = 101'h071c6ac914f59581aafb752490;
    stim[10] = 101'h010f0079faa4090100e8db6328;
    stim[11] = 101'h02f201035fa767c8b64964a04f;
    stim[12] = 101'h06de11fe1bb7e6cde34ed45212;
    stim[13] = 101'h0d11b1d89258cf8a5e739e13c5;
    stim[14] = 101'h0160154bf169e3b14a489073ac;
    stim[15] = 101'h0070018f9b1dd1094d7b5dddfd;
    stim[16] = 101'h09a5d330dbce78468682a32226;
    stim[17] = 101'h08b6a919c62e9bcf6712348c37;
    stim[18] = 101'h072537d4a7ff64edd7a995038e;
    stim[19] = 101'h0ce6fa91817385e2afed3248a5;
    stim[20] = 101'h071fac794f586bc191835c9541;
    stim[21] = 101'h02f5def39ef928fe90b7abb0f3;
    stim[22] = 101'h00688ebd42cfc0238eec000a62;
    stim[23] = 101'h0e943cda7c86b1607dd96eae7c;
    stim[24] = 101'h0f49b2e67d134966e5783d8548;
    stim[25] = 101'h014e67ee9eed64240c2d2b6236;
    stim[26] = 101'h077e4e58eb10a11ad20e13cf58;
    stim[27] = 101'h0246f45a8d753a2c3198b97401;
    stim[28] = 101'h09c4d296035a0e111f646a3f6e;
    stim[29] = 101'h0b2652b511331b912be929c4cd;
    stim[30] = 101'h0cc2f2a00c7914748945693bc1;
    stim[31] = 101'h001ae5c90db21088f2a5940729;
    stim[32] = 101'h0f72366173f437359e2082af7b;
    stim[33] = 101'h034151b062d29a122b84f9be5b;
    stim[34] = 101'h06fb7c591ca0342133df2df6a5;
    stim[35] = 101'h0106fcabf0884f61e280d61b88;
    stim[36] = 101'h0a1c50c5fa2b9a8fd6a5b813b5;
    stim[37] = 101'h07eb93026f632dad5a2363dafe;
    stim[38] = 101'h0e7487cfb52b01b34c40f71aa0;
    stim[39] = 101'h03222d2a64bcd974667267a3fc;
    stim[40] = 101'h03a582125337e185812a646518;
    stim[41] = 101'h0e1cf7c320c95590bc2d59a793;
    stim[42] = 101'h0b7c29f79427a68eb4924e516a;
    stim[43] = 101'h050e1bee20cab0fc4284d3ea51;
    stim[44] = 101'h0f23fef96c3dc87a719fcdab16;
    stim[45] = 101'h03c7e523528adf357717da7b29;
    stim[46] = 101'h06043ff03427872a8e03a0523a;
    stim[47] = 101'h01875fbf8cef8717e63b025aaa;
    stim[48] = 101'h035b25d36df2651702c43b7930;
    stim[49] = 101'h0f52531cad96fcb5a31ee44bb9;
    stim[50] = 101'h03d3760afb30bcaa59bf41d7d3;
    stim[51] = 101'h0591a0e3ed92786a7804f9b987;
    stim[52] = 101'h016a352d78be918416f295e6da;
    stim[53] = 101'h00853baa497622cd90d6aaf1d0;
    stim[54] = 101'h03a14a7f926ea4e73a7807f22b;
    stim[55] = 101'h0be4956300faefd61698c01635;
    stim[56] = 101'h0beab9c9459683aacb3f712b3f;
    stim[57] = 101'h090e198ebac4b23b22af41d238;
    stim[58] = 101'h0e300e48f7530d1b2c4be39343;
    stim[59] = 101'h0b40916e79a655470def33db29;
    stim[60] = 101'h0c8120f4da82710d9de6e61e1d;
    stim[61] = 101'h0917a022f53307e28159152309;
    stim[62] = 101'h0ff1673991310c0daed4abfbad;
    stim[63] = 101'h029128bf1232af0e2ee42b611e;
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
      expv[1] = 171'h00000000xxxxxxxx136e5561xxxxxxxxxx4db95586x;
      expv[2] = 171'h00000000xxxxxxxx136e5561xxxxxxxxxx4db95586a;
      expv[3] = 171'h00000000xxxxxxxx136e5561xxxxxxxxxx4db95586a;
      expv[4] = 171'h00000000xxxxxxxx136e5561xxxxxxxxxx4db95586a;
      expv[5] = 171'h00000000xxxxxxxx17e3ae7bxxxxxxxxxx5f8eb9eea;
      expv[6] = 171'h00000000xxxxxxxx2bf1d73dcxxxxxxxxxafc75cf72;
      expv[7] = 171'h00000000xxxxxxxx38b7cba84xxxxxxxxxe2df2ea1a;
      expv[8] = 171'h40000000xxxxxxxx3877cba84xxxxxxxxxe1df2ea1a;
      expv[9] = 171'h20000000xxxxxxxx3837cba84xxxxxxxxxe0df2ea1a;
      expv[10] = 171'h10000000xxxxxxxx0f59581a8xxxxxxxxx3d65606aa;
      expv[11] = 171'h10000000xxxxxxxxx7acac0d4xxxxxxxxxxeb2b035a;
      expv[12] = 171'h10000000xxxxxxxx3a767c8b7xxxxxxxxxe9d9f22d4;
      expv[13] = 171'h10000000xxxxxxxx3b7e6cde3xxxxxxxxxedf9b3784;
      expv[14] = 171'h10000000xxxxxxxx258cf8a5fxxxxxxxxx9633e2974;
      expv[15] = 171'h10000000xxxxxxxx169e3b14bxxxxxxxxx5a78ec524;
      expv[16] = 171'h10000000xxxxxxxx169e3b14bxxxxxxxxx5a78ec524;
      expv[17] = 171'h10000000xxxxxxxx3ce784687xxxxxxxxxf39e11a14;
      expv[18] = 171'hx8000000xxxxxxxx22e9bcf67xxxxxxxxx8ba6f3d94;
      expv[19] = 171'hx4000000xxxxxxxx3ff64edd7xxxxxxxxxffd93b75e;
      expv[20] = 171'hx2000000xxxxxxxx17385e2afxxxxxxxxx5ce178abe;
      expv[21] = 171'hxx000000xxxxxxxx2b9c2f15xxxxxxxxxxae70bc550;
      expv[22] = 171'hxx800000xxxxxxxx2b9c2f15xxxxxxxxxxae70bc55a;
      expv[23] = 171'hxx400000xxxxxxxx2cfc0238xxxxxxxxxxb3f008e3a;
      expv[24] = 171'hxx200000xxxxxxxxxcbc0238xxxxxxxxxxx2f008e32;
      expv[25] = 171'hxxx00000xxxxxxxxxcbc0238xxxxxxxxxxx2f008e3a;
      expv[26] = 171'hxxx00000xxxxxxxxxe5e011c78xxxxxxxxx9780471e;
      expv[27] = 171'hxxx80000xxxxxxxx310a11ad38xxxxxxxxc42846b4e;
      expv[28] = 171'hxxx40000xxxxxxxx310a11adx0xxxxxxxxc42846b40;
      expv[29] = 171'hxxx20000xxxxxxxx35a0e111x0xxxxxxxxd68384470;
      expv[30] = 171'hxxxx0000xxxxxxxx1331b912x0xxxxxxxx4cc6e44a0;
      expv[31] = 171'hxxxx8000xxxxxxxx22f1b912x0xxxxxxxx8bc6e44aa;
      expv[32] = 171'hxxxx80003xxxxxxx1b21088f3axxxxxxxx6c84223c6;
      expv[33] = 171'hxxxx80001xxxxxxx3f437359faxxxxxxxxfd0dcd676;
      expv[34] = 171'hxxxx80000xxxxxxx2d29a122ba3xxxxxxxb4a6848a6;
      expv[35] = 171'hxxxx40004xxxxxxx0a034213xx1xxxxxxx280d084c0;
      expv[36] = 171'hxxxx20004xxxxxxx0884f61exx1xxxxxxx2213d8780;
      expv[37] = 171'h0xxxx0004xxxxxxx22b9a8fdxx1xxxxxxx8ae6a3f50;
      expv[38] = 171'h0xxxx8004xxxxxxx3632dad5b81xxxxxxxd8cb6b56c;
      expv[39] = 171'h0xxxx40043xxxxxx3632dad5bx0xxxxxxxd8cb6b56e;
      expv[40] = 171'h0xxxx20043xxxxxx0bcd97467x0xxxxxxx2f365d194;
      expv[41] = 171'h00xxxx0041xxxxxx0bcd97467x0xxxxxxx2f365d194;
      expv[42] = 171'h00xxxx8040xxxxxx0bcd97467x03xxxxxx2f365d194;
      expv[43] = 171'h00xxxx8000xxxxxx25e6cba33x01xxxxxx979b2e8c6;
      expv[44] = 171'h00xxxx4000xxxxxx0cab0fc43x01xxxxxx32ac3f106;
      expv[45] = 171'h00xxxx2040xxxxxxx65587e20x01xxxxxxx9561f88a;
      expv[46] = 171'h00xxxx20603xxxxx28adf3574x80xxxxxxa2b7cd5da;
      expv[47] = 171'h00xxxx20301xxxxx027872a8fxc0xxxxxx09e1caa3e;
      expv[48] = 171'h00xxxx20180xxxxx0ef8717e7x603xxxxx3be1c5f9e;
      expv[49] = 171'h000xxxx0580xxxxx1f2651703x603xxxxx7c9945c06;
      expv[50] = 171'h000xxxx00c0xxxxx196fcb5a3x301xxxxx65bf2d68c;
      expv[51] = 171'h000xxxx80c0xxxxx0cb7e5ad3x301xxxxx32df96b4c;
      expv[52] = 171'h000xxxx44c0xxxxx065bf2d68x301xxxxx196fcb5a2;
      expv[53] = 171'h000xxxx24c0xxxxx0be918414x301xxxxx2fa461052;
      expv[54] = 171'hx000xxxx4603xxxxxba91841xx180xxxxxxea461052;
      expv[55] = 171'hx000xxxxc301xxxx26ea4e73xx0c0xxxxx9ba939ce2;
      expv[56] = 171'hx000xxxx4301xxxx0faefd61xx0c0xxxxx3ebbf5852;
      expv[57] = 171'hxx00xxxx4180xxxx19683aacbx0603xxxx65a0eab26;
      expv[58] = 171'hxx000xxxx180xxxx2c4b23b23x0603xxxxb12c8ec86;
      expv[59] = 171'hxx000xxxx0c0xxxxx62591d9x08301xxxxx89647648;
      expv[60] = 171'hxx000xxxx0c0xxxxx5e591d9x08301xxxxx79647648;
      expv[61] = 171'hxx000xxxx0c0xxxx05a591d9x08301xxxx169647648;
      expv[62] = 171'hxxx00xxxx0c0xxxx056591d9x08301xxxx159647640;
      expv[63] = 171'hxxx000xxx0c0xxxx1310c0dax08301xxxx4c43036b0;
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
