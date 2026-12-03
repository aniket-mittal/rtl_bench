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
    stim[0] = 101'h1c75a2c1fa92dece53764bfa3c;
    stim[1] = 101'h15fc51b66b9f25a979267bfea7;
    stim[2] = 101'h0f54e06e742ba312dc24d43b1c;
    stim[3] = 101'h05ea310bf1a9b657161bf9415e;
    stim[4] = 101'h0b2d199ddacccd448438548d22;
    stim[5] = 101'h084030c47e97561fb2f0071de8;
    stim[6] = 101'h0e8dff51e5a218957897cf4883;
    stim[7] = 101'h061b32dc88a506ebf3127af004;
    stim[8] = 101'h0ec54ebd0344b01888b7d77538;
    stim[9] = 101'h0a9cf3d25a0735d68237a83cae;
    stim[10] = 101'h0e881eda04e0d0792689af1c4b;
    stim[11] = 101'h02c057653e5bfdb72069808a2f;
    stim[12] = 101'h0d9a05ff09844d73011e5741de;
    stim[13] = 101'h0afdb7fabba31d0a9ca0b60cb6;
    stim[14] = 101'h0bf154ef2015d930be23235677;
    stim[15] = 101'h03afb695162a5492c0798b7e69;
    stim[16] = 101'h0d16252af21377c8aceabf829c;
    stim[17] = 101'h00aac060d1a49e046a5d337302;
    stim[18] = 101'h029e6c70a03638d3a629873ea0;
    stim[19] = 101'h05ed7d77784a595825b755aadf;
    stim[20] = 101'h0c0de6059567932725e5c09ffe;
    stim[21] = 101'h0e180d63d1f3fe3da3d5cffc94;
    stim[22] = 101'h0cc4f5d9ccc5d234b717a1d362;
    stim[23] = 101'h05b5dcb25129dea56c6d11194d;
    stim[24] = 101'h0d42c66f5f5fd2092174cbd0e7;
    stim[25] = 101'h0b8a886ee56a9790288f52bfdd;
    stim[26] = 101'h013cfe823399ae86a218913a68;
    stim[27] = 101'h028bfb2aef4f7c503f24af6c5c;
    stim[28] = 101'h0148b7e3b9d9d181bd08a54cc7;
    stim[29] = 101'h05aac0e046d4b7c0c3f91598bd;
    stim[30] = 101'h0c7e7d06caa592a5730d19326a;
    stim[31] = 101'h099b900b7bb1fdb477d1c8a2a2;
    stim[32] = 101'h0f3986a8522e979585c3980bf5;
    stim[33] = 101'h0ca408b59f4990cca7e852d55c;
    stim[34] = 101'h0f7ded59e0834407ff554ae0c3;
    stim[35] = 101'h0d70ecd2837c7a59eefd9ccff7;
    stim[36] = 101'h13adf2d86e4145c1a3be40bdc9;
    stim[37] = 101'h08f0090b1d8f77e68719ee5374;
    stim[38] = 101'h0b7ac0d8f13a1f55b095eed7cd;
    stim[39] = 101'h0adfb23d9f1efcbec466916fab;
    stim[40] = 101'h02a922168c9bc7d2d823cbc45d;
    stim[41] = 101'h03c1f10eb5131cf54280f4e42e;
    stim[42] = 101'h0c06a104606b5afc0684ca54df;
    stim[43] = 101'h01245e63004d9dca148529b33c;
    stim[44] = 101'h0915d8905757ad27a298276fe1;
    stim[45] = 101'h0e7c011fb365eed952605dd2dc;
    stim[46] = 101'h0041ec2b5119ad11927ce48e73;
    stim[47] = 101'h08e1a1f2967738e2d862e8d090;
    stim[48] = 101'h0f01f3cae6a38c00069d16533f;
    stim[49] = 101'h0d290d2f047e22a501301bc126;
    stim[50] = 101'h0cb405cc6c03f1320a43c56a81;
    stim[51] = 101'h05b928886040af213f30b9c648;
    stim[52] = 101'h076ba3e8b985be2ea582b0cc92;
    stim[53] = 101'h04124d2887de4aa9d7bcb06698;
    stim[54] = 101'h014e761fad620eb1c5930ad4f0;
    stim[55] = 101'h0dee421d60062f933ffbaa218e;
    stim[56] = 101'h03fb8de60ed5de5cea63aa324d;
    stim[57] = 101'h02e506908d6687db3431cbceb9;
    stim[58] = 101'h0f818c318f5d4f27b951bdba04;
    stim[59] = 101'h0f8c285e59016d8df81a19cdd5;
    stim[60] = 101'h019a8e1ac62ffda348be3e1aab;
    stim[61] = 101'h0563f819c5e59118da4ec9231e;
    stim[62] = 101'h0b0a136b448388f74a3b43a4a7;
    stim[63] = 101'h0395d33998b8d8ac83950bec37;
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
      expv[1] = 171'h00000000xxxxxxxx292dece5xxxxxxxxxxa4b7b394x;
      expv[2] = 171'h00000000xxxxxxxx292dece5xxxxxxxxxxa4b7b394x;
      expv[3] = 171'h00000000xxxxxxxx292dece5xxxxxxxxxxa4b7b3940;
      expv[4] = 171'h00000000xxxxxxxx1a9b6571xxxxxxxxxx6a6d95c50;
      expv[5] = 171'h00000000xxxxxxxx2d4db2b88xxxxxxxxxb536cae20;
      expv[6] = 171'h000000000xxxxxxx297561fb0cxxxxxxxxa5d587ec2;
      expv[7] = 171'h00000000xxxxxxxx14bab0fdbxxxxxxxxx52eac3f6c;
      expv[8] = 171'h40000000xxxxxxxx0a506ebf3xxxxxxxxx2941bafcc;
      expv[9] = 171'h20000000xxxxxxxxx528375fbxxxxxxxxxx4a0dd7ec;
      expv[10] = 171'h10000000xxxxxxxx20735d683xxxxxxxxx81cd75a0c;
      expv[11] = 171'h08000000xxxxxxxx0e0d0792xxxxxxxxxx38341e49a;
      expv[12] = 171'h08000000xxxxxxxx070683c93xxxxxxxxx1c1a0f24c;
      expv[13] = 171'h080000000xxxxxxx070683c93xxxxxxxxx1c1a0f24c;
      expv[14] = 171'h080000000xxxxxxx070683c93xxxxxxxxx1c1a0f24c;
      expv[15] = 171'h08000000xxxxxxxx015d930bfxxxxxxxxx05764c2fc;
      expv[16] = 171'h08000000xxxxxxxx015d930bxxxxxxxxxx05764c2fa;
      expv[17] = 171'h44000000xxxxxxxx00aec985xxxxxxxxxx02bb2617a;
      expv[18] = 171'h22000000xxxxxxxx1a49e046xxxxxxxxxx6927811aa;
      expv[19] = 171'h11000000xxxxxxxx03638d3axxxxxxxxxx0d8e34e9a;
      expv[20] = 171'h08800000xxxxxxxxx1b1c69dxxxxxxxxxxx6c71a74a;
      expv[21] = 171'h04400000xxxxxxxxx0d8e34exxxxxxxxxxx3638d3a8;
      expv[22] = 171'h02200000xxxxxxxx1f3fe3daxxxxxxxxxx7cff8f688;
      expv[23] = 171'h011000004xxxxxxx0c5d234b7xxxxxxxxx31748d2d6;
      expv[24] = 171'h008800004xxxxxxx0c5d234b7xxxxxxxxx31748d2d6;
      expv[25] = 171'h004400004xxxxxxx0c5d234bxxxxxxxxxx31748d2d8;
      expv[26] = 171'h002200004xxxxxxx0c5d234bxxxxxxxxxx31748d2d0;
      expv[27] = 171'h001100004xxxxxxx399ae86axxxxxxxxxxe66ba1a80;
      expv[28] = 171'hx00880004xxxxxxx34f7c503fxxxxxxxxxd3df140fc;
      expv[29] = 171'hx00440004xxxxxxx3a7be281fxxxxxxxxxe9ef8a07c;
      expv[30] = 171'hx00220004xxxxxxx2d4b7c0cxxxxxxxxxxb52df0302;
      expv[31] = 171'hx0022000xxxxxxxx2a592a57xxxxxxxxxxa964a95c2;
      expv[32] = 171'hx0022000xxxxxxxx3b1fdb47xxxxxxxxxxec7f6d1d2;
      expv[33] = 171'hx0022000xxxxxxxx3b1fdb47xxxxxxxxxxec7f6d1d2;
      expv[34] = 171'hx0022000xxxxxxxx34990ccaxxxxxxxxxxd26433292;
      expv[35] = 171'hx0022000xxxxxxxx0834407fxxxxxxxxxx20d101ff2;
      expv[36] = 171'hx0022000xxxxxxxx37c7a59exxxxxxxxxxdf1e967b2;
      expv[37] = 171'h00000000xxxxxxxx24145c1axxxxxxxxxx90517068a;
      expv[38] = 171'h00000000xxxxxxxx18f77e687xxxxxxxxx63ddf9a14;
      expv[39] = 171'h00000000xxxxxxxxxc7bbf343xxxxxxxxxx1eefcd04;
      expv[40] = 171'h000000002xxxxxxxx63ddf9a12xxxxxxxxx8f77e688;
      expv[41] = 171'h400000006xxxxxxxx5fddf9a10xxxxxxxxx7f77e688;
      expv[42] = 171'h200000006xxxxxxx1131cf5438xxxxxxxx44c73d504;
      expv[43] = 171'h100000006xxxxxxx06b5afc078xxxxxxxx1ad6bf014;
      expv[44] = 171'h080000006xxxxxxx235ad7e038xxxxxxxx8d6b5f804;
      expv[45] = 171'h040000006xxxxxxx357ad27a30xxxxxxxxd5eb49e82;
      expv[46] = 171'h04000000xxxxxxxx365eed9530xxxxxxxxd97bb6542;
      expv[47] = 171'h04000000xxxxxxxx119ad11930xxxxxxxx466b44642;
      expv[48] = 171'h04000000xxxxxxxx119ad11938xxxxxxxx466b44646;
      expv[49] = 171'h02000000xxxxxxxx2a38c00078xxxxxxxxa8e30001e;
      expv[50] = 171'h01000000xxxxxxxx2a38c0007axxxxxxxxa8e300014;
      expv[51] = 171'h01000000xxxxxxxx003f1320b8xxxxxxxx00fc4c826;
      expv[52] = 171'hx0800000xxxxxxxx040af213f8xxxxxxxx102bc84f6;
      expv[53] = 171'hx0400000xxxxxxxx02057909f8xxxxxxxx0815e4276;
      expv[54] = 171'hx0200000xxxxxxxx3de4aa9d78xxxxxxxxf792aa754;
      expv[55] = 171'h0x100000xxxxxxxx1ef2554e92xxxxxxxx7bc9553a8;
      expv[56] = 171'h0x0800005xxxxxxx0062f933xxxxxxxxxx018be4cf8;
      expv[57] = 171'hxx0400004xxxxxxx2d5de5cebxxxxxxxxxb577973a6;
      expv[58] = 171'hxx0200004xxxxxxx2d5de5cexx1xxxxxxxb577973aa;
      expv[59] = 171'hx0x100004xxxxxxx1d1de5cexx0xxxxxxx7477973a0;
      expv[60] = 171'hxxx080004xxxxxxxxcdde5cexx0xxxxxxxx377973a0;
      expv[61] = 171'hxxx040004xxxxxxxxc9de5cexx0xxxxxxxx277973a8;
      expv[62] = 171'h1xx020004xxxxxxx1e59118dxx0xxxxxxx796446360;
      expv[63] = 171'h0x0x10004xxxxxxx08388f74bx0xxxxxxx20e23dd2c;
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
