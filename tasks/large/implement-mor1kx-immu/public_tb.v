// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 151;
  localparam OW = 104;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_immu dut (
    .clk(clk),
    .rst(in_vec[150:150]),
    .enable_i(in_vec[149:149]),
    .virt_addr_i(in_vec[148:117]),
    .virt_addr_match_i(in_vec[116:85]),
    .supervisor_mode_i(in_vec[84:84]),
    .tlb_reload_ack_i(in_vec[83:83]),
    .tlb_reload_data_i(in_vec[82:51]),
    .tlb_reload_pagefault_clear_i(in_vec[50:50]),
    .spr_bus_addr_i(in_vec[49:34]),
    .spr_bus_we_i(in_vec[33:33]),
    .spr_bus_stb_i(in_vec[32:32]),
    .spr_bus_dat_i(in_vec[31:0]),
    .busy_o(out_vec[103:103]),
    .phys_addr_o(out_vec[102:71]),
    .cache_inhibit_o(out_vec[70:70]),
    .tlb_miss_o(out_vec[69:69]),
    .pagefault_o(out_vec[68:68]),
    .tlb_reload_req_o(out_vec[67:67]),
    .tlb_reload_addr_o(out_vec[66:35]),
    .tlb_reload_pagefault_o(out_vec[34:34]),
    .tlb_reload_busy_o(out_vec[33:33]),
    .spr_bus_dat_o(out_vec[32:1]),
    .spr_bus_ack_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 151'h40b26d6f0337a55de0ed84505a28ba724baf65;
    stim[1] = 151'h56155ce258baac3374a74ed71276a44e585339;
    stim[2] = 151'h0cda33b1c0562a3da4fd164bd7ab070b4061b9;
    stim[3] = 151'h304203fa3295d150b74f339875691c27ef6ab8;
    stim[4] = 151'h17388cd64163988ee9234e39e24dcb07063716;
    stim[5] = 151'h0c7fa8115dfb533eed7d1c9a6a700a9f932c0e;
    stim[6] = 151'h0cd8710b39e88b3b137f3378f87c7b090a348c;
    stim[7] = 151'h3c94f463a5988a2e971588a168116c33f9a0db;
    stim[8] = 151'h2fe7c2abaa09af6d246d932c89b9dd57abeacf;
    stim[9] = 151'h28e33aa3bbb05129da632a68efec4bb7c39fdc;
    stim[10] = 151'h03b5ca19ec2bd3fde134c4bec00ce18f0ca251;
    stim[11] = 151'h3639f05e09a3af8141fe51c3b0621a1c5bd968;
    stim[12] = 151'h1ab7f33041def43c6cdc61f734b5469546284b;
    stim[13] = 151'h02b34d2df7a9201f10194d8e4f2699785ed2d6;
    stim[14] = 151'h266217663d79aa1bf6bfcb7e3d5364295ef70e;
    stim[15] = 151'h2768c95ac234df510ef1a50442d17ba94e0de5;
    stim[16] = 151'h27f97c3fcd85ce58817074a5740f795adf7d2c;
    stim[17] = 151'h2c5c93272d370418e773376a307677a82277b2;
    stim[18] = 151'h25a592c54b22bfbf56ae24245d911de4871ef0;
    stim[19] = 151'h172ca0f798ab66a221b7bd0198fcee2d999023;
    stim[20] = 151'h0a61545b60df491bd4bac98ca9c318e421b4ff;
    stim[21] = 151'h3d11d07fc995d6b714a26e1744855928741471;
    stim[22] = 151'h2502e86c5bf0f655468ca1dafb7615b8726f01;
    stim[23] = 151'h0ebe132dcc89c973bed92b307d3dd8f8b843d1;
    stim[24] = 151'h1289b30f885126ccd77f46e1823735b16cb565;
    stim[25] = 151'h21130e944e347372277c16c97819ab825ef73e;
    stim[26] = 151'h2f7a9a3db51b57c4362f791d5c7bdf987d753d;
    stim[27] = 151'h3f354654f1924d8761786cd26b3b0ae4d463f8;
    stim[28] = 151'h2d3a2cc958f424a70eb1c961067b939b4fc40f;
    stim[29] = 151'h2ca3c5343fc26167c616ec59c13c35735f49f6;
    stim[30] = 151'h3770229d6c10501e5c9df81aeb4f18b31df234;
    stim[31] = 151'h3f258762c999922ab476ce941ef9b64befe571;
    stim[32] = 151'h21e9e3a99e4362a013617c20fc192f071fadde;
    stim[33] = 151'h373580c74cab51d21df8c5e5f91b37bc38ce01;
    stim[34] = 151'h3bda8f11ac0fa320fe1b10c6d7042c9f0a4fc0;
    stim[35] = 151'h35a85da5d22270fe4f441cee661a68dcdf41bb;
    stim[36] = 151'h261c0b19dd60ae3a7fc6900ac78e8f38d948bd;
    stim[37] = 151'h2929441107fe6bb2b7bd3cc66f304dd62949e9;
    stim[38] = 151'h72680da1ee7e035bbef7a4d1301fda05502abc;
    stim[39] = 151'h0c94adab9bee4835c712ffcc68f4748da044b8;
    stim[40] = 151'h0264954e58fc3f2422f01b93b25f113792991e;
    stim[41] = 151'h29a9af0afe5486f27221e54e64bb3ba00c44da;
    stim[42] = 151'h1a6edae5aa67a93c2255aab33b7ea9c5dfb4f1;
    stim[43] = 151'h08874d732baf832279cc647faec90f6fddfb59;
    stim[44] = 151'h3a04771128da69cf562401a7f18dfe47b9334c;
    stim[45] = 151'h16fd6cd9b2e42e14d16a130c039f3cf5962419;
    stim[46] = 151'h2a3249f30331baa5dc4bd13537dbf0ed1823f0;
    stim[47] = 151'h228def32bbf67e99bcc04f55d9de792a07fd6e;
    stim[48] = 151'h1ec82fcb1d342f4629954b789fe43daaba97fa;
    stim[49] = 151'h2750510a2ecb95324db11cbe3d3a2e21a0dfa7;
    stim[50] = 151'h305a91cc690062e50ff81f89574c5ed7061e96;
    stim[51] = 151'h2784a87edee5971c02570f0faba0a3d6f1b71d;
    stim[52] = 151'h3346d8d496a7e3fae18775d27c5c9a233433be;
    stim[53] = 151'h0738b406524265e1d468df81ce1b5167340425;
    stim[54] = 151'h125b25972330ceb697bbd2c5455f79999d0d01;
    stim[55] = 151'h057412bf3ee0d878fb54118e1c907d08e9df33;
    stim[56] = 151'h08056545014d8d75000b5969c555da5594730a;
    stim[57] = 151'h04dcc4e963dd7f7e99068b59d5bb8274140acc;
    stim[58] = 151'h299d3a5c8d2fe28b66bf329b3f26bda3d15a66;
    stim[59] = 151'h1ae9bc5ae0d70597d58ab839aa5c5d0f87be27;
    stim[60] = 151'h6272ee748d0d6f954c3f77184b90fbc75dacb8;
    stim[61] = 151'h3e67e9c14d3cd99e7140d04a9e1825535b78f3;
    stim[62] = 151'h3e3fd1e8e60e211db87a9c728ee002d1ffbbbe;
    stim[63] = 151'h7f1f08bad394fd85309ad825e0f43ac5903858;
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
      expv[0] = 104'h005e9577xxxxxxxxxxxxxxxxxx;
      expv[1] = 104'h006ab0cdb00000000xxxxxxxxx;
      expv[2] = 104'h0058a8f6b00000000xxxxxxxxx;
      expv[3] = 104'h00574542b00000000xxxxxxxxx;
      expv[4] = 104'h000e623bb00000000xxxxxxxxx;
      expv[5] = 104'h006d4cfbb00000000xxxxxxxxx;
      expv[6] = 104'h00222cec300000000xxxxxxxxx;
      expv[7] = 104'h006228ba300000000xxxxxxxxx;
      expv[8] = 104'h0026bdb4b00000000xxxxxxxxx;
      expv[9] = 104'h004144a7300000000xxxxxxxxx;
      expv[10] = 104'h002f4ff7b00000000xxxxxxxxx;
      expv[11] = 104'h000ebe05300000000xxxxxxxxx;
      expv[12] = 104'h007bd0f1b00000000xxxxxxxxx;
      expv[13] = 104'h0024807c300000000xxxxxxxxx;
      expv[14] = 104'h0066a86fb00000000xxxxxxxxx;
      expv[15] = 104'h00537d44300000000xxxxxxxxx;
      expv[16] = 104'h00173962300000000xxxxxxxxx;
      expv[17] = 104'h005c1063b00000000xxxxxxxxx;
      expv[18] = 104'h000afefd300000000xxxxxxxxx;
      expv[19] = 104'h002d9a88b00000000xxxxxxxxx;
      expv[20] = 104'h007d246f300000000xxxxxxxxx;
      expv[21] = 104'h00575adc300000000xxxxxxxxx;
      expv[22] = 104'h0043d955300000000xxxxxxxxx;
      expv[23] = 104'h002725ceb00000000xxxxxxxxx;
      expv[24] = 104'h00449b33300000000xxxxxxxxx;
      expv[25] = 104'h0051cdc8b00000000xxxxxxxxx;
      expv[26] = 104'h006d5f10b00000000xxxxxxxxx;
      expv[27] = 104'h0049361db00000000xxxxxxxxx;
      expv[28] = 104'h0050929c300000000xxxxxxxxx;
      expv[29] = 104'h0009859f300000000xxxxxxxxx;
      expv[30] = 104'h00414079300000000xxxxxxxxx;
      expv[31] = 104'h006648aab00000000xxxxxxxxx;
      expv[32] = 104'h000d8a80300000000xxxxxxxxx;
      expv[33] = 104'h002d4748300000000xxxxxxxxx;
      expv[34] = 104'h003e8c83b00000000xxxxxxxxx;
      expv[35] = 104'h0009c3f9300000000xxxxxxxxx;
      expv[36] = 104'h0002b8e9b00000000xxxxxxxxx;
      expv[37] = 104'h0079aecab00000000xxxxxxxxx;
      expv[38] = 104'h00780d6eb00000000xxxxxxxxx;
      expv[39] = 104'h003920d7300000000xxxxxxxxx;
      expv[40] = 104'h0070fc90b00000000xxxxxxxxx;
      expv[41] = 104'h00521bc9b00000000xxxxxxxxx;
      expv[42] = 104'h001ea4f0b00000000xxxxxxxxx;
      expv[43] = 104'h003e0c89b00000000xxxxxxxxx;
      expv[44] = 104'h0069a73d300000000xxxxxxxxx;
      expv[45] = 104'h0010b853300000000xxxxxxxxx;
      expv[46] = 104'h0046ea97300000000xxxxxxxxx;
      expv[47] = 104'h0059fa66b00000000xxxxxxxxx;
      expv[48] = 104'h0050bd18b00000000xxxxxxxxx;
      expv[49] = 104'h002e54c9300000000xxxxxxxxx;
      expv[50] = 104'h00018b94300000000xxxxxxxxx;
      expv[51] = 104'h00165c70300000000xxxxxxxxx;
      expv[52] = 104'h001f8febb00000000xxxxxxxxx;
      expv[53] = 104'h00099787300000000xxxxxxxxx;
      expv[54] = 104'h00433ada300000000xxxxxxxxx;
      expv[55] = 104'h000361e3b00000000xxxxxxxxx;
      expv[56] = 104'h003635d4300000000xxxxxxxxx;
      expv[57] = 104'h0075fdfa300000000xxxxxxxxx;
      expv[58] = 104'h003f8a2db00000000xxxxxxxxx;
      expv[59] = 104'h005c165f300000000xxxxxxxxx;
      expv[60] = 104'h0035be55300000000xxxxxxxxx;
      expv[61] = 104'h00736679b00000000xxxxxxxxx;
      expv[62] = 104'h00388476b00000000xxxxxxxxx;
      expv[63] = 104'h0053f614b00000000xxxxxxxxx;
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
