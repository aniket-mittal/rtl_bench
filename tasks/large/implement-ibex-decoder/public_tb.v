// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 68;
  localparam OW = 269;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_decoder dut (
    .clk_i(clk),
    .rst_ni(in_vec[67:67]),
    .branch_taken_i(in_vec[66:66]),
    .instr_first_cycle_i(in_vec[65:65]),
    .instr_rdata_i(in_vec[64:33]),
    .instr_rdata_alu_i(in_vec[32:1]),
    .illegal_c_insn_i(in_vec[0:0]),
    .illegal_insn_o(out_vec[268:268]),
    .ebrk_insn_o(out_vec[267:267]),
    .mret_insn_o(out_vec[266:266]),
    .dret_insn_o(out_vec[265:265]),
    .ecall_insn_o(out_vec[264:264]),
    .wfi_insn_o(out_vec[263:263]),
    .jump_set_o(out_vec[262:262]),
    .icache_inval_o(out_vec[261:261]),
    .imm_a_mux_sel_o(out_vec[260:260]),
    .imm_b_mux_sel_o(out_vec[259:257]),
    .bt_a_mux_sel_o(out_vec[256:255]),
    .bt_b_mux_sel_o(out_vec[254:252]),
    .imm_i_type_o(out_vec[251:220]),
    .imm_s_type_o(out_vec[219:188]),
    .imm_b_type_o(out_vec[187:156]),
    .imm_u_type_o(out_vec[155:124]),
    .imm_j_type_o(out_vec[123:92]),
    .zimm_rs1_type_o(out_vec[91:60]),
    .rf_wdata_sel_o(out_vec[59:59]),
    .rf_we_o(out_vec[58:58]),
    .rf_raddr_a_o(out_vec[57:53]),
    .rf_raddr_b_o(out_vec[52:48]),
    .rf_waddr_o(out_vec[47:43]),
    .rf_ren_a_o(out_vec[42:42]),
    .rf_ren_b_o(out_vec[41:41]),
    .alu_operator_o(out_vec[40:34]),
    .alu_op_a_mux_sel_o(out_vec[33:32]),
    .alu_op_b_mux_sel_o(out_vec[31:31]),
    .alu_multicycle_o(out_vec[30:30]),
    .mult_en_o(out_vec[29:29]),
    .div_en_o(out_vec[28:28]),
    .mult_sel_o(out_vec[27:27]),
    .div_sel_o(out_vec[26:26]),
    .multdiv_operator_o(out_vec[25:24]),
    .multdiv_signed_mode_o(out_vec[23:22]),
    .csr_access_o(out_vec[21:21]),
    .csr_op_o(out_vec[20:19]),
    .csr_addr_o(out_vec[18:7]),
    .data_req_o(out_vec[6:6]),
    .data_we_o(out_vec[5:5]),
    .data_type_o(out_vec[4:3]),
    .data_sign_extension_o(out_vec[2:2]),
    .jump_in_dec_o(out_vec[1:1]),
    .branch_in_dec_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 68'h357f59be530d3bd59;
    stim[1] = 68'h261dffa748fbd078e;
    stim[2] = 68'ha657bd109a65f8ffc;
    stim[3] = 68'hde93f1786afa6ef3f;
    stim[4] = 68'hebca7639a04964d23;
    stim[5] = 68'h913c6d8413a3af83c;
    stim[6] = 68'hc62e4e1a7d102670c;
    stim[7] = 68'hb60b48a4c708ac7d0;
    stim[8] = 68'hf198fc039d36e41b4;
    stim[9] = 68'he1d8c72608e0fd31e;
    stim[10] = 68'hef6be87b0d1162a83;
    stim[11] = 68'hcccf2e071ff6371a0;
    stim[12] = 68'h02f02bd35aa6760d6;
    stim[13] = 68'hc48d885f793dec1eb;
    stim[14] = 68'h9c5862a422c24d5ef;
    stim[15] = 68'h9ccbc6c36c7082701;
    stim[16] = 68'h9058d900729bd8cf3;
    stim[17] = 68'hb61d03f8d4875e666;
    stim[18] = 68'heac2519c98b64d1f1;
    stim[19] = 68'ha6efe3bc8e39fd55a;
    stim[20] = 68'hd53df013f84076ad2;
    stim[21] = 68'hd312f5dcd7ad2738a;
    stim[22] = 68'hdbdab4e241c603f99;
    stim[23] = 68'hb828838e3be80c64e;
    stim[24] = 68'h81e6c21aa69c85079;
    stim[25] = 68'hbe4eb1cd7e9d026da;
    stim[26] = 68'hfaa7c40590345a28b;
    stim[27] = 68'hfabe36d1f98aeef7f;
    stim[28] = 68'hf4a13bedfc9e68e8b;
    stim[29] = 68'hff946bdcac94c5259;
    stim[30] = 68'haf45e70745d46eca7;
    stim[31] = 68'h8b6ad1b1c29131a57;
    stim[32] = 68'hfb2b8de9dc2fe905d;
    stim[33] = 68'h91d4df18730bc7567;
    stim[34] = 68'hb2836602d37fe7eae;
    stim[35] = 68'hfe0aa817d5dc24e0e;
    stim[36] = 68'hf55e704ddda2c5b56;
    stim[37] = 68'hcce07dffb228dbe06;
    stim[38] = 68'h98d6719abedc35ff7;
    stim[39] = 68'h84fd4bad9df724498;
    stim[40] = 68'hf26c97c8cec0d075c;
    stim[41] = 68'he9c8acb31b8443dae;
    stim[42] = 68'h830d15f18d0e7cf62;
    stim[43] = 68'hd90ffb66d03a59ea3;
    stim[44] = 68'h3b995646c5ef975cf;
    stim[45] = 68'hbb621ab36bf7864a8;
    stim[46] = 68'hb22fa109893700636;
    stim[47] = 68'hcc5d4ae576fcc7857;
    stim[48] = 68'h9130574abc592f267;
    stim[49] = 68'h8d9c05e32ab1983d4;
    stim[50] = 68'had2b9b207e6e0795f;
    stim[51] = 68'hc1914b2c667d36069;
    stim[52] = 68'hbd2429d56ee29f81d;
    stim[53] = 68'hf148b3b7fdc4b9791;
    stim[54] = 68'h9e6d563046b87f17c;
    stim[55] = 68'h969a31f9f7336a6cf;
    stim[56] = 68'hd63d17d8bafb5a3ff;
    stim[57] = 68'hc7c205c9d01e43127;
    stim[58] = 68'h930b9fc416e97a191;
    stim[59] = 68'hb07992282b46a24b1;
    stim[60] = 68'hd7fb6f48d3fa1fe21;
    stim[61] = 68'h8bc7a5d23d3d9a97c;
    stim[62] = 68'hbee1026890b1b9d9c;
    stim[63] = 68'hc709b1e5fc71ca1e9;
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
      expv[0] = 269'h10110fffffabffffffabbfffffabaabfac000fffacabe000000152bfd8b380055f80;
      expv[1] = 269'h101100000030e0000031a0000031a30eff000000ff30e0000001f3eed0b380018700;
      expv[2] = 269'h101100000032b0000033100000b3032bde000000deb2a0000001b36b88b380019580;
      expv[3] = 269'h10110ffffff49ffffff57ffffff56f49f8000ffff8f480000001f3e9b8b38007a480;
      expv[4] = 269'h10110000005e5000005e300000de25e53b0000003bde4000000070e518b38002f280;
      expv[5] = 269'h10110fffff89efffff898fffff09889e36000fff3609e000000060dec0b380044f00;
      expv[6] = 269'h10110000003170000030100000b003172700000027b160000000409708b380018b80;
      expv[7] = 269'h10110fffffb05fffffb0afffff30ab05a4000fffa4b040000001428550b380058280;
      expv[8] = 269'h10110fffff8ccfffff8c0fffff0c08cc7e000fff7e0cc0000000f1ec00b380046600;
      expv[9] = 269'h10110000000ec000000f2000000f20ec63000000630ec0000000c18c90b380007600;
      expv[10] = 269'h10110000007b5000007a700000fa67b5f4000000f4fb40000001e3d538b38003da80;
      expv[11] = 269'h101100000066700000660000006606679700000097e660000001224700b380033380;
      expv[12] = 269'h10110000001780000017d0000097c178150000001517800000002058e8b38000bc00;
      expv[13] = 269'h10110000002460000024500000a44246c4000000c42460000001830628b380012300;
      expv[14] = 269'h10110fffffe2cfffffe2afffff62ae2c31000fff3162c000000060cc50b380071600;
      expv[15] = 269'h10110fffffe65fffffe6cfffff66ce65e3000fffe3e640000001c38560b380073280;
      expv[16] = 269'h10110fffff82cfffff830fffff03082c6c000fff6c02c0000000d1ac84b380041610;
      expv[17] = 269'h10110fffffb0efffffb1ffffffb1eb0e81000fff8130e0000001020ef8b000058700;
      expv[18] = 269'h10110000005610000057900000d785612800000028d60000000050a1c8b38002b080;
      expv[19] = 269'h10110000003770000037b00000b7a377f1000000f1b760000001e3d7d8b38001bb80;
      expv[20] = 269'h10110fffffa9efffffa81fffffa80a9ef8000ffff829e0000001f3fe08b380054f00;
      expv[21] = 269'h10110fffff989fffff99dfffff99c9897a000fff7a9880000000f1e9e8b38004c480;
      expv[22] = 269'h10110fffffdedfffffdeefffff5eeded5a000fff5adec0000000b16d70b38006f680;
      expv[23] = 269'h10110fffffc14fffffc18fffff418c1441000fff4141400000008114c0b380060a00;
      expv[24] = 269'h10110000000f3000000e1000008e00f361000000618f20000000c19308b380007980;
      expv[25] = 269'h10110ffffff27ffffff3cfffff73cf2758000fff58f260000000b167e0b380079380;
      expv[26] = 269'h10110fffffd53fffffd40fffff540d53e2000fffe2d520000001c39300b38006a980;
      expv[27] = 269'h10110fffffd5ffffffd4dfffffd4cd5f1b000fff1bd5e0000000307f68b38006af80;
      expv[28] = 269'h10110fffffa50fffffa5efffff25ea509d000fff9d25000000013270f0b380052800;
      expv[29] = 269'h10110ffffffcaffffffddffffffdcfca35000fff357ca000000060cae8b38007e500;
      expv[30] = 269'h10110000007a2000007b0000007b07a2f3000000f37a20000001e3c280b38003d100;
      expv[31] = 269'h10110000005b5000005bb00000dba5b56800000068db40000000d1b5d8b38002da80;
      expv[32] = 269'h10110fffffd95fffffd9efffff59ed95c6000fffc6d9400000018315f0b38006ca80;
      expv[33] = 269'h10110fffff8eafffff8f1fffff8f08ea6f000fff6f0ea0000000d1aa88b000047500;
      expv[34] = 269'h10110fffff941fffff940fffff140941b3000fffb3940000000162c100b38004a080;
      expv[35] = 269'h10110ffffff05ffffff01ffffff00f0554000fff54f040000000a14508b380078280;
      expv[36] = 269'h10110fffffaaffffffaa4fffff2a4aaf38000fff38aae000000070ef20b380055780;
      expv[37] = 269'h10110000006700000067f00000e7e6703e0000003e670000000070f0f80080033800;
      expv[38] = 269'h10110fffffc6bfffffc79fffffc78c6b38000fff38c6a000000070ebc8b380063580;
      expv[39] = 269'h101100000027e0000027a0000027a27ea5000000a527e0000001429ed0b380013f00;
      expv[40] = 269'h10110fffff936fffff93cfffff13c9364b000fff4b13600000009136e0b380049b00;
      expv[41] = 269'h10110000004e4000004eb00000cea4e456000000564e40000000a14458b380027200;
      expv[42] = 269'h10110000001860000019f0000099e1868a0000008a18600000011226f8b38000c300;
      expv[43] = 269'h10110fffffc87fffffc96fffff496c87fd000ffffdc860000001f3e7b0b380064380;
      expv[44] = 269'h101a0fffffdccfffffdc4fffff5c4dccab000fffab5cc000000152ac20028006e600;
      expv[45] = 269'h10110fffffdb1fffffdabfffffdaadb10d000fff0ddb00000000103158b38006d880;
      expv[46] = 269'h10110fffff917fffff910fffff110917d0000fffd09160000001a35780b380048b80;
      expv[47] = 269'h101100000062e0000062e0000062e62ea5000000a562e0000001428e70b380031700;
      expv[48] = 269'h10110fffff898fffff894fffff0948982b000fff2b098000000050b8a0b000044c00;
      expv[49] = 269'h10110000006ce000006de000006de6ce02000000026ce0000000000ef0b380036700;
      expv[50] = 269'h10110000006950000069200000692695cd000000cde940000001933594b380034a88;
      expv[51] = 269'h10110000000c8000000d2000000d20c8a5000000a50c80000001428896b380006400;
      expv[52] = 269'h10110fffffe92fffffe9dfffffe9ce9214000fff1469200000002052e8b380074900;
      expv[53] = 269'h10110fffff8a4fffff8bbfffff8ba8a459000fff590a40000000b164d8b380045200;
      expv[54] = 269'h10110ffffff36ffffff23ffffff22f36ab000fffab736000000152b618b380079b00;
      expv[55] = 269'h101a0fffffb4dfffffb5ffffffb5eb4d18000fff18b4c0000000306df8028005a680;
      expv[56] = 269'h10110fffffb1efffffb1dfffffb1cb1e8b000fff8b31e0000001123ee8b380058f00;
      expv[57] = 269'h10110000003e1000003fc000003fc3e10200000002be000000000001e0b08001f080;
      expv[58] = 269'h10110fffff985fffff99cfffff19c985cf000fffcf98400000019325e0b38004c280;
      expv[59] = 269'h10110fffff83cfffff822fffff02283cc9000fffc903c0000001933c10b380041e00;
      expv[60] = 269'h10110fffffbfdfffffbf4fffff3f4bfdb7000fffb7bfc000000162dda0b38005fe80;
      expv[61] = 269'h10110000005e3000005fd00000dfc5e3d2000000d2de20000001a343e8b38002f180;
      expv[62] = 269'h10110ffffff70ffffff66fffff766f7081000fff817700000001021030b38007b800;
      expv[63] = 269'h10110000003840000039e0000039e384d8000000d83840000001b364f0b38001c200;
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
