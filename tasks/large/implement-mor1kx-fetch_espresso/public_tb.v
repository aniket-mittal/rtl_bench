// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 106;
  localparam OW = 143;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_fetch_espresso dut (
    .clk(clk),
    .rst(in_vec[105:105]),
    .ibus_err_i(in_vec[104:104]),
    .ibus_ack_i(in_vec[103:103]),
    .ibus_dat_i(in_vec[102:71]),
    .padv_i(in_vec[70:70]),
    .branch_occur_i(in_vec[69:69]),
    .branch_dest_i(in_vec[68:37]),
    .du_restart_i(in_vec[36:36]),
    .du_restart_pc_i(in_vec[35:4]),
    .fetch_take_exception_branch_i(in_vec[3:3]),
    .execute_waiting_i(in_vec[2:2]),
    .du_stall_i(in_vec[1:1]),
    .stepping_i(in_vec[0:0]),
    .ibus_adr_o(out_vec[142:111]),
    .ibus_req_o(out_vec[110:110]),
    .ibus_burst_o(out_vec[109:109]),
    .decode_insn_o(out_vec[108:77]),
    .next_fetch_done_o(out_vec[76:76]),
    .fetch_rfa_adr_o(out_vec[75:71]),
    .fetch_rfb_adr_o(out_vec[70:66]),
    .pc_fetch_o(out_vec[65:34]),
    .pc_fetch_next_o(out_vec[33:2]),
    .decode_except_ibus_err_o(out_vec[1:1]),
    .fetch_advancing_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 106'h220793eb994e79b208b0c557e36;
    stim[1] = 106'h3dc4027ff1c303a6cba10c1720b;
    stim[2] = 106'h1f7eedc5d2941d870bd8baded07;
    stim[3] = 106'h0f8b462dabfe610628e42391d7a;
    stim[4] = 106'h0ba9adcd6be750115d0e9fd1b08;
    stim[5] = 106'h17afe69aa7e451952ccc064e815;
    stim[6] = 106'h1b1583027ad4935bebde1926bea;
    stim[7] = 106'h1b7ecbb4aa040a14f4698db23f7;
    stim[8] = 106'h1436668cd5147aac9772d0fb68a;
    stim[9] = 106'h03ddedcdc81b6e509df0a9ecd0c;
    stim[10] = 106'h0a32ea2022f215987885a717222;
    stim[11] = 106'h006ab9e71c01593045c2686280b;
    stim[12] = 106'h0357ffe229e9dd6b3bf2a97efc3;
    stim[13] = 106'h14d5acb67cb3a6a189f9dd10105;
    stim[14] = 106'h082809630913c150d0de629bf0a;
    stim[15] = 106'h1d3670c8b171f05aba8067a3992;
    stim[16] = 106'h0d81f7df0fd5f71f75110a9c4c5;
    stim[17] = 106'h08dccca707fc1d698e67b1e3009;
    stim[18] = 106'h0a79e8f9d59d67a32a45af9b605;
    stim[19] = 106'h0f1f33aa9d830059c30effe2dad;
    stim[20] = 106'h081e8f5020ed0a8b6788f259a01;
    stim[21] = 106'h004df99cd1ccb20bd0cfcaf2e69;
    stim[22] = 106'h00041d6eddde24a85ea7ba6eeee;
    stim[23] = 106'h01637ce533eca668a72320228f6;
    stim[24] = 106'h02eefc17d7ec3305cc3815af1ac;
    stim[25] = 106'h1d07d600470bdf0f687d1b10bc0;
    stim[26] = 106'h00d52f251f9b8b71f057eb7dd7e;
    stim[27] = 106'h0570b52e8b7a39c2b81923a0827;
    stim[28] = 106'h0cb72118f30082bb8d46562bafa;
    stim[29] = 106'h1339990715763c617c31146595e;
    stim[30] = 106'h0efd4e6fe08387a81b54304c031;
    stim[31] = 106'h17acc4dae38bf6c7b84b29eae0e;
    stim[32] = 106'h3cb00ba8c29f112b3c4944baec0;
    stim[33] = 106'h19a6386942a833e486534bd89d0;
    stim[34] = 106'h0f476232f24ce2549d9a5a1d06d;
    stim[35] = 106'h1b50ad6d084fd70289fce432ea1;
    stim[36] = 106'h1a0575c2db0b129e162c9c87968;
    stim[37] = 106'h08dc70aed4b1befeb102920a180;
    stim[38] = 106'h04df7914763e848858a5c397b7d;
    stim[39] = 106'h197de334cc8321e93a0f64e84b5;
    stim[40] = 106'h0044872c84c2a767ab77b87e050;
    stim[41] = 106'h132d1a36dbb10c47ab059fe7d55;
    stim[42] = 106'h0e270373db7c06eef77de7eda58;
    stim[43] = 106'h144134cfc65deecab147a9b7204;
    stim[44] = 106'h069ab36a47f1d000c9747b68eb1;
    stim[45] = 106'h129ec54ad8468b039da61042ef8;
    stim[46] = 106'h1c04b3a7c6de213fa6ada72fbb5;
    stim[47] = 106'h1c85a1a8f686f482ab95d18497f;
    stim[48] = 106'h1baa758089aecf8c77a7942c183;
    stim[49] = 106'h095828f953feb5a57d01dd698d3;
    stim[50] = 106'h079d41b43a21312c1a7c7695584;
    stim[51] = 106'h01222182ebfc951b81b10a2a8d9;
    stim[52] = 106'h1b89470b2494dea32d2d3cb42ce;
    stim[53] = 106'h1caca87fa69cfe9f49d1a590f2b;
    stim[54] = 106'h11db56f60f3fcb39ac6bdc6ffa5;
    stim[55] = 106'h0873f13810d1afc22904254b500;
    stim[56] = 106'h1c4ef16e30c20bc3369b7aba7ab;
    stim[57] = 106'h0d60e35f4f07a7a5d29698b1618;
    stim[58] = 106'h0ce272fa9bb8eb9f64210dab8fa;
    stim[59] = 106'h1ad82931676e54a955c118c0f8e;
    stim[60] = 106'h1f2463de40baa303075a88a9345;
    stim[61] = 106'h044d016a207271fad3c30ea141f;
    stim[62] = 106'h08aa45379f5b32a144795baca28;
    stim[63] = 106'h03e874cce1ff17178400903aaff;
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
      expv[0] = 143'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 143'h000000804280000000000000040000000410;
      expv[2] = 143'h000000804280000000000000040000000410;
      expv[3] = 143'h6c5d6f68428000001edf62eb7b4362eb7b51;
      expv[4] = 143'h7f98418a428000000463fcc20c53fcc20c60;
      expv[5] = 143'h074fe8d8428000001adc3a7f46c03a7f46d1;
      expv[6] = 143'h7914654b0ea6b735aadfc8a32a5bc8a32a68;
      expv[7] = 143'h6f0c935f42800000183378649afb78649b09;
      expv[8] = 143'h6f0c935f028000000cbb78649afb78649b08;
      expv[9] = 143'h39687db4428000001cb9cb43eda1cb43edb1;
      expv[10] = 143'h7854f668428000000cbbc2a7b343c2a7b350;
      expv[11] = 143'h7854f66a028000001ea3c2a7b353c2a7b361;
      expv[12] = 143'h61343140428000000ea309a18a0309a18a10;
      expv[13] = 143'h7954bf7e428000000ea3caa5fbf3caa5fc00;
      expv[14] = 143'h7cee880848cba8809ea3e7744043e7744053;
      expv[15] = 143'h44f054344280000010962782a1a22782a1b0;
      expv[16] = 143'h44f0543402800000170e2782a1a22782a1b1;
      expv[17] = 143'h08854e2654d9c322c70c442a7130442a7140;
      expv[18] = 143'h7f075a63c2800000070ff83ad31ff83ad32c;
      expv[19] = 143'h7f075a65c28000001e8ff83ad32ff83ad33d;
      expv[20] = 143'h077ff16d428000001e8c3bff8b683bff8b79;
      expv[21] = 143'h44792cd04280000018f623c9668223c96691;
      expv[22] = 143'h732c82f44280000008f7996417a3996417b0;
      expv[23] = 143'h77892a17c280000008f7bc4950bfbc4950cc;
      expv[24] = 143'h11901147c280000008f48c808a3c8c808a4c;
      expv[25] = 143'h7b0cc1734280000008f7d8660b9bd8660ba8;
      expv[26] = 143'h42f7c3da0280000008f617be1ed217be1ee0;
      expv[27] = 143'h66e2dc7c4280000008f73716e3e33716e3f0;
      expv[28] = 143'h66e2dc7c4280000008f73716e3e33716e3f0;
      expv[29] = 143'h232b15d7c280000012111958aebd1958aecd;
      expv[30] = 143'h5d8f185f428000001212ec78c2faec78c309;
      expv[31] = 143'h2a182601c280000014e550c1300d50c1301d;
      expv[32] = 143'h62fdb1ee4280000004e717ed8f7317ed8f80;
      expv[33] = 143'h000000804280000000000000040000000410;
      expv[34] = 143'h000000800280000013840000040000000413;
      expv[35] = 143'h4d2d0e834280000006226968741a69687428;
      expv[36] = 143'h7e721975428000001ad7f390cbabf390cbbb;
      expv[37] = 143'h42c4a785c2800000075e16253c2e16253c3c;
      expv[38] = 143'h0149050c4280000017080a4828600a482871;
      expv[39] = 143'h0fa122164280000007087d0910b07d0910c0;
      expv[40] = 143'h0fa12216428000001e307d0910b07d0910c3;
      expv[41] = 143'h3bdc3f02c5f78cd32e31dee1f815dee1f824;
      expv[42] = 143'h02cff3eac5f78cd33e30167f9f54167f9f67;
      expv[43] = 143'h3ef3f6d2c28000000035f79fb695f79fb6a4;
      expv[44] = 143'h23d4db904280000000351ea6dc811ea6dc90;
      expv[45] = 143'h3a3db475c28000000035d1eda3add1eda3bc;
      expv[46] = 143'h53082177c2800000103698410bbe98410bcf;
      expv[47] = 143'h37884fe9989c0dcf6035bc427f4dbc427f5c;
      expv[48] = 143'h4ae8c24bc280000000365746125e5746126c;
      expv[49] = 143'h53ca160c42800000175a9e50b0629e50b071;
      expv[50] = 143'h00eeb4c6c2800000028c0775a6340775a644;
      expv[51] = 143'h00eeb4c6c2800000028c0775a6340775a644;
      expv[52] = 143'h58851546c2800000028ec428aa36c428aa44;
      expv[53] = 143'h169e5a16428000001470b4f2d0b0b4f2d0c1;
      expv[54] = 143'h68d2c879428000000473469643cb469643d8;
      expv[55] = 143'h4ff2ce6b0280000004727f96735a7f967368;
      expv[56] = 143'h0212a5a8428000001f1010952d4010952d51;
      expv[57] = 143'h3082f0cdc28000001f158417866d8417867d;
      expv[58] = 143'h41e9e974c28000000f160f4f4ba60f4f4bb4;
      expv[59] = 143'h6e3ae7d942800000172f71d73ecb71d73ed9;
      expv[60] = 143'h608c607c42800000072f046303e3046303f0;
      expv[61] = 143'h2d44549a42800000163d6a22a4d16a22a4e3;
      expv[62] = 143'h618750a0c2800000063f0c3a85070c3a8514;
      expv[63] = 143'h56cca85142800000063eb665428ab6654298;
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
