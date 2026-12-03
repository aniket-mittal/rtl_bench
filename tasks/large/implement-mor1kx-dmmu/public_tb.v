// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 153;
  localparam OW = 103;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_dmmu dut (
    .clk(clk),
    .rst(in_vec[152:152]),
    .enable_i(in_vec[151:151]),
    .virt_addr_i(in_vec[150:119]),
    .virt_addr_match_i(in_vec[118:87]),
    .op_store_i(in_vec[86:86]),
    .op_load_i(in_vec[85:85]),
    .supervisor_mode_i(in_vec[84:84]),
    .tlb_reload_ack_i(in_vec[83:83]),
    .tlb_reload_data_i(in_vec[82:51]),
    .tlb_reload_pagefault_clear_i(in_vec[50:50]),
    .spr_bus_addr_i(in_vec[49:34]),
    .spr_bus_we_i(in_vec[33:33]),
    .spr_bus_stb_i(in_vec[32:32]),
    .spr_bus_dat_i(in_vec[31:0]),
    .phys_addr_o(out_vec[102:71]),
    .cache_inhibit_o(out_vec[70:70]),
    .tlb_miss_o(out_vec[69:69]),
    .pagefault_o(out_vec[68:68]),
    .tlb_reload_req_o(out_vec[67:67]),
    .tlb_reload_busy_o(out_vec[66:66]),
    .tlb_reload_addr_o(out_vec[65:34]),
    .tlb_reload_pagefault_o(out_vec[33:33]),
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
    stim[0] = 153'h18a3f10876e233be8230255c46125a18a57ac71;
    stim[1] = 153'h155683d0148c06915b782e46aa0df75011d35de;
    stim[2] = 153'h0e96a8fccd435254aca8e8b9fbfbc2aff247ddf;
    stim[3] = 153'h02fef70c0ddc5e8b8220724db1087664559df6f;
    stim[4] = 153'h0463d14e72172b1eb06966378e6795f007a2b17;
    stim[5] = 153'h019287652072cdc83532806678ed191644402b8;
    stim[6] = 153'h0715d897fa33edf95c44f3fd7ee610462bbf272;
    stim[7] = 153'h07a9b33f647c3df7c849b3962e589c51b30d936;
    stim[8] = 153'h088118c2b16bfc7a62af484cb9f79aa7159b8b2;
    stim[9] = 153'h03c41517d9835100c249d6c36be572f85b81ee7;
    stim[10] = 153'h04e204c47d38b3548e14b6b5456301f13230871;
    stim[11] = 153'h0695b114e67f7e43cab8895d748244d94fb5885;
    stim[12] = 153'h0353aa3705ca7f1708ec4eb044820845b6c1141;
    stim[13] = 153'h079d6d81f6cbd165b843596acfbf4c64c0bbe05;
    stim[14] = 153'h0f82605d90a7d4840c1e798ac70f0a19a037ffb;
    stim[15] = 153'h012cbe151886b630b929114fb57cfaf11020232;
    stim[16] = 153'h0a0291772f14a0a7b8f9d1459395619c3eb0b04;
    stim[17] = 153'h0c17388c5112651b8ba21962ed7bebde65f2557;
    stim[18] = 153'h0b3c3a4b93283f8ebe657d4bb5963c05721e8e3;
    stim[19] = 153'h06b58e644abb0e53a11cfb3cd63abdf7efecf3c;
    stim[20] = 153'h08df6f97bcbda46ba0899568d9350fb0abeb7ff;
    stim[21] = 153'h08c74cfe7850f856b5068ecccac27cd9359cf50;
    stim[22] = 153'h02afdfe4f41c50d9a56375f805b128167fd6760;
    stim[23] = 153'h01f91ebb4f678b794399150d19bc73b4c35b6ee;
    stim[24] = 153'h05d7725257f0ac721bab957901111cc49eb80aa;
    stim[25] = 153'h0f0c6833542ca418feb529e283178bc64a8d300;
    stim[26] = 153'h018322566080c1a4168fa9804f9a45af01bcece;
    stim[27] = 153'h076ccdfac01fd1fbf4a18d3388d1772a0e92be5;
    stim[28] = 153'h056d0ae2d5ac8a74c785c0a2780a8aab98578d1;
    stim[29] = 153'h002626299767dc394bd08e350dfa87a4d4bc434;
    stim[30] = 153'h078d1251b1644ff1ef3f7c890db21917f427cbd;
    stim[31] = 153'h0dca39441915fad90aa23c8282f1904cfcca35b;
    stim[32] = 153'h0bdc87bafc1988c165f6b61aa96518cd722f355;
    stim[33] = 153'h0b246f4870bba8c5fecbd7fd2b3986d232f297b;
    stim[34] = 153'h0ae36759b2412186c530d90ef6f989bce7fc71a;
    stim[35] = 153'h0f0aac7812e9ad93418e55f4b1b827a05ffb64f;
    stim[36] = 153'h026e7989cef5f7b2edafd5201a3b9c31f3f0a1c;
    stim[37] = 153'h0fe59c7ac6c82552985b2e597db6177076beed6;
    stim[38] = 153'h000c5423ad5d9a63c32b52b66f4766eac74fd0d;
    stim[39] = 153'h0a80951a8be25ca7ba17a6a6172e85469d6deba;
    stim[40] = 153'h015e7a12da774e043d5d12df4582fffd4dbe54f;
    stim[41] = 153'h02f359445606eeaca2e1541d5d62468d5347cf8;
    stim[42] = 153'h0ea2e82e71a09f1b01e893bde80107edf4866ed;
    stim[43] = 153'h01c8752493e61ede6ec21552afc67a219525df9;
    stim[44] = 153'h0c593765546be49fdec1099747cc644c3ea72d2;
    stim[45] = 153'h00cf267eaac2a756f7fc3ab55053f9453a2c63f;
    stim[46] = 153'h0dc02b9dfce0393b42d67e249dcbfea80b308c4;
    stim[47] = 153'h0a9875eb352cd2586fd20bc6a7f669f007cff21;
    stim[48] = 153'h0a685edf18e5ff718296c30c73e4c64af89cac6;
    stim[49] = 153'h0205ede236ce97e5fd125b7549d6fef25fb62e2;
    stim[50] = 153'h09f0257a678eb749bcc53d927663acd0be1cbc1;
    stim[51] = 153'h047d034a2ec895c5b51bbf94860e717fc6b3e63;
    stim[52] = 153'h0494fceec2fe06e22e298b76d5a9812b7bbd1de;
    stim[53] = 153'h182b0bbb28c97233ae8e21bb624581d2ccd33e8;
    stim[54] = 153'h0ab8d707da054ab57e0d839a1e0c02e0f580ce3;
    stim[55] = 153'h009bcdb5e12f89fd2a69ce19f334ef0261a32fd;
    stim[56] = 153'h0f2fe2b4ee190dcfb4fb58c0092f2a30a8f13c3;
    stim[57] = 153'h000c172184c46d7d9cfb37ef77ecaa39861eee4;
    stim[58] = 153'h0cb266cf3fc11e5bc566e94f602ea16b57d6267;
    stim[59] = 153'h0c567a513e375bcc4f8aaa2a2f3d0b369d66fbf;
    stim[60] = 153'h0498dc4ea32b94c345721c4f09ea83b05d8a13a;
    stim[61] = 153'h06e6c0cdbc76969455f003ddb7f5e9312f79dd8;
    stim[62] = 153'h0e0cc9282e9dbbf5d04428aafcd1592787dc39b;
    stim[63] = 153'h04e3efe099b241811be28fe76e53198358213b7;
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
      expv[0] = 103'h00233be8xxxxxxxxxxxxxxxxxx;
      expv[1] = 103'h00406915b00000000000000000;
      expv[2] = 103'h0035254ab00000000000000000;
      expv[3] = 103'h0045e8b8300000000000000000;
      expv[4] = 103'h0072b1eb200000000000000000;
      expv[5] = 103'h002cdc83300000000000000000;
      expv[6] = 103'h003edf95b00000000000000000;
      expv[7] = 103'h0043df7ca00000000000000000;
      expv[8] = 103'h003fc7a6300000000000000000;
      expv[9] = 103'h0035100c300000000000000000;
      expv[10] = 103'h000b3548b00000000000000000;
      expv[11] = 103'h0077e43cb00000000000000000;
      expv[12] = 103'h0027f170a00000000000000000;
      expv[13] = 103'h003d165ba00000000000000000;
      expv[14] = 103'h007d4840b00000000000000000;
      expv[15] = 103'h006b630ba00000000000000000;
      expv[16] = 103'h004a0a7ba00000000000000000;
      expv[17] = 103'h002651b8b00000000000000000;
      expv[18] = 103'h0003f8ebb00000000000000000;
      expv[19] = 103'h0030e53a200000000000000000;
      expv[20] = 103'h005a46ba200000000000000000;
      expv[21] = 103'h000f856b300000000000000000;
      expv[22] = 103'h00450d9a300000000000000000;
      expv[23] = 103'h0078b794300000000000000000;
      expv[24] = 103'h000ac721b00000000000000000;
      expv[25] = 103'h004a418fb00000000000000000;
      expv[26] = 103'h000c1a41300000000000000000;
      expv[27] = 103'h007d1fbf300000000000000000;
      expv[28] = 103'h0048a74c300000000000000000;
      expv[29] = 103'h007dc394b00000000000000000;
      expv[30] = 103'h0044ff1eb00000000000000000;
      expv[31] = 103'h005fad90b00000000000000000;
      expv[32] = 103'h00188c16300000000000000000;
      expv[33] = 103'h003a8c5fb00000000000000000;
      expv[34] = 103'h0012186c300000000000000000;
      expv[35] = 103'h001ad934200000000000000000;
      expv[36] = 103'h005f7b2eb00000000000000000;
      expv[37] = 103'h00025529a00000000000000000;
      expv[38] = 103'h0059a63c300000000000000000;
      expv[39] = 103'h0025ca7bb00000000000000000;
      expv[40] = 103'h0074e043b00000000000000000;
      expv[41] = 103'h006eeaca300000000xxxxxxxxx;
      expv[42] = 103'h0009f1b0200000000000000000;
      expv[43] = 103'h0061ede6b00000000000000000;
      expv[44] = 103'h003e49fdb00000000000000000;
      expv[45] = 103'h002a756f300000000000000000;
      expv[46] = 103'h000393b4300000000000000000;
      expv[47] = 103'h004d2586b00000000000000000;
      expv[48] = 103'h005ff718300000000000000000;
      expv[49] = 103'h00697e5fb00000000000000000;
      expv[50] = 103'h006b749bb00000000000000000;
      expv[51] = 103'h00095c5b300000000000000000;
      expv[52] = 103'h00606e22b00000000000000000;
      expv[53] = 103'h0017233ab00000000000000000;
      expv[54] = 103'h0054ab57b00000000000000000;
      expv[55] = 103'h00789fd2b00000000000000000;
      expv[56] = 103'h0010dcfb300000000000000000;
      expv[57] = 103'h0046d7d9b00000000000000000;
      expv[58] = 103'h0011e5bc300000000000000000;
      expv[59] = 103'h0075bcc4b00000000000000000;
      expv[60] = 103'h00394c34300000000000000000;
      expv[61] = 103'h00696945300000000000000000;
      expv[62] = 103'h005bbf5d200000000000000000;
      expv[63] = 103'h00241811b00000000000000000;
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
