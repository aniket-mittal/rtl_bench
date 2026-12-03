// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 33;
  localparam OW = 132;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_decode dut (
    .clk(clk),
    .rst(in_vec[32:32]),
    .decode_insn_i(in_vec[31:0]),
    .decode_opc_alu_o(out_vec[131:128]),
    .decode_opc_alu_secondary_o(out_vec[127:124]),
    .decode_imm16_o(out_vec[123:108]),
    .decode_immediate_o(out_vec[107:76]),
    .decode_immediate_sel_o(out_vec[75:75]),
    .decode_immjbr_upper_o(out_vec[74:65]),
    .decode_rfd_adr_o(out_vec[64:60]),
    .decode_rfa_adr_o(out_vec[59:55]),
    .decode_rfb_adr_o(out_vec[54:50]),
    .decode_rf_wb_o(out_vec[49:49]),
    .decode_op_jbr_o(out_vec[48:48]),
    .decode_op_jr_o(out_vec[47:47]),
    .decode_op_jal_o(out_vec[46:46]),
    .decode_op_bf_o(out_vec[45:45]),
    .decode_op_bnf_o(out_vec[44:44]),
    .decode_op_brcond_o(out_vec[43:43]),
    .decode_op_branch_o(out_vec[42:42]),
    .decode_op_alu_o(out_vec[41:41]),
    .decode_op_lsu_load_o(out_vec[40:40]),
    .decode_op_lsu_store_o(out_vec[39:39]),
    .decode_op_lsu_atomic_o(out_vec[38:38]),
    .decode_lsu_length_o(out_vec[37:36]),
    .decode_lsu_zext_o(out_vec[35:35]),
    .decode_op_mfspr_o(out_vec[34:34]),
    .decode_op_mtspr_o(out_vec[33:33]),
    .decode_op_rfe_o(out_vec[32:32]),
    .decode_op_setflag_o(out_vec[31:31]),
    .decode_op_add_o(out_vec[30:30]),
    .decode_op_mul_o(out_vec[29:29]),
    .decode_op_mul_signed_o(out_vec[28:28]),
    .decode_op_mul_unsigned_o(out_vec[27:27]),
    .decode_op_div_o(out_vec[26:26]),
    .decode_op_div_signed_o(out_vec[25:25]),
    .decode_op_div_unsigned_o(out_vec[24:24]),
    .decode_op_shift_o(out_vec[23:23]),
    .decode_op_ffl1_o(out_vec[22:22]),
    .decode_op_movhi_o(out_vec[21:21]),
    .decode_op_ext_o(out_vec[20:20]),
    .decode_op_msync_o(out_vec[19:19]),
    .decode_op_fpu_o(out_vec[18:11]),
    .decode_adder_do_sub_o(out_vec[10:10]),
    .decode_adder_do_carry_o(out_vec[9:9]),
    .decode_except_illegal_o(out_vec[8:8]),
    .decode_except_syscall_o(out_vec[7:7]),
    .decode_except_trap_o(out_vec[6:6]),
    .decode_opc_insn_o(out_vec[5:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 33'h1d89d51a0;
    stim[1] = 33'h1c6f555f5;
    stim[2] = 33'h027008bfd;
    stim[3] = 33'h08cabac6f;
    stim[4] = 33'h0358032e2;
    stim[5] = 33'h0df05167b;
    stim[6] = 33'h095ad8f0f;
    stim[7] = 33'h161d67270;
    stim[8] = 33'h0dd49923d;
    stim[9] = 33'h076883e03;
    stim[10] = 33'h0545d6dd8;
    stim[11] = 33'h06276b8bf;
    stim[12] = 33'h0b01a26f2;
    stim[13] = 33'h05ea9f2d1;
    stim[14] = 33'h0851f38e2;
    stim[15] = 33'h091bb26e6;
    stim[16] = 33'h024c29370;
    stim[17] = 33'h017e7a4e1;
    stim[18] = 33'h0a48fb08c;
    stim[19] = 33'h037555c2c;
    stim[20] = 33'h0b258f396;
    stim[21] = 33'h02fa609b9;
    stim[22] = 33'h0867863cd;
    stim[23] = 33'h0ac36921f;
    stim[24] = 33'h0a61e9a8b;
    stim[25] = 33'h01ec0c132;
    stim[26] = 33'h0bd070a41;
    stim[27] = 33'h0d492cf59;
    stim[28] = 33'h07028d727;
    stim[29] = 33'h04bf9faf5;
    stim[30] = 33'h0281f6303;
    stim[31] = 33'h0280ca59f;
    stim[32] = 33'h0e5d3ab1a;
    stim[33] = 33'h083a35029;
    stim[34] = 33'h0a2b38e13;
    stim[35] = 33'h08da97045;
    stim[36] = 33'h015599bd1;
    stim[37] = 33'h0a054d299;
    stim[38] = 33'h0a0a76c9b;
    stim[39] = 33'h09f024166;
    stim[40] = 33'h085568a16;
    stim[41] = 33'h0a80d81c4;
    stim[42] = 33'h0055ca5bb;
    stim[43] = 33'h09191bf2a;
    stim[44] = 33'h04b6f758c;
    stim[45] = 33'h07baa81a0;
    stim[46] = 33'h0ef9e0664;
    stim[47] = 33'h0eb75275c;
    stim[48] = 33'h045cd268d;
    stim[49] = 33'h0ed21d98b;
    stim[50] = 33'h0255b2805;
    stim[51] = 33'h0ba5372cc;
    stim[52] = 33'h076365b42;
    stim[53] = 33'h0df1d205a;
    stim[54] = 33'h09095e005;
    stim[55] = 33'h0d0d2b8c7;
    stim[56] = 33'h056c0b7a5;
    stim[57] = 33'h0faa06b78;
    stim[58] = 33'h07c7f2069;
    stim[59] = 33'h001cec4f5;
    stim[60] = 33'h0c316e630;
    stim[61] = 33'h0735e9b95;
    stim[62] = 33'h049da7104;
    stim[63] = 33'h0845c6e63;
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
      expv[0] = 132'h0621a0000021a093a4ea8008000000036;
      expv[1] = 132'h5755f555f500005eb7aaa002800000131;
      expv[2] = 132'hd78bfd8bfd00006018044002900000009;
      expv[3] = 132'hf1ac6fffffac6f95655d6010800000023;
      expv[4] = 132'h2332e232e20000300c01800280000010d;
      expv[5] = 132'hb1c67bffffc67be0b8288009800000037;
      expv[6] = 132'hf48f0fffff8f0fb5ad6c6011800000025;
      expv[7] = 132'h017270727000003aceb38002000000118;
      expv[8] = 132'hd0523d0000523da92a4c8009800000037;
      expv[9] = 132'h303e033e030000511441c00280000011d;
      expv[10] = 132'h876dd86dd800000ba2eb4002800000115;
      expv[11] = 132'hf2b8bfb8bf00004ed3b5c002000000118;
      expv[12] = 132'h2326f2000026f28340d1200203000002c;
      expv[13] = 132'h13f2d1f2d1000055354f8002800000117;
      expv[14] = 132'h2338e2000038e2a3e8f9e012800000021;
      expv[15] = 132'h6326e6000026e6b76dd92010000000024;
      expv[16] = 132'h059370937000001846148002900000009;
      expv[17] = 132'h13a4e1a4e100007cff3d0002800000005;
      expv[18] = 132'h32b08c0000b08c91e47da022800000029;
      expv[19] = 132'hc05c2c5c2c00006abaaac00280000010d;
      expv[20] = 132'h66f396fffff396cb12c7a00203000002c;
      expv[21] = 132'h9609b909b9000074dd30400280000010b;
      expv[22] = 132'hd763cd000063cdcf13c32012800000021;
      expv[23] = 132'h50921fffff921f86c1b4a02280000002b;
      expv[24] = 132'h329a8b00009a8bc3d0f4e022800000029;
      expv[25] = 132'h24c132c13200005816060002800000107;
      expv[26] = 132'h180a4100000a41a0e838400288000042f;
      expv[27] = 132'h95275900002759924496400a800000035;
      expv[28] = 132'h74d727d7270000050146800200000011c;
      expv[29] = 132'h53faf5faf500007f29cfec42000000012;
      expv[30] = 132'h3463036303000003e0fb000200000010a;
      expv[31] = 132'hf6a59fa59f0000018065000200000010a;
      expv[32] = 132'haeab1aab1a00003a6e9d4002880000439;
      expv[33] = 132'h90502900005029f47d1aa012000000120;
      expv[34] = 132'h308e13ffff8e13d6759c6002040000228;
      expv[35] = 132'h51704500007045b52d4ba010800000023;
      expv[36] = 132'h179bd19bd100002b2accc002800000005;
      expv[37] = 132'h92d299ffffd2998a82a6a002040000228;
      expv[38] = 132'hb26c9b00006c9b94e53b6002040000228;
      expv[39] = 132'h65416600004166e058122002840000027;
      expv[40] = 132'h608a16ffff8a16aacab46012800000021;
      expv[41] = 132'h4781c4000081c481a06c202200000002a;
      expv[42] = 132'hb6a5bba5bb00002b89e53442800000001;
      expv[43] = 132'ha4bf2affffbf2ab22c8de010000000024;
      expv[44] = 132'hc6758c758c00006de97bac42000000012;
      expv[45] = 132'h0681a081a00000755d54000200000011e;
      expv[46] = 132'h4106640664000073dcf0200280000013b;
      expv[47] = 132'hc5275c275c00006ebba9200200000013a;
      expv[48] = 132'hd2268d268d000039ae690842800000011;
      expv[49] = 132'hb6d98bd98b000024290ee00280000013b;
      expv[50] = 132'h502805280500002b6ad94002900000009;
      expv[51] = 132'hc372cc000072ccca729ba00200080012e;
      expv[52] = 132'h255b425b42000046d1b2c00280000011d;
      expv[53] = 132'ha1c05affffc05ae3b8e90009800000037;
      expv[54] = 132'h50e005ffffe00592a4af2010000000024;
      expv[55] = 132'h73b8c7b8c700001a4695e002000000134;
      expv[56] = 132'h56b7a5b7a500005816058002800000115;
      expv[57] = 132'h856b786b780000541503600200000013e;
      expv[58] = 132'h912069206900000fe3f9000280000011f;
      expv[59] = 132'h53c4f5c4f5000039ce761042000000000;
      expv[60] = 132'h00c6300000c630e2d8b70002200000030;
      expv[61] = 132'h569b959b9500006bdaf4c00200000011c;
      expv[62] = 132'h447104710400003b49d3ac42000000012;
      expv[63] = 132'h316e6300006e638b82e36012800000021;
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
