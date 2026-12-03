// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 104;
  localparam OW = 201;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_top dut (
    .clk(clk),
    .i_rst(in_vec[103:103]),
    .i_timer_irq(in_vec[102:102]),
    .i_rf_ready(in_vec[101:101]),
    .i_rdata0(in_vec[100:100]),
    .i_rdata1(in_vec[99:99]),
    .i_ibus_rdt(in_vec[98:67]),
    .i_ibus_ack(in_vec[66:66]),
    .i_dbus_rdt(in_vec[65:34]),
    .i_dbus_ack(in_vec[33:33]),
    .i_ext_ready(in_vec[32:32]),
    .i_ext_rd(in_vec[31:0]),
    .o_rf_rreq(out_vec[200:200]),
    .o_rf_wreq(out_vec[199:199]),
    .o_wreg0(out_vec[198:193]),
    .o_wreg1(out_vec[192:187]),
    .o_wen0(out_vec[186:186]),
    .o_wen1(out_vec[185:185]),
    .o_wdata0(out_vec[184:184]),
    .o_wdata1(out_vec[183:183]),
    .o_rreg0(out_vec[182:177]),
    .o_rreg1(out_vec[176:171]),
    .o_ibus_adr(out_vec[170:139]),
    .o_ibus_cyc(out_vec[138:138]),
    .o_dbus_adr(out_vec[137:106]),
    .o_dbus_dat(out_vec[105:74]),
    .o_dbus_sel(out_vec[73:70]),
    .o_dbus_we(out_vec[69:69]),
    .o_dbus_cyc(out_vec[68:68]),
    .o_ext_funct3(out_vec[67:65]),
    .o_ext_rs1(out_vec[64:33]),
    .o_ext_rs2(out_vec[32:1]),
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
    stim[0] = 104'hda5a35041e6e7b16fca1bfb81a;
    stim[1] = 104'h8300a311e243b0205fd2d8afb5;
    stim[2] = 104'h688f8dd92dabd2a418400eb188;
    stim[3] = 104'h072a093a4642b47a9eb0838a8a;
    stim[4] = 104'h4ccdb275dc6aae6db1623f2eb2;
    stim[5] = 104'h31d8a137f50b55a95752a31e28;
    stim[6] = 104'h712de6d8d0582c0fde32ff98d4;
    stim[7] = 104'h447bdd36337e1195d6c75c5fc3;
    stim[8] = 104'h5110b4a474745ea054c43e2a4b;
    stim[9] = 104'h06074a49b2f71e45131bc7ce9f;
    stim[10] = 104'h564ef292434a7d45351f3f65c6;
    stim[11] = 104'h11bc208954961b32c08d1f73db;
    stim[12] = 104'h2312a8ca9ef07354f69392750f;
    stim[13] = 104'h09956112dc2565b05b539aa8f6;
    stim[14] = 104'h2385c6563ee509b1b0ae9aa204;
    stim[15] = 104'h055fc029a0cf88503748a54b8a;
    stim[16] = 104'h14f0d6a95972c320ff4d24ed65;
    stim[17] = 104'h3ef49e5409b80405a3891b3ce5;
    stim[18] = 104'h6198ee1ce146ab55800cf9150c;
    stim[19] = 104'h6ebd211dce4b5531deaa9719c1;
    stim[20] = 104'h09e3b69c0911df7ae82c858637;
    stim[21] = 104'h59a6908edd0bff3039696dbb52;
    stim[22] = 104'h4c35e3380ce80511c076464c1b;
    stim[23] = 104'h6dfe2e0b49b2746e275778c560;
    stim[24] = 104'h26b7f5607d7b51d46f96f1a251;
    stim[25] = 104'h562f5e7b3bf5c030b02e793674;
    stim[26] = 104'h0aa71ed2aacb1cce77046f76c8;
    stim[27] = 104'h577fcef2b21a2d41c6a7f4a0c7;
    stim[28] = 104'h2de1714309b9f5af4574ef7350;
    stim[29] = 104'h42f23c05193f5cf3512fcafd71;
    stim[30] = 104'h529d12e60e304e5ee47ec9f2e8;
    stim[31] = 104'h75f10fcc8ce20b4fa0d32a2fa4;
    stim[32] = 104'h1f6e3aa86727684dcd7cad33e7;
    stim[33] = 104'h2d23da7fce7527201c38c1b065;
    stim[34] = 104'h65f1df5ac90caf2a79ac8d1754;
    stim[35] = 104'h1828cce1a08bcb530814ae363d;
    stim[36] = 104'h709a645ff78f435b0a4a25b4e7;
    stim[37] = 104'h1b28a98e163d59b93af00c59f5;
    stim[38] = 104'h3a98a11c15a6b55664a2324a86;
    stim[39] = 104'h373522f9a982be5bcf032fa265;
    stim[40] = 104'h04a534d486c85c66c98dcac6db;
    stim[41] = 104'h3f9726a0f174d64ee2aaf08df0;
    stim[42] = 104'h4814b966ef6baf1372cc446b0e;
    stim[43] = 104'h6a9335864ff4a750c2a988bec6;
    stim[44] = 104'h13f1c5ee4ce483cd10010b5822;
    stim[45] = 104'h432a8ad3341c193581306f46e0;
    stim[46] = 104'h34e2ae990e523f4268a7e1db77;
    stim[47] = 104'h5953981726c2441a036cdce591;
    stim[48] = 104'h179b668aeaa071482a226d961e;
    stim[49] = 104'h3386a9b738a3223a7049aab02e;
    stim[50] = 104'h1dbce0b09defe8fc11480417fd;
    stim[51] = 104'h1cc60fc454e78567edda92bdcc;
    stim[52] = 104'h129eebf48bcf43dc485176ea14;
    stim[53] = 104'h2b270de768d321b73579203bf9;
    stim[54] = 104'h5078f0da99ad89a2515ae53f2f;
    stim[55] = 104'h68d8c74fc9052d4d234e7397e8;
    stim[56] = 104'h34e36995df31d19af4ab1730ba;
    stim[57] = 104'h592b1c62a10673731d4068c2c7;
    stim[58] = 104'h5d0a870b65f51363055d543d62;
    stim[59] = 104'h095a3f8f1929d629387caaaa86;
    stim[60] = 104'h365485ae741d7c67dc82fb0fb9;
    stim[61] = 104'h1c84950be59c685a2e72bf4ca7;
    stim[62] = 104'h77ad91070e3b950072ff16391a;
    stim[63] = 104'h3a4be73fa9b7febddf8bcf300b;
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
      expv[0] = 201'h1xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 201'h0830x1aa00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[2] = 201'h1030x1aa00000000xxxxxxxx243b0205fxxxxxxxxxx21d8102e;
      expv[3] = 201'h1ad0806f80000000xxxxxxxx243b0205fxxxxxxxxxx21d8102e;
      expv[4] = 201'h11d0x04a00000000xxxxxxxx242b47a9f85xxxxxxxx215a3d4e;
      expv[5] = 201'h1bb0d18d800000001xxxxxxx1215a3d4ca8xxxxxxxx90ad1ea6;
      expv[6] = 201'h09b0e910c00000005xxxxxxx10b55a957a4xxxxxxxx85aad4aa;
      expv[7] = 201'h09b0e090a00000005xxxxxxx0582c0fdfa4xxxxxxxx2c1607ee;
      expv[8] = 201'h11b0e850900000005xxxxxxx37e1195d7a4xxxxxxxxbf08caea;
      expv[9] = 201'h093081a0880000005xxxxxxx1bf08cae882xxxxxxxxdf846574;
      expv[10] = 201'h02908ac8080000006xxxxxxx2f71e451083xxxxxxxx7b8f2288;
      expv[11] = 201'h1350896c080000007xxxxxxx17b8f228883xxxxxxxxbdc79144;
      expv[12] = 201'h1850010c080000003xxxxxxx0bdc79144a3dxxxxxxx5ee3c8a2;
      expv[13] = 201'h1a50f150880000001dxxxxxx2f07354f482exxxxxxx7839aa7a;
      expv[14] = 201'h1090c305040000005dxxxxxx02565b05b84exxxxxxx12b2d82c;
      expv[15] = 201'h0ab08225820000005dxxxxxx012b2d82c88exxxxxxx09596c16;
      expv[16] = 201'h0ab08222820000006exxxxxx0cf885034897xxxxxxx67c4281a;
      expv[17] = 201'h0ab082210200000057xxxxxx172c320fc88bxxxxxxxb961907e;
      expv[18] = 201'h0ab08220820000004bxxxxxx1b80405a0885dxxxxxxdc0202d0;
      expv[19] = 201'h1ab0d2280200000025dxxxxx1b80405a0892exxxxxxdc0202d0;
      expv[20] = 201'h00f0c10d0100000072exxxxx24b5531dfx597xxxxxx25aa98ee;
      expv[21] = 201'h10f0c90d0080000072exxxxx325aa98efx597xxxxxx92d54c76;
      expv[22] = 201'h107170910040000072exxxxx392d54c7xx397xxxxxxc96aa63a;
      expv[23] = 201'h09d1x30580200000597xxxxx38ed54c77xccbxxxxxxc76aa63a;
      expv[24] = 201'h19d1x30a80100000597xxxxx1b2746e27xccbxxxxxxd93a3712;
      expv[25] = 201'h03118ba780080000597xxxxx17b51d46fx4cbxxxxxxbda8ea36;
      expv[26] = 201'h0b9183cb80040000597xxxxx17b51d46fx4cbxxxxxxbda8ea36;
      expv[27] = 201'h0bd18bed80020000597xxxxx2cb1cce77x4cbxxxxxx658e673a;
      expv[28] = 201'h03f183ee80010000597xxxxx21a2d41c7x4cbxxxxxx0d16a0e2;
      expv[29] = 201'h03f183ef000100006cbxxxxx30d16a0e38565dxxxxx868b5070;
      expv[30] = 201'h13f189ef80010000565dxxxx1868b507384b2exxxxxc345a838;
      expv[31] = 201'h1330x08d000100000b2exxxx1868b507x0a597xxxxxc345a838;
      expv[32] = 201'h1270c061000100002597xxxx1868b50738f2cbxxxxxc345a838;
      expv[33] = 201'h115001ce000080006597xxxx1868b507x0b2cbxxxxxc345a838;
      expv[34] = 201'h03f1e2d18000800012cbxxxx1868b507x28965dxxxxc345a838;
      expv[35] = 201'h03f1f9718000400012cbxxxx0828b507x28965dxxxx4145a838;
      expv[36] = 201'h1bf1e0b18000200012cbxxxx27e8b507x28965dxxxx3f45a838;
      expv[37] = 201'h1c7163308000100052cbxxxx38f435b0x20965dxxxxc7a1ad84;
      expv[38] = 201'h1071x1488000080052cbxxxx23d59b93b86965dxxxx1eacdc9c;
      expv[39] = 201'h08f0x908800008002965dxxx31eacdc9f854b2exxxx8f566e4e;
      expv[40] = 201'h10f0x10c0000080014b2exxx182be5bcf84a597xxxxc15f2de6;
      expv[41] = 201'h0ab0x9a5000008002a597xxx182be5bcx0352cbxxxxc15f2de6;
      expv[42] = 201'h1ab0x1a280000800352cbxxx174d64eex03a965dxxxba6b2770;
      expv[43] = 201'h1b30f9d0800008001a965dxx36baf137384d4b2exxxb5d789b8;
      expv[44] = 201'h1030x1a3000004005a965dxx3f4a750c386d4b2exxxfa53a860;
      expv[45] = 201'h1371x221800004000d4b2exx3f4a750c3866a597xxxfa53a860;
      expv[46] = 201'h1291404ax000020046a597xx3fa53a86xxa352cbxxxfd29d430;
      expv[47] = 201'h18d1x962x00001004352cbxx1fd29d43xxa1a965dxxfe94ea18;
      expv[48] = 201'h08b0c0c3x00000804352cbxx2c2441a0xx01a965dxx61220d00;
      expv[49] = 201'h00b0c0c9xx00004041a965dx2a071482xx00d4b2exx5038a414;
      expv[50] = 201'h10b0c0c4xx00002040d4b2ex2a071482xx006a597xx5038a414;
      expv[51] = 201'h1191xb0cxx000010406a597x2a071482xx20352cbxx5038a414;
      expv[52] = 201'h0230x066xx00000840352cbx39c71482bxe01a965dxce38a414;
      expv[53] = 201'h0230x023xxx0000440352cbx39c71482bxe01a965dxce38a414;
      expv[54] = 201'h0230x001xxx0000240352cbx39c71482bxe01a965dxce38a414;
      expv[55] = 201'h0a30x208xxx0000140352cbx39c71482bxe01a965dxce38a414;
      expv[56] = 201'h1230x30cxxx00001601a965d1052d4d238f00d4b2ex8296a690;
      expv[57] = 201'h00b0x343xxx00001300d4b2e08296a693a7806a597x414b5348;
      expv[58] = 201'h10b0x343xxx000013806a5972414b534ba7c0352cbx20a5a9a4;
      expv[59] = 201'h0050882axxx000013c0352cb2414b534bade01a965x20a5a9a4;
      expv[60] = 201'h10508205xxx000013e01a9652414b534badf00d4b2x20a5a9a4;
      expv[61] = 201'h19708024xxx000011f00d4b22414b534b86f806a59x20a5a9a4;
      expv[62] = 201'h1850e8b0xxx000012f806a5919c685a2fa57c0352cxce342d16;
      expv[63] = 201'h0831x88dxxx00000ef806a5923b950073a57c0352cx1dca8038;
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
