// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 104;
  localparam OW = 39;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_id_queue dut (
    .clk_i(clk),
    .rst_ni(in_vec[103:103]),
    .clr_i(in_vec[102:102]),
    .inp_id_i(in_vec[101:101]),
    .inp_data_i(in_vec[100:69]),
    .inp_req_i(in_vec[68:68]),
    .exists_data_i(in_vec[67:36]),
    .exists_mask_i(in_vec[35:4]),
    .exists_req_i(in_vec[3:3]),
    .oup_id_i(in_vec[2:2]),
    .oup_pop_i(in_vec[1:1]),
    .oup_req_i(in_vec[0:0]),
    .inp_gnt_o(out_vec[38:38]),
    .exists_o(out_vec[37:37]),
    .exists_gnt_o(out_vec[36:36]),
    .oup_data_o(out_vec[35:4]),
    .oup_data_valid_o(out_vec[3:3]),
    .oup_gnt_o(out_vec[2:2]),
    .full_o(out_vec[1:1]),
    .empty_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 104'h5cd0ec992efbb1753c7170ab3c;
    stim[1] = 104'h6fd201764294457a8e63674136;
    stim[2] = 104'hfc2126eba651550a59e7d37702;
    stim[3] = 104'h1984f5c2da84a933721f85a64a;
    stim[4] = 104'hbc4c26cc40fdc781eca455d577;
    stim[5] = 104'hfc72cef62c621ecd3fa7514657;
    stim[6] = 104'hbc242dd963b19330c5a092e250;
    stim[7] = 104'h8dd09d4d7dc9ceb620eaf2561e;
    stim[8] = 104'he4a040195489b76a12557877db;
    stim[9] = 104'h6679444d3c8776dad69608ddf6;
    stim[10] = 104'hee1db6168b77b9c0a49002db6b;
    stim[11] = 104'h93d86171e8203e98b236883ae3;
    stim[12] = 104'ha1ed0447cebd5eac746e1d2900;
    stim[13] = 104'ha41feceea452ef517fe06b49c6;
    stim[14] = 104'ha1ed2d770de4bc8d6b463928bc;
    stim[15] = 104'hb95a43c37db62197c937144dae;
    stim[16] = 104'hef19a6d27486aaba0a69cb4323;
    stim[17] = 104'hcbc25d9798322aec98d3a805b2;
    stim[18] = 104'h8981ea20667be99b6c5f1b02fc;
    stim[19] = 104'h9801f0b7a15887386b0624e675;
    stim[20] = 104'he83d8cb54395bdbbb64211d527;
    stim[21] = 104'h8a8b3be93693c781b4bf70edf7;
    stim[22] = 104'he801f1ad387142881b5ca56e3a;
    stim[23] = 104'he10c6bd7fa1868f43aed8ef8b8;
    stim[24] = 104'hbadba5bcc885b475563533cb1b;
    stim[25] = 104'hab953ab653cf462c8127459d56;
    stim[26] = 104'habaf5f097e7c6c975eb561694b;
    stim[27] = 104'hf0af7d93012f8f8df1fa46d068;
    stim[28] = 104'h8f0d6dbbb9cbc5ed798137b4d2;
    stim[29] = 104'h9814c8493ea74d1dd338ee52e0;
    stim[30] = 104'hd7aab411c8a1e7a58bf1d2dd07;
    stim[31] = 104'h9746228d3558cd3d43adb82e6d;
    stim[32] = 104'h9304d31721ff35ffeb3835a025;
    stim[33] = 104'hde3d2ae29d81147457842999f1;
    stim[34] = 104'hcf177200fc6eae96a93c0a665b;
    stim[35] = 104'h8519e1c019a8a4ed4d1aafb3ee;
    stim[36] = 104'he1df4cc95df379bc9b769502ad;
    stim[37] = 104'h8f5047d9964fde9ca5fcc7ea8e;
    stim[38] = 104'ha7cdc005a7adc4056791f8cfb1;
    stim[39] = 104'h87fc1374a82015535a08afc608;
    stim[40] = 104'hb308ce0603c8884493b7290974;
    stim[41] = 104'h8b44a667aa752d4d9801198196;
    stim[42] = 104'hc54524140b685841f428dca0c0;
    stim[43] = 104'ha8f4feb8917b29b1922448879f;
    stim[44] = 104'ha4d6adc50320c0afa70b4f6690;
    stim[45] = 104'hdc92dfccee1fd6909d8945845f;
    stim[46] = 104'h8235851a63b4f53a7ba6deefe5;
    stim[47] = 104'h8d3256370bd8e0473bf910cb49;
    stim[48] = 104'hba47f536e4f30a4ab5f5602683;
    stim[49] = 104'hc55467ac1c7eb73f5575e5f32f;
    stim[50] = 104'hdade7dbb15f36f2b733a8a2258;
    stim[51] = 104'ha0309d7a5a79aafa86a5729031;
    stim[52] = 104'h8df864b55c16d6aeefa4501e27;
    stim[53] = 104'hf6f0f9f86c33cf1158a71e5d2a;
    stim[54] = 104'h9b187cfd56a6a91309804ff8ac;
    stim[55] = 104'hb186511421e5e82a3016bd824f;
    stim[56] = 104'ha0e44354b74126775becf4a1fa;
    stim[57] = 104'hf9985fb667b84f0683d57ea42f;
    stim[58] = 104'h3dd90618b2c729f8412e6b9b5a;
    stim[59] = 104'ha70f49c461442edf7d2b8889a0;
    stim[60] = 104'haf5af9a788110574d123cb5c3b;
    stim[61] = 104'haae5f0f92aee32e5de18128f4a;
    stim[62] = 104'hd14d3e59b71bbfefd132f0fb90;
    stim[63] = 104'hf05fd05b81e27f577b8f87252f;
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
      expv[0] = 39'h5000000001;
      expv[1] = 39'h4000000001;
      expv[2] = 39'h4000000001;
      expv[3] = 39'h5000000001;
      expv[4] = 39'h4000000005;
      expv[5] = 39'h4000000005;
      expv[6] = 39'h4000000001;
      expv[7] = 39'h5000000001;
      expv[8] = 39'h16e84ea6be;
      expv[9] = 39'h4000000001;
      expv[10] = 39'h5000000005;
      expv[11] = 39'h4000000005;
      expv[12] = 39'h4000000001;
      expv[13] = 39'h4000000001;
      expv[14] = 39'h5000000001;
      expv[15] = 39'h5000000001;
      expv[16] = 39'h0000000006;
      expv[17] = 39'h4000000001;
      expv[18] = 39'h5000000001;
      expv[19] = 39'h4000000005;
      expv[20] = 39'h4000000005;
      expv[21] = 39'h4000000001;
      expv[22] = 39'h1000000002;
      expv[23] = 39'h5000000001;
      expv[24] = 39'h5000000005;
      expv[25] = 39'h4000000001;
      expv[26] = 39'h1000000006;
      expv[27] = 39'h1000000002;
      expv[28] = 39'h4000000001;
      expv[29] = 39'h0000000002;
      expv[30] = 39'h0000000006;
      expv[31] = 39'h5000000001;
      expv[32] = 39'h0000000006;
      expv[33] = 39'h0ba311469e;
      expv[34] = 39'h5000000001;
      expv[35] = 39'h5000000001;
      expv[36] = 39'h1000000006;
      expv[37] = 39'h5000000001;
      expv[38] = 39'h07a823ecce;
      expv[39] = 39'h1000000002;
      expv[40] = 39'h0000000002;
      expv[41] = 39'h0000000002;
      expv[42] = 39'h0000000002;
      expv[43] = 39'h5000000001;
      expv[44] = 39'h0000000002;
      expv[45] = 39'h147a7f5c4e;
      expv[46] = 39'h4000000005;
      expv[47] = 39'h5000000005;
      expv[48] = 39'h4000000005;
      expv[49] = 39'h5000000001;
      expv[50] = 39'h5000000001;
      expv[51] = 39'h4000000001;
      expv[52] = 39'h00184ebd2e;
      expv[53] = 39'h5000000001;
      expv[54] = 39'h5000000001;
      expv[55] = 39'h1000000006;
      expv[56] = 39'h1000000002;
      expv[57] = 39'h1000000006;
      expv[58] = 39'h5000000001;
      expv[59] = 39'h4000000001;
      expv[60] = 39'h5000000005;
      expv[61] = 39'h5000000001;
      expv[62] = 39'h4000000001;
      expv[63] = 39'h5000000005;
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
