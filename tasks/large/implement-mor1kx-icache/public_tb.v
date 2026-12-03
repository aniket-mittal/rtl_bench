// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 183;
  localparam OW = 71;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_icache dut (
    .clk(clk),
    .rst(in_vec[182:182]),
    .ic_imem_err_i(in_vec[181:181]),
    .ic_access_i(in_vec[180:180]),
    .cpu_adr_i(in_vec[179:148]),
    .cpu_adr_match_i(in_vec[147:116]),
    .cpu_req_i(in_vec[115:115]),
    .wradr_i(in_vec[114:83]),
    .wrdat_i(in_vec[82:51]),
    .we_i(in_vec[50:50]),
    .spr_bus_addr_i(in_vec[49:34]),
    .spr_bus_we_i(in_vec[33:33]),
    .spr_bus_stb_i(in_vec[32:32]),
    .spr_bus_dat_i(in_vec[31:0]),
    .refill_o(out_vec[70:70]),
    .refill_req_o(out_vec[69:69]),
    .refill_done_o(out_vec[68:68]),
    .invalidate_o(out_vec[67:67]),
    .cache_hit_o(out_vec[66:66]),
    .cpu_ack_o(out_vec[65:65]),
    .cpu_dat_o(out_vec[64:33]),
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
    stim[0] = 183'h5264751eaff18c27cf96f623956b39151a669a22b13315;
    stim[1] = 183'h7d5559af654914054ae19dfb7957ccc65202480cb9b327;
    stim[2] = 183'h3395b2d2d160562e726b4c6b98eef7c02b902a8b57677c;
    stim[3] = 183'h17c01fdff73912b368fdf0385ffd90755ce27fd72b45cd;
    stim[4] = 183'h16ec1623be1a404be99aba072119116cab5003108f718d;
    stim[5] = 183'h0831f6c1342cc6fbbe69a1755ce5ae4745e6d62fa09da3;
    stim[6] = 183'h1af0fdb9018c4bb4b04c673b29024cfb2ffcfca98cd1a3;
    stim[7] = 183'h27d9a3c8aaba69649e3fad02f7ab12e893ab25ba9d51c2;
    stim[8] = 183'h31a7bda439bdb70415e0542b4f72a10e52574a1a1df09a;
    stim[9] = 183'h289020d373eed959ec053284402855b55c64692e5208c5;
    stim[10] = 183'h3965b158b6326444554d739df337481332edb36e1da957;
    stim[11] = 183'h2c3c268101be2ba2ec146680fc892ed9f1bccf1e10e45a;
    stim[12] = 183'h1f3d6c2ed33832f564ce662fb6fbc940327a6eb46a7593;
    stim[13] = 183'h3c1c6430819843ae2773bbed30ca42b04ebd7b75987852;
    stim[14] = 183'h27d18b75510364c68715cacf9c25a1dfbc186de72d8cbe;
    stim[15] = 183'h1cd2932c78d240c186bdfaf309f4f7a4b28afcd6d8fc54;
    stim[16] = 183'h3a92daf9e25298d262d0de02506753c9bc9b0f1953a193;
    stim[17] = 183'h39279d4573b84d882c072ae9cd6468cf07af71b3d71ed7;
    stim[18] = 183'h0f8fa14e298b93a01578d5c482ccf5bcbaf679a3132525;
    stim[19] = 183'h09bf74da8a34d0678f3be271e473f83fe685744e101be0;
    stim[20] = 183'h18eddd73a0a5c3718cc9809f36e77ea4e6dfa3423e7c46;
    stim[21] = 183'h26c16347e9081d470598981d472c92ba94ed5694eb1fd8;
    stim[22] = 183'h309c4a95978e34ba48a2b073d5a10a566c81112507c679;
    stim[23] = 183'h0c824511c06d74e3df0eb4b9c49bec95c3da4d7585a9e7;
    stim[24] = 183'h256985d9be5f9b26cc99c433c766e948459e158c55003f;
    stim[25] = 183'h0ef6c8a2619136c96e49371cf2ae05e27fb48b1ced982d;
    stim[26] = 183'h03fa1e83ee6cfc617025f048fea6a1b5683a580b5b7fd1;
    stim[27] = 183'h06b1101a292cbc6f9bc5d783a873ae86e861fd2af5d263;
    stim[28] = 183'h2b822f23d99b32994fdc2cdf93a595a756efa0b6c66e8a;
    stim[29] = 183'h182c8cbdfcc5163550fb2408a68fbb5b2a092e067710e0;
    stim[30] = 183'h149503bc28196a5cd645f83826eab65a2d701c192c8aa8;
    stim[31] = 183'h2a39c08013d1d85248f5a3b0821380d4866dd559eb06dd;
    stim[32] = 183'h20f2832965bb84ed64557a8d927d466037421c27a52c95;
    stim[33] = 183'h36c8183cbf27b0cdc270abba2c85f26cfdc13d20132e79;
    stim[34] = 183'h2fbb558825996d6f99db6ce549b69571b7dfb9a4b53823;
    stim[35] = 183'h0a939bdf7b5b2590f98d89b8b5bb92ef501b0a6fdb86cf;
    stim[36] = 183'h329ed8862759a5f88755aca78f297e8ab1649ea94eaaa1;
    stim[37] = 183'h10e754c1aefc678c4224283acf73c40786fec2030d37c6;
    stim[38] = 183'h17a670eedb8dae5a73bf95925f404b2fda282432b7c051;
    stim[39] = 183'h1809fb59388f1e948e0222ed0c773d3c079d8335f04276;
    stim[40] = 183'h2f236c03d37467c3244f7c9d85206ff2cbaf42c3a575a3;
    stim[41] = 183'h2de363b369416327c780682978ef6567e301ab6a2167ad;
    stim[42] = 183'h2488ab69cc9beb8e0cb4550fc79159423a5fd987324276;
    stim[43] = 183'h2487d4f77486359b15d7b3de3c4cc3f945442b2f42d9af;
    stim[44] = 183'h04b19199397307686978c65121668ff01b9e8e5d92864f;
    stim[45] = 183'h1a5b9a9245a093b86cb841db36ed831fc0d889e75a29a5;
    stim[46] = 183'h3a6d5c22d26f931b17d0f56909de894bd7c110a7917c06;
    stim[47] = 183'h06a4101183fb8ec095f83b97795e2918a35faeb1cc7bdb;
    stim[48] = 183'h0b83105c0b39da953711c06b5cff4571f93086b0eaf12e;
    stim[49] = 183'h2692dc87e4c9ef271f9adadc1a4e1cd81cb843d3cd511c;
    stim[50] = 183'h07d66d54bb8d70c018bbc5972c85f8128df59abf919537;
    stim[51] = 183'h17b3b2a5d563602430bd803947dcb0654cf83561e8d13e;
    stim[52] = 183'h27a3e532f1e0390134c0cd7b0bfd57ca9a9563ccccd36e;
    stim[53] = 183'h28c175ac5e85aaadddbb4c7d34fdc6e4e8c268ccb43bf8;
    stim[54] = 183'h2e08358a0d4756bc1d7f2dbf01d0312bf9d6fce2d250d9;
    stim[55] = 183'h2c1cee5d29a4ed454aede9dc8e58c248d5fa8489031064;
    stim[56] = 183'h104ce8d3963c0a916d6a5b942b32585d78455403439ae3;
    stim[57] = 183'h1b6f6bde4ad6c1f18a3b207b32ca7e5f9783eeffef4613;
    stim[58] = 183'h1dfd9b7e0c8afea3773d2e1024456f09386a0a8baba0de;
    stim[59] = 183'h0cbc1bf240492551a190aef928237a64be753033456174;
    stim[60] = 183'h1c7351f3cfe3ec23f1bfd0c79ccaa90e03d1907b3f55a2;
    stim[61] = 183'h356a6491da8292f31d4773af2409ccc6934b87a058c378;
    stim[62] = 183'h2e559d5747781f9a4471995e20dde01b4940df8bc62d28;
    stim[63] = 183'h0f72024a15a8219a16a6bb1a35e563166113a884a07ac2;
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
      expv[0] = 71'hxxxxxxxxxx0000000x;
      expv[1] = 71'hxxxxxxxxxx00000000;
      expv[2] = 71'hxxxxxxxxxx00000000;
      expv[3] = 71'hxxxxxxxxxx00000000;
      expv[4] = 71'hxxxxxxxxxx00000000;
      expv[5] = 71'h6xxxxxxxxx00000000;
      expv[6] = 71'h7xxxxxxxxx00000000;
      expv[7] = 71'h0xxxxxxxxx00000000;
      expv[8] = 71'h0xxxxxxxxx00000000;
      expv[9] = 71'h0xxxxxxxxx00000000;
      expv[10] = 71'h0xxxxxxxxx00000000;
      expv[11] = 71'h0xxxxxxxxx00000000;
      expv[12] = 71'h0xxxxxxxxx00000000;
      expv[13] = 71'h1xxxxxxxxx00000000;
      expv[14] = 71'h0xxxxxxxxx00000000;
      expv[15] = 71'h1xxxxxxxxx00000000;
      expv[16] = 71'h0xxxxxxxxx00000000;
      expv[17] = 71'h0xxxxxxxxx00000000;
      expv[18] = 71'h0xxxxxxxxx00000000;
      expv[19] = 71'h0xxxxxxxxx00000000;
      expv[20] = 71'hxxxxxxxxxx00000000;
      expv[21] = 71'h6xxxxxxxxx00000000;
      expv[22] = 71'h0xxxxxxxxx00000000;
      expv[23] = 71'h0xxxxxxxxx00000000;
      expv[24] = 71'hxxxxxxxxxx00000000;
      expv[25] = 71'h0xxxxxxxxx00000000;
      expv[26] = 71'h0xxxxxxxxx00000000;
      expv[27] = 71'h0xxxxxxxxx00000000;
      expv[28] = 71'hxxxxxxxxxx00000000;
      expv[29] = 71'h0xxxxxxxxx00000000;
      expv[30] = 71'h1xxxxxxxxx00000000;
      expv[31] = 71'h0xxxxxxxxx00000000;
      expv[32] = 71'h0xxxxxxxxx00000000;
      expv[33] = 71'h1xxxxxxxxx00000000;
      expv[34] = 71'h0xxxxxxxxx00000000;
      expv[35] = 71'h0xxxxxxxxx00000000;
      expv[36] = 71'h0xxxxxxxxx00000000;
      expv[37] = 71'h0xxxxxxxxx00000000;
      expv[38] = 71'h0xxxxxxxxx00000000;
      expv[39] = 71'h0xxxxxxxxx00000000;
      expv[40] = 71'h0xxxxxxxxx00000000;
      expv[41] = 71'h0xxxxxxxxx00000000;
      expv[42] = 71'h0xxxxxxxxx00000000;
      expv[43] = 71'h1xxxxxxxxx00000000;
      expv[44] = 71'h1xxxxxxxxx00000000;
      expv[45] = 71'hxxxxxxxxxx00000000;
      expv[46] = 71'h6xxxxxxxxx00000000;
      expv[47] = 71'h0xxxxxxxxx00000000;
      expv[48] = 71'h0xxxxxxxxx00000000;
      expv[49] = 71'h0xxxxxxxxx00000000;
      expv[50] = 71'h0xxxxxxxxx00000000;
      expv[51] = 71'h0xxxxxxxxx00000000;
      expv[52] = 71'h0xxxxxxxxx00000000;
      expv[53] = 71'h0xxxxxxxxx00000000;
      expv[54] = 71'h0xxxxxxxxx00000000;
      expv[55] = 71'h0xxxxxxxxx00000000;
      expv[56] = 71'h0xxxxxxxxx00000000;
      expv[57] = 71'hxxxxxxxxxx00000000;
      expv[58] = 71'h6xxxxxxxxx00000000;
      expv[59] = 71'h6xxxxxxxxx00000000;
      expv[60] = 71'h6xxxxxxxxx00000000;
      expv[61] = 71'h6xxxxxxxxx00000000;
      expv[62] = 71'h0xxxxxxxxx00000000;
      expv[63] = 71'h0xxxxxxxxx00000000;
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
