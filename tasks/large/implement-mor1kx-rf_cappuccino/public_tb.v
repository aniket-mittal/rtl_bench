// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 158;
  localparam OW = 161;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_rf_cappuccino dut (
    .clk(clk),
    .rst(in_vec[157:157]),
    .padv_decode_i(in_vec[156:156]),
    .padv_ctrl_i(in_vec[155:155]),
    .decode_valid_i(in_vec[154:154]),
    .fetch_rf_adr_valid_i(in_vec[153:153]),
    .fetch_rfa_adr_i(in_vec[152:148]),
    .fetch_rfb_adr_i(in_vec[147:143]),
    .decode_rfa_adr_i(in_vec[142:138]),
    .decode_rfb_adr_i(in_vec[137:133]),
    .execute_rfd_adr_i(in_vec[132:128]),
    .ctrl_rfd_adr_i(in_vec[127:123]),
    .wb_rfd_adr_i(in_vec[122:118]),
    .spr_bus_addr_i(in_vec[117:102]),
    .spr_bus_stb_i(in_vec[101:101]),
    .spr_bus_we_i(in_vec[100:100]),
    .spr_bus_dat_i(in_vec[99:68]),
    .execute_rf_wb_i(in_vec[67:67]),
    .ctrl_rf_wb_i(in_vec[66:66]),
    .wb_rf_wb_i(in_vec[65:65]),
    .result_i(in_vec[64:33]),
    .ctrl_alu_result_i(in_vec[32:1]),
    .pipeline_flush_i(in_vec[0:0]),
    .spr_gpr_ack_o(out_vec[160:160]),
    .spr_gpr_dat_o(out_vec[159:128]),
    .decode_rfa_o(out_vec[127:96]),
    .decode_rfb_o(out_vec[95:64]),
    .execute_rfa_o(out_vec[63:32]),
    .execute_rfb_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 158'h3d1183aa66b253daea55f81cc42a856ff877651b;
    stim[1] = 158'h31476bb19fe20ad32c95c845067fd30fbc5482fa;
    stim[2] = 158'h10edfa3f7dcfd5af390d63868e40ede78aed956a;
    stim[3] = 158'h0f3717e9ed1c6b432173d34604228a37500b6c65;
    stim[4] = 158'h0c6283cf238afbccf8abc899e535af6bd212b2d3;
    stim[5] = 158'h1ba870a921e5b139ba022c25f103628c493ad308;
    stim[6] = 158'h04c771b44b74ea6744f3570d37bc71bd5aa18f74;
    stim[7] = 158'h0e28cb62147e5458f128c435da7962f676ebbdcc;
    stim[8] = 158'h11b34ac98ae54af979d6d070071adfcc59c78125;
    stim[9] = 158'h01e7f6e99f63bc7a2b551e7e49753bceb9250010;
    stim[10] = 158'h1dd137a142a71155dea030fd91033192349df4a0;
    stim[11] = 158'h0101810bc527c9b41c5d56a015b40d689b1a689f;
    stim[12] = 158'h02076530562f652f6ad188dac33d9f1358ad8bda;
    stim[13] = 158'h0042e6832e54a22df47a37b6d8ca604b0f43d0ed;
    stim[14] = 158'h0bfb30a3f64f441d72b8bb63265cfc851440feec;
    stim[15] = 158'h185eea14bfabc8cf5006594fbe2320b78374c551;
    stim[16] = 158'h17b7f1f004e01b41f033a73e8972baa20e74b689;
    stim[17] = 158'h2296d31a49bc951853349217b8fd4470a680c3c1;
    stim[18] = 158'h1797699e2d8ae5851d27dc1c53ff653433c20f46;
    stim[19] = 158'h08f8f6fa88d061bba96809800b47090b6010749b;
    stim[20] = 158'h1b5b3304185c3c5d1822aeea1efd36d8b987dc34;
    stim[21] = 158'h3fb68077acc25389c87d38fffdc52768837aab79;
    stim[22] = 158'h07f3951a838eda0880d87ebdd1fde91f337bcee0;
    stim[23] = 158'h01bc9fc377067c0cbf7f17bf3a3e1dc2e68e27f1;
    stim[24] = 158'h1a8942dbb1997dbdd2a8ddfa2ac9497cb50588d8;
    stim[25] = 158'h173a0efb38fe38b7189d8048f7383c86ecd2c60a;
    stim[26] = 158'h023ce8cb74fb69a8e19a7b1571c2611c888da4c6;
    stim[27] = 158'h1814299475eb7334fd71e7388fc2c16027616ff0;
    stim[28] = 158'h0061b722a011b6c982a8e97d2876daf967cb8c0f;
    stim[29] = 158'h0d435ecdf0875b80d95a68a4692e8bce3c1900fe;
    stim[30] = 158'h12eb03ab3fd2ea5a036ced7b7a0b8c63d1a7783c;
    stim[31] = 158'h1e196352939916270eb7297da4034f25efa48af2;
    stim[32] = 158'h1a390fb65f6de65476766b8c802b359b883fd251;
    stim[33] = 158'h0f51f73767c87b19f2bad01a2e32fe99af1e26cb;
    stim[34] = 158'h00e040742619dc6e2a7596178e6c09cf9a4c14b3;
    stim[35] = 158'h089a5d5b20ac57c22a3fd5f426b71d9cff57a143;
    stim[36] = 158'h10601ee034d91aaaca99799004dafc752efa12f7;
    stim[37] = 158'h05b96c6e4a00b23169d278c613b0b89633983d27;
    stim[38] = 158'h1ed7d01137f8b96f00018e5b912af6f532a94926;
    stim[39] = 158'h01f43c10908a505b8f9352457ad15278f2aaa865;
    stim[40] = 158'h0b0236479f505c9467c878a2dd1bb448eb2fcc3a;
    stim[41] = 158'h0193c4dc9c1d01c84e693cb2e842f12848b2f906;
    stim[42] = 158'h32391a10ada52c69889d8d7ac57b1d13e07044eb;
    stim[43] = 158'h15504f1017c84b488dd98e740ae890945b28d680;
    stim[44] = 158'h089cddc66d2ce33f9ec452d71408a6144e39092d;
    stim[45] = 158'h01aa42b194df2793e91aac829337c072616f26c1;
    stim[46] = 158'h09e330d112327366199682465a23831082c56377;
    stim[47] = 158'h1a2096ea1eb0ca80d485586d3f321b95dced6203;
    stim[48] = 158'h17aa70d87f210e0a899742af4ed28db388e27550;
    stim[49] = 158'h01d89bfeceda9102f81cd3937a1d7640b3eec933;
    stim[50] = 158'h1808b27fe8b40906810a557fae0730f97a003886;
    stim[51] = 158'h0ee20d2ff6321aecdf0a43eec8cef9a811507667;
    stim[52] = 158'h0b38a902249dc4e0451094663f921d875d5da590;
    stim[53] = 158'h1c9951c9e61df8ed451f639a213135aa1884d5a5;
    stim[54] = 158'h0221615ab10c9d566d1b12876a3260819cfdba66;
    stim[55] = 158'h1410ba3a650356707e4c481735b64d2bac4008d0;
    stim[56] = 158'h194291b157063767d033044a3faed7696bd2e330;
    stim[57] = 158'h13b0c909ff1ad168b727771b4bc0855363e27204;
    stim[58] = 158'h150bdfd32c6f45bb30089862e0e94c45aa288ce7;
    stim[59] = 158'h0e3fb95fd5227ea9e80d41bc662eb41583dbe6a3;
    stim[60] = 158'h178aabaf1fe2596f2236af12fd7f8983c62c7fdb;
    stim[61] = 158'h0ca02c3dd786f8abfe14627f37edf1263b8c97d9;
    stim[62] = 158'h14dd2aa97156846f899dbeb4dfd5c5d349cde2c7;
    stim[63] = 158'h08b0db5764fb5acd05002cfa226b9c4a23cef95e;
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
      expv[0] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[2] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[3] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[4] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[5] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[6] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[7] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[8] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[9] = 161'h10000000024ba9de7xxxxxxxxxxxxxxxxxxxxxxxx;
      expv[10] = 161'h10000000024ba9de7xxxxxxxxxxxxxxxxxxxxxxxx;
      expv[11] = 161'h10000000024ba9de7xxxxxxxx24ba9de7xxxxxxxx;
      expv[12] = 161'h10000000024ba9de7xxxxxxxx24ba9de7xxxxxxxx;
      expv[13] = 161'h1000000006c653025xxxxxxxx24ba9de7xxxxxxxx;
      expv[14] = 161'h1000000006c653025xxxxxxxx24ba9de7xxxxxxxx;
      expv[15] = 161'h100000000xxxxxxxxxxxxxxxx24ba9de7xxxxxxxx;
      expv[16] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[17] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[18] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[19] = 161'h100000000932e7e42xxxxxxxxxxxxxxxxxxxxxxxx;
      expv[20] = 161'h100000000932e7e42xxxxxxxxxxxxxxxxxxxxxxxx;
      expv[21] = 161'h100000000xxxxxxxxxxxxxxxx932e7e42xxxxxxxx;
      expv[22] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[23] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[24] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[25] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[26] = 161'h100000000fee293b40211451bxxxxxxxxxxxxxxxx;
      expv[27] = 161'h100000000xxxxxxxx932e7e42xxxxxxxxxxxxxxxx;
      expv[28] = 161'h100000000xxxxxxxx932e7e42xxxxxxxx932e7e42;
      expv[29] = 161'h100000000xxxxxxxx932e7e42xxxxxxxx932e7e42;
      expv[30] = 161'h100000000xxxxxxxx932e7e42xxxxxxxx932e7e42;
      expv[31] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxx932e7e42;
      expv[32] = 161'h1000000000f7e9b6cxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[33] = 161'h100000000xxxxxxxxxxxxxxxx0f7e9b6cxxxxxxxx;
      expv[34] = 161'h100000000xxxxxxxxxxxxxxxx0f7e9b6cxxxxxxxx;
      expv[35] = 161'h100000000xxxxxxxxxxxxxxxx0f7e9b6cxxxxxxxx;
      expv[36] = 161'h100000000xxxxxxxxxxxxxxxx0f7e9b6cxxxxxxxx;
      expv[37] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[38] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[39] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[40] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[41] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[42] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[43] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[44] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[45] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[46] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[47] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[48] = 161'h100000000a76946d90f7e9b6cxxxxxxxxxxxxxxxx;
      expv[49] = 161'h100000000xxxxxxxx8a04530aa76946d90f7e9b6c;
      expv[50] = 161'h100000000xxxxxxxx8a04530aa76946d90f7e9b6c;
      expv[51] = 161'h100000000xxxxxxxx8a04530axxxxxxxx8a04530a;
      expv[52] = 161'h100000000xxxxxxxxxxxxxxxxxxxxxxxx8a04530a;
      expv[53] = 161'h100000000499be039xxxxxxxxxxxxxxxx8a04530a;
      expv[54] = 161'h100000000499be039xxxxxxxx499be039xxxxxxxx;
      expv[55] = 161'h100000000d703987cd703987c499be039xxxxxxxx;
      expv[56] = 161'h100000000d703987cd703987cd703987cd703987c;
      expv[57] = 161'h100000000d703987cd703987cd703987cd703987c;
      expv[58] = 161'h100000000bd0ebb200f7e9b6cd703987cd703987c;
      expv[59] = 161'h100000000bd0ebb200f7e9b6cbd0ebb200f7e9b6c;
      expv[60] = 161'h100000000xxxxxxxxc8957b7abd0ebb200f7e9b6c;
      expv[61] = 161'h10000000010989ad5xxxxxxxxxxxxxxxxc8957b7a;
      expv[62] = 161'h10000000010989ad5xxxxxxxxxxxxxxxxc8957b7a;
      expv[63] = 161'h10000000010989ad5xxxxxxxx10989ad5xxxxxxxx;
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
