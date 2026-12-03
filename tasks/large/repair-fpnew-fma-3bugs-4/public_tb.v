// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 115;
  localparam OW = 45;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_fma dut (
    .clk_i(clk),
    .rst_ni(in_vec[114:114]),
    .operands_i(in_vec[113:18]),
    .is_boxed_i(in_vec[17:15]),
    .rnd_mode_i(in_vec[14:12]),
    .op_i(in_vec[11:8]),
    .op_mod_i(in_vec[7:7]),
    .tag_i(in_vec[6:6]),
    .mask_i(in_vec[5:5]),
    .aux_i(in_vec[4:4]),
    .in_valid_i(in_vec[3:3]),
    .flush_i(in_vec[2:2]),
    .out_ready_i(in_vec[1:1]),
    .reg_ena_i(in_vec[0:0]),
    .in_ready_o(out_vec[44:44]),
    .result_o(out_vec[43:12]),
    .status_o(out_vec[11:7]),
    .extension_bit_o(out_vec[6:6]),
    .tag_o(out_vec[5:5]),
    .mask_o(out_vec[4:4]),
    .aux_o(out_vec[3:3]),
    .out_valid_o(out_vec[2:2]),
    .busy_o(out_vec[1:1]),
    .early_out_valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 115'h00e24eb6b7752d61a76792b87fba5;
    stim[1] = 115'h13ded39a0ccd3a3b0b331ffbf5d41;
    stim[2] = 115'h4a89a55c5c5e93cf41520659ecd9f;
    stim[3] = 115'h5aa3ab8163a5d488f0d7d8c3cca4c;
    stim[4] = 115'h592ca13d228556a9ffaec27dcf3d7;
    stim[5] = 115'h4e537af981cfab5caadf1d12628ae;
    stim[6] = 115'h6c569b11783b533e880afd8071c35;
    stim[7] = 115'h6841d0dbe44359752452f50fdf29e;
    stim[8] = 115'h62208a779a449b7dd2fa1a412a2d5;
    stim[9] = 115'h49b45d70baa8a8013707ad764037a;
    stim[10] = 115'h68346109f01b6a75a8be0ab0eb9af;
    stim[11] = 115'h7b345d4806ce7293d7b4adaf70e8e;
    stim[12] = 115'h59684bbe5c09fb2e9a4493371e57a;
    stim[13] = 115'h66dfa4c9f3d34a8ae7bf10f0a0430;
    stim[14] = 115'h5df579dcadcdca20f97c4b5465bc9;
    stim[15] = 115'h65d12f08df036941d584e3485f8d1;
    stim[16] = 115'h4aba7d5279a07657e61e559d264ef;
    stim[17] = 115'h6b3e1d4816b5f12df73f1dc3d6744;
    stim[18] = 115'h55a29c546abcb0fc71e1981f2dc92;
    stim[19] = 115'h5c600f73b93106b7585988a581d7e;
    stim[20] = 115'h5cac4b059d15015ae3925cc199623;
    stim[21] = 115'h54a5ff7da285309f83c1df4c6acaf;
    stim[22] = 115'h51b52b815018b4e69294ea91477d1;
    stim[23] = 115'h47b1ff69effbf27d6d10eafc286b2;
    stim[24] = 115'h4a6b14aca4d7c1772d4dcc9058f8e;
    stim[25] = 115'h5fa3c1d8be872cf6f0d2ad406df63;
    stim[26] = 115'h472e2100601118fbabbd608eb73d9;
    stim[27] = 115'h5839f79434466c0623f7c325a0e34;
    stim[28] = 115'h41ef236df21edd93488573c9e1bb7;
    stim[29] = 115'h4662c64cdc7b288edcd5e251cdbae;
    stim[30] = 115'h7497477d2171f63d20a15d81216e6;
    stim[31] = 115'h67c216dc2bdeb4302ddcf602f7279;
    stim[32] = 115'h5a204a39ec98d10992a5985571366;
    stim[33] = 115'h5fadf75fa7354a55405db69e0978e;
    stim[34] = 115'h7d11951b4885598a020fa9055b2bf;
    stim[35] = 115'h7f38d2fc1c8e99df293f1a6a5d2b0;
    stim[36] = 115'h6973321d6bece90a1869070937322;
    stim[37] = 115'h62f3a344ef601c5de24ff6bd2dc90;
    stim[38] = 115'h5f1a159c5ade350e9cfad8390c6d1;
    stim[39] = 115'h769896a77eca8785588f5b332ebf6;
    stim[40] = 115'h44a49ddf46347beb10009003729b2;
    stim[41] = 115'h77a378bf142be91d17448914ddcc3;
    stim[42] = 115'h7560090332a3800695782b3422679;
    stim[43] = 115'h743c268ad17b207be6b001cae8425;
    stim[44] = 115'h5e449e6ec576313f3be04541a3780;
    stim[45] = 115'h7261e13a86fd71cc555c68cda710d;
    stim[46] = 115'h48a316c710b6b82b8b86298bdff4b;
    stim[47] = 115'h5912bc04610f79edc19b64598138d;
    stim[48] = 115'h423335516dda0baae70033099d0f6;
    stim[49] = 115'h713c1abafb6bf85a002d62bff2b86;
    stim[50] = 115'h58f73eff848e48b6b0a907afe5660;
    stim[51] = 115'h42fc9a6ed1490b19738c95dfa0c3e;
    stim[52] = 115'h5ff023bb4891eca409db82aa814e3;
    stim[53] = 115'h427172da446482a5ffee0aff9ebde;
    stim[54] = 115'h431fd35e5a1a2e9d4ed8c43452300;
    stim[55] = 115'h4b98c1b276731e524606231bf1adc;
    stim[56] = 115'h4fb2c1983a07aea58bd9283b4f2c6;
    stim[57] = 115'h5147ae2a8be6df1b6dc391027a4e1;
    stim[58] = 115'h41b668438bbe38f71a2505a64daf1;
    stim[59] = 115'h4f15cfc2d854f8e3bd82cee96a8f6;
    stim[60] = 115'h57d5fbcd9b06e6a39cf72caed91cf;
    stim[61] = 115'h43091f2356d09116c32ae2ed8ffa8;
    stim[62] = 115'h7531f434b9104839d412046c80adc;
    stim[63] = 115'h4b17b1bb413169e25c156f7494ebd;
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
      expv[0] = 45'h07fc00000850;
      expv[1] = 45'h07fc00000860;
      expv[2] = 45'h17fc0000084e;
      expv[3] = 45'h07fc00000866;
      expv[4] = 45'h17fc00000068;
      expv[5] = 45'h17fc00000856;
      expv[6] = 45'h07fc00000858;
      expv[7] = 45'h17fc0000004e;
      expv[8] = 45'h07fc00000068;
      expv[9] = 45'h17fc0000007e;
      expv[10] = 45'h17fc00000856;
      expv[11] = 45'h17fc00000846;
      expv[12] = 45'h17fc0000087e;
      expv[13] = 45'h07fc00000858;
      expv[14] = 45'h07fc00000866;
      expv[15] = 45'h07fc00000868;
      expv[16] = 45'h17fc00000876;
      expv[17] = 45'h07fc00000860;
      expv[18] = 45'h17fc00000848;
      expv[19] = 45'h17fc0000087e;
      expv[20] = 45'h17fc00000850;
      expv[21] = 45'h17fc00000856;
      expv[22] = 45'h07fc00000868;
      expv[23] = 45'h17fc00000858;
      expv[24] = 45'h17fc00000046;
      expv[25] = 45'h17fc00000070;
      expv[26] = 45'h07fc0000006e;
      expv[27] = 45'h07fc00000858;
      expv[28] = 45'h17fc00000858;
      expv[29] = 45'h17fc00000856;
      expv[30] = 45'h17fc00000870;
      expv[31] = 45'h0af7ad0c10fe;
      expv[32] = 45'h17fc00000070;
      expv[33] = 45'h17fc00000846;
      expv[34] = 45'h17fc0000005e;
      expv[35] = 45'h07fc00000058;
      expv[36] = 45'h17fc00000050;
      expv[37] = 45'h07fc00000848;
      expv[38] = 45'h07fc00000868;
      expv[39] = 45'h17fc00000878;
      expv[40] = 45'h17fc00000858;
      expv[41] = 45'h17fc00000860;
      expv[42] = 45'h07fc0000087e;
      expv[43] = 45'h07fc00000850;
      expv[44] = 45'h07fc00000840;
      expv[45] = 45'h07fc00000046;
      expv[46] = 45'h17fc00000066;
      expv[47] = 45'h07fc00000046;
      expv[48] = 45'h17fc00000078;
      expv[49] = 45'h17fc00000840;
      expv[50] = 45'h07fc00000870;
      expv[51] = 45'h17fc0000085e;
      expv[52] = 45'h17fc00000870;
      expv[53] = 45'h17fc0000086e;
      expv[54] = 45'h07fc00000040;
      expv[55] = 45'h07fc0000086e;
      expv[56] = 45'h17fc00000060;
      expv[57] = 45'h07fc00000870;
      expv[58] = 45'h07fc00000878;
      expv[59] = 45'h17fc00000878;
      expv[60] = 45'h17fc00000066;
      expv[61] = 45'h07fc00000056;
      expv[62] = 45'h07fc0000086e;
      expv[63] = 45'h07fc0000085e;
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
