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
    stim[0] = 101'h1476752115ccf8334cde6744ff;
    stim[1] = 101'h13dab5f05045d76df87b26d151;
    stim[2] = 101'h0b4e1a1f7e79e9fb73ec5ee10c;
    stim[3] = 101'h0c596ea50ba23137e2aec3df74;
    stim[4] = 101'h0dcab0825bfc95c96f71aae87e;
    stim[5] = 101'h04aaf9e285b8e9ff11d9f63c9f;
    stim[6] = 101'h0cdee72bf3e7357ed6d1779900;
    stim[7] = 101'h0d0ab9c2707e20db18108d2a48;
    stim[8] = 101'h0f79fe58ed8aa91d1128879d1c;
    stim[9] = 101'h04499411b194492314ffafe312;
    stim[10] = 101'h0e99ae23bb84f8514ba26cf7b3;
    stim[11] = 101'h052ba8d70cd225954368b2ebc8;
    stim[12] = 101'h0c59e5ccd488d1eb432f1e3234;
    stim[13] = 101'h0487aa1d11d17165d20252d615;
    stim[14] = 101'h0b9307c8d22bea1c15a3727b8d;
    stim[15] = 101'h0f3ec0153cdc638573d0886d5e;
    stim[16] = 101'h02a910e3ebcd37d05532367b59;
    stim[17] = 101'h0ca4a6672949cd64307dcdb364;
    stim[18] = 101'h0cbe5429502be0108b20d8e88e;
    stim[19] = 101'h1676c4f2785eeb7446aa72ae4d;
    stim[20] = 101'h00d01b03cf665e6bc0dc6f2694;
    stim[21] = 101'h0749e30d5ea5c0d3ba5fe5c1ce;
    stim[22] = 101'h06c91ac891ad023032a79b1d24;
    stim[23] = 101'h0b8ba671c6e586da3d0d24516e;
    stim[24] = 101'h039d55386f9358ee5b6f322e26;
    stim[25] = 101'h006ff332d02df570c9659ac5cc;
    stim[26] = 101'h0942162dea57a0d5e65a465bba;
    stim[27] = 101'h02915965bffd6aea2b0130129b;
    stim[28] = 101'h0c64b107d49d9bbbdedcb4a6c3;
    stim[29] = 101'h0a0ab7227ee54ef3f9cc4dde32;
    stim[30] = 101'h072deda35e9c3881d827bd9dd1;
    stim[31] = 101'h0fc66c77e754bf6caee97b794f;
    stim[32] = 101'h048f943e920e6b39530a578a0a;
    stim[33] = 101'h06c154b8e285ddb864e0742367;
    stim[34] = 101'h03d10553c22e74341a78123ad8;
    stim[35] = 101'h0b417ad1f511d9a6878cd383b3;
    stim[36] = 101'h0cfa255d6a11ecdbb2dfae966c;
    stim[37] = 101'h0e614c0f3c6d1d3bfccdf777dd;
    stim[38] = 101'h0b0bc6de959027e24c6300660e;
    stim[39] = 101'h07506aec315e6ad8be70d4a766;
    stim[40] = 101'h071ca5746277f27675e721a029;
    stim[41] = 101'h079a4c5ecc8f77d92a0c57f2c8;
    stim[42] = 101'h09929d4127779202671799748e;
    stim[43] = 101'h0eab2e808491de35847cec7309;
    stim[44] = 101'h05f5eec85db4ee1eeb01bd4915;
    stim[45] = 101'h0df62af58f337c918c807eb303;
    stim[46] = 101'h1aa900440cc45a98b5f02ce843;
    stim[47] = 101'h08d900c41c4c94edcf424acaf5;
    stim[48] = 101'h013449167e65ae2a660d99261d;
    stim[49] = 101'h00d6ad4975ca9f89f9256a656d;
    stim[50] = 101'h028d057a869f35cb8a562606f9;
    stim[51] = 101'h084e29551c7d39e2952c150915;
    stim[52] = 101'h0552c86133b42c5468e2769b14;
    stim[53] = 101'h09915c039698dae2be9914f1c7;
    stim[54] = 101'h08da80939504625f2fce9aadf7;
    stim[55] = 101'h0dae8c105dc97e8620ab0045b6;
    stim[56] = 101'h0a32cbcb069b2c1204409bb13b;
    stim[57] = 101'h0dcdaef98040ac0410bee6b7af;
    stim[58] = 101'h0b6e3b5f35c283dd6b9021c041;
    stim[59] = 101'h068e75a485717d54fbd9248d4e;
    stim[60] = 101'h059509422eab582db9026e14fd;
    stim[61] = 101'h0373e9f9a26c3b182515ecd361;
    stim[62] = 101'h041c3b0b5e04f9760c73d1148d;
    stim[63] = 101'h0fa4e5c4b13a870d3e0e5e02d9;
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
      expv[1] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx4;
      expv[2] = 171'h00000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx4;
      expv[3] = 171'h00000000xxxxxxxx279e9fb7xxxxxxxxxx9e7a7edc8;
      expv[4] = 171'h00000000xxxxxxxx3a23137e0xxxxxxxxxe88c4df88;
      expv[5] = 171'h000000000xxxxxxx3fc95c96c6xxxxxxxxff25725b8;
      expv[6] = 171'h000000000xxxxxxxxfe4ae4b7cxxxxxxxxxf92b92d6;
      expv[7] = 171'h400000000xxxxxxx3e7357ed7cxxxxxxxxf9cd5fb56;
      expv[8] = 171'h200000000xxxxxxx1f39abf6bcxxxxxxxx7ce6afda6;
      expv[9] = 171'h100000004xxxxxxx2f9cd5fb44xxxxxxxxbe7357ed8;
      expv[10] = 171'h080000004xxxxxxx3f5cd5fb44xxxxxxxxfd7357ed8;
      expv[11] = 171'h040000004xxxxxxx384f851484xxxxxxxxe13e14528;
      expv[12] = 171'h020000004xxxxxxx0d2259540exxxxxxxx348965502;
      expv[13] = 171'h020000002xxxxxxx088d1eb43c8xxxxxxx22347ad06;
      expv[14] = 171'h020000001xxxxxxx1d17165d3c4xxxxxxx745c59746;
      expv[15] = 171'h0200000008xxxxxx2e8b8b2ebc2xxxxxxxba2e2cba6;
      expv[16] = 171'h0200000004xxxxxx0dc63857061xxxxxxx3718e15c0;
      expv[17] = 171'h4100000004xxxxxxx6e31c2b861xxxxxxxxb8c70ae0;
      expv[18] = 171'h2080000004xxxxxxx3718e15c61xxxxxxxxdc638570;
      expv[19] = 171'h1040000004xxxxxx02be0108861xxxxxxx0af804220;
      expv[20] = 171'h0000000044xxxxxx05eeb744461xxxxxxx17badd110;
      expv[21] = 171'h0000000004xxxxxx05eeb7447e1xxxxxxx17badd11c;
      expv[22] = 171'h0000000004xxxxxx2a5c0d3bbe1xxxxxxxa97034eec;
      expv[23] = 171'h0000000022xxxxxx1ad023033a88xxxxxx6b408c0cc;
      expv[24] = 171'h0000000031xxxxxxxd681181a2c4xxxxxxx5a046068;
      expv[25] = 171'h4000000071xxxxxx39358ee5b8c4xxxxxxe4d63b964;
      expv[26] = 171'h40000000588xxxxx1c9ac772f862xxxxxx726b1dcb4;
      expv[27] = 171'h400000006c4xxxxx257a0d5e78b1xxxxxx95e835794;
      expv[28] = 171'h40000000x62xxxxx3fd6aea2bax88xxxxxff5aba8a4;
      expv[29] = 171'h20000000x62xxxxx09d9bbbdfax88xxxxx2766eef74;
      expv[30] = 171'h10000000x62xxxxxx4ecdddef8x88xxxxxx3b3777bc;
      expv[31] = 171'h10000000xb1xxxxxx2766eef7axc4xxxxxx9d9bbbd6;
      expv[32] = 171'h100000003x88xxxx354bf6cacax62xxxxxd52fdb2b0;
      expv[33] = 171'hx80000007x88xxxx20e6b3950ax62xxxxx839ace540;
      expv[34] = 171'hx40000007x88xxxxx0a6b3950ax62xxxxxx29ace540;
      expv[35] = 171'hx20000007x88xxxx22e743418ax62xxxxx8b9d0d060;
      expv[36] = 171'hxx0000007x88xxxx111d9a684ax62xxxxx447669a1a;
      expv[37] = 171'hxx8000007x88xxxx211ecdbb0ax62xxxxx847b36eca;
      expv[38] = 171'hxx4000007x88xxxxx0decdbb0ax62xxxxxx37b36ec0;
      expv[39] = 171'hxx4000001xc4xxxxx86f66dd88xb1xxxxxx1bd9b76a;
      expv[40] = 171'h0x2000001xc4xxxx15e6ad8bc8xb1xxxxx579ab62fa;
      expv[41] = 171'h0xx000005xc4xxxx05a6ad8bc8xb1xxxxx169ab62fa;
      expv[42] = 171'h4xx800005xc4xxxx08f77d9288xb1xxxxx23ddf64a0;
      expv[43] = 171'hxxx400005xc4xxxx377920267axb1xxxxxdde480994;
      expv[44] = 171'hxxx40000xx62xxxxxbbc901308xx88xxxxxef2404ca;
      expv[45] = 171'hxxx40000xxb1xxxx1b4ee1ee88xxc4xxxx6d3b87baa;
      expv[46] = 171'hxxx40000xxx88xxx2da770f74axx62xxxxb69dc3dda;
      expv[47] = 171'h00000000xxxc4xxx2da770f748xxb1xxxxb69dc3dd0;
      expv[48] = 171'h00000000xxxc4xxx04c94edcc8xxb1xxxx13253b732;
      expv[49] = 171'h00000000xxx62xxx265ae2a67cxxx88xxx996b8a994;
      expv[50] = 171'h000000000xxb1xxx132d71533exxxc4xxx4cb5c54c4;
      expv[51] = 171'h000000002xxx88xx29f35cb8b8xxx62xxxa7cd72e24;
      expv[52] = 171'h400000006xxx88xx14f9ae5c7axxx62xxx53e6b9714;
      expv[53] = 171'h400000007xxxc4xxxa7cd72e3acxxb1xxxx9f35cb84;
      expv[54] = 171'h400000001xxx62xx298dae2bd26xxx88xxa636b8af0;
      expv[55] = 171'hx00000005xxx62xx104625f2f26xxx88xx411897cb2;
      expv[56] = 171'hx00000005xxx62xxx00625f2d06xxx88xxx01897cb0;
      expv[57] = 171'hx00000002cxxb1xxx00625f2fabxxxc4xxx01897cbe;
      expv[58] = 171'hx000000016xxx88xx00625f2fa5xxx62xxx01897cbe;
      expv[59] = 171'hx00000000bxxxc4x1c283dd6ba2cxxb1xx70a0f75ac;
      expv[60] = 171'hx800000045xxx62x1717d54fb816xxx88x5c5f553e6;
      expv[61] = 171'hxx00000045xxx62x0b8beaa7f816xxx88x2e2faa9f4;
      expv[62] = 171'hxx00000042cxxb1x0b8beaa7fx0bxxxc4x2e2faa9f4;
      expv[63] = 171'hxx000000416xxx880b8beaa7fx05xxx62x2e2faa9fc;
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
