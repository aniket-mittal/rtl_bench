// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 104;
  localparam OW = 192;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_hwloop_regs dut (
    .clk(clk),
    .rst_n(in_vec[103:103]),
    .hwlp_start_data_i(in_vec[102:71]),
    .hwlp_end_data_i(in_vec[70:39]),
    .hwlp_cnt_data_i(in_vec[38:7]),
    .hwlp_we_i(in_vec[6:4]),
    .hwlp_regid_i(in_vec[3:3]),
    .valid_i(in_vec[2:2]),
    .hwlp_dec_cnt_i(in_vec[1:0]),
    .hwlp_start_addr_o(out_vec[191:128]),
    .hwlp_end_addr_o(out_vec[127:64]),
    .hwlp_counter_o(out_vec[63:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 104'h68b2e0fbe47d4aad86af08dfd7;
    stim[1] = 104'h3efdd41dc2bea79987f068c1ea;
    stim[2] = 104'h948cc956c0cf9c499610fbaae9;
    stim[3] = 104'hadbe074f912ff00207bc526e9a;
    stim[4] = 104'hedad7d197ef13c5f93ad385aed;
    stim[5] = 104'hf2a3bdc01d2a8d9f6949869926;
    stim[6] = 104'hdbf182b594724a54f00d3402e3;
    stim[7] = 104'h8427dceec4f64703f8db5bcd8a;
    stim[8] = 104'hde172b9d2368d9e0e964c977b3;
    stim[9] = 104'h8153821aca5bb68504ed9d4676;
    stim[10] = 104'hc6611f381c20fa6849ef0bb6f5;
    stim[11] = 104'hbde16bab6ca839bc4abdd4f90f;
    stim[12] = 104'hdf96328a0633d84e3343612dbd;
    stim[13] = 104'h85a8304e7b30be29134394d702;
    stim[14] = 104'ha943617d776baf5a87e8ee481d;
    stim[15] = 104'hde0faf93cbb6da4ad5a30b9411;
    stim[16] = 104'hbb664981e1bc71eead5a34d62d;
    stim[17] = 104'h272c874b8f77f8ade5ba857fbe;
    stim[18] = 104'h8ac5d0d3447107aec15964bdbe;
    stim[19] = 104'hed928aa98f28f61b970896e169;
    stim[20] = 104'he9a8a11ced6fbd5bad88a4debb;
    stim[21] = 104'hb6f1aeead79bbee49a20479231;
    stim[22] = 104'had1c9886dd243a0ec1234c6e5c;
    stim[23] = 104'h8cc6db92af935f8eaa4fd79063;
    stim[24] = 104'he9929d0cc9f761570ed5d55dde;
    stim[25] = 104'hc6efbea2361eec182e84d92335;
    stim[26] = 104'hdb5f40cb8a4954a84592d25169;
    stim[27] = 104'hb40f1669b2bcb386dca6db0746;
    stim[28] = 104'haf3cfa7dc5aae2661cced8fb5c;
    stim[29] = 104'h9c19974e70870d5a7f8584e1a1;
    stim[30] = 104'h996507b8460b7623381e9e90c3;
    stim[31] = 104'hd736850644722a8f33c7dca923;
    stim[32] = 104'ha6bf937d74c86ce363cc1338ca;
    stim[33] = 104'he2f86461d010db375f8e154f49;
    stim[34] = 104'h95c9760d1b9e405d8031b8038f;
    stim[35] = 104'h94790fe7ad454ed94036575230;
    stim[36] = 104'h8bc6f40277f95ae69337397893;
    stim[37] = 104'hb352d39ce53a457357bcf9b484;
    stim[38] = 104'h85c8dcb38973f7749a4f182813;
    stim[39] = 104'hd88dd84953cedcb724ebd5818a;
    stim[40] = 104'hdc0756aecb011f517e25101851;
    stim[41] = 104'ha1a217d6df422195a4a5d71cb7;
    stim[42] = 104'he073acd4a14dec2ff24f6bc4c4;
    stim[43] = 104'h99f0c1cf430b4a1a57faaf94b0;
    stim[44] = 104'hf07e272143bf2aedac58768640;
    stim[45] = 104'hed1308ada10573e78d7e6d92f1;
    stim[46] = 104'hf007d3ffb5f76613fd88553962;
    stim[47] = 104'ha6ddf0f8043432ece5a3e197ee;
    stim[48] = 104'h9c8d24a10fa6831e944c1fdeaa;
    stim[49] = 104'hba52c9c72d0e76f628aba80000;
    stim[50] = 104'hb814f6bcf85b383c8619b0ca6d;
    stim[51] = 104'h22ef740d1db8e61b843ac1cadc;
    stim[52] = 104'hcf6bffb45a0a75fe06ec3a53d7;
    stim[53] = 104'hc39ca62fe3e093bb8048d0b338;
    stim[54] = 104'hc5ffaacb539a327a1e7570b207;
    stim[55] = 104'hee3e6b577df66bcc35bd8ee5f2;
    stim[56] = 104'h8869f6f55e4c6ed9ca5fdcd5f5;
    stim[57] = 104'hfdbdfaefd76e8793567463b539;
    stim[58] = 104'h8cceb2fc17c1598cccf7ced17e;
    stim[59] = 104'hbe38e82bc64ba4ea93470c7ace;
    stim[60] = 104'heb37298f0a777e3794686a6bcc;
    stim[61] = 104'hf51ff31699383b6eed251364d8;
    stim[62] = 104'hcb0e4dc310af038b27e8cd3557;
    stim[63] = 104'h919b515e6a74a7c7bf6b842c06;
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
      expv[0] = 192'h000000000000000000000000000000000000000000000000;
      expv[1] = 192'h000000000000000000000000000000000000000000000000;
      expv[2] = 192'h000000000000000000000000000000000000000000000000;
      expv[3] = 192'h0000000000000000819f3890000000002c21f75500000000;
      expv[4] = 192'h5b7c0e9c00000000819f3890000000002c21f75500000000;
      expv[5] = 192'h5b7c0e9c00000000fde278bc00000000275a70b5ffffffff;
      expv[6] = 192'h5b7c0e9c00000000fde278bc3a551b3c275a70b4ffffffff;
      expv[7] = 192'h5b7c0e9c00000000fde278bc28e494a8275a70b4e01a6805;
      expv[8] = 192'h5b7c0e9c00000000fde278bc28e494a8275a70b4e01a6805;
      expv[9] = 192'h5b7c0e9cbc2e5738fde278bc46d1b3c0275a70b4e01a6805;
      expv[10] = 192'h5b7c0e9c02a70434fde278bc94b76d08275a70b309db3a8c;
      expv[11] = 192'h5b7c0e9c8cc23e70fde278bc3841f4d0275a70b393de176d;
      expv[12] = 192'h5b7c0e9c8cc23e70fde278bc3841f4d0275a70b293de176c;
      expv[13] = 192'hbf2c65148cc23e700c67b09c3841f4d0275a70b293de176b;
      expv[14] = 192'hbf2c65148cc23e700c67b09c3841f4d0275a70b293de176b;
      expv[15] = 192'h5286c2f88cc23e700c67b09c3841f4d0275a70b293de176a;
      expv[16] = 192'h5286c2f8bc1f5f240c67b09c3841f4d0275a70b293de176a;
      expv[17] = 192'h000000000000000000000000000000000000000000000000;
      expv[18] = 192'h000000000000000000000000000000000000000000000000;
      expv[19] = 192'h158ba1a40000000088e20f5c00000000ffffffff00000000;
      expv[20] = 192'h158ba1a4000000001e51ec34000000002e112dc200000000;
      expv[21] = 192'hd351423800000000dadf7ab4000000002e112dc200000000;
      expv[22] = 192'hd35142386de35dd4dadf7ab4af377dc82e112dc200000000;
      expv[23] = 192'h5a39310c6de35dd4dadf7ab4af377dc8824698dc00000000;
      expv[24] = 192'h5a39310c6de35dd4dadf7ab45f26bf1c824698dc549faf20;
      expv[25] = 192'hd3253a186de35dd4dadf7ab45f26bf1c1dabaabb549faf20;
      expv[26] = 192'hd3253a188ddf7d44dadf7ab46c3dd8301dabaabb549faf1f;
      expv[27] = 192'hd3253a188ddf7d441492a9506c3dd8308b25a4a2549faf1f;
      expv[28] = 192'hd3253a188ddf7d441492a9506c3dd8308b25a4a1b94db60e;
      expv[29] = 192'h5e79f4f88ddf7d441492a9506c3dd830399db1f6b94db60e;
      expv[30] = 192'h5e79f4f88ddf7d441492a950e10e1ab4399db1f6b94db60e;
      expv[31] = 192'h5e79f4f88ddf7d441492a950e10e1ab4399db1f6703d3d21;
      expv[32] = 192'h5e79f4f88ddf7d441492a95088e4551c399db1f6703d3d21;
      expv[33] = 192'h5e79f4f88ddf7d441492a95088e4551cc7982671703d3d21;
      expv[34] = 192'h5e79f4f88ddf7d441492a95088e4551cbf1c2a9e703d3d21;
      expv[35] = 192'h5e79f4f88ddf7d441492a95088e4551cbf1c2a9d703d3d20;
      expv[36] = 192'h5e79f4f828f21fcc1492a9505a8a9db0bf1c2a9d703d3d20;
      expv[37] = 192'h5e79f4f8178de8041492a9505a8a9db0bf1c2a9d703d3d20;
      expv[38] = 192'h5e79f4f8178de8041492a9505a8a9db0bf1c2a9d703d3d20;
      expv[39] = 192'h5e79f4f80b91b9641492a9505a8a9db0bf1c2a9d703d3d20;
      expv[40] = 192'h5e79f4f80b91b9641492a9505a8a9db0bf1c2a9d703d3d20;
      expv[41] = 192'h5e79f4f8b80ead5c1492a9505a8a9db0bf1c2a9dfc4a2030;
      expv[42] = 192'h5e79f4f843442fac1492a950be844328bf1c2a9cfc4a202f;
      expv[43] = 192'h5e79f4f843442fac1492a950be844328bf1c2a9ce49ed789;
      expv[44] = 192'h5e79f4f833e1839c1492a95086169434bf1c2a9ce49ed789;
      expv[45] = 192'h5e79f4f833e1839c1492a95086169434bf1c2a9c58b0ed0c;
      expv[46] = 192'h5e79f4f8da2611581492a950420ae7ccbf1c2a9c1afcdb25;
      expv[47] = 192'h5e79f4f8da2611581492a9506beecc24bf1c2a9cfb10aa72;
      expv[48] = 192'h5e79f4f8da261158086865d86beecc24cb47c32ffb10aa72;
      expv[49] = 192'h5e79f4f8da2611581f4d063c6beecc24cb47c32ffb10aa72;
      expv[50] = 192'h5e79f4f8da2611581f4d063c6beecc24cb47c32ffb10aa72;
      expv[51] = 192'h000000000000000000000000000000000000000000000000;
      expv[52] = 192'h000000000000000000000000000000000000000000000000;
      expv[53] = 192'h000000009ed7ff680000000000000000ffffffff0dd874a7;
      expv[54] = 192'h87394c5c9ed7ff68c7c1277400000000ffffffff0dd874a7;
      expv[55] = 192'h87394c5c9ed7ff68c7c1277400000000fffffffe0dd874a6;
      expv[56] = 192'h87394c5cdc7cd6acc7c12774fbecd798fffffffe6b7b1dcb;
      expv[57] = 192'h87394c5c10d3ede8c7c12774bc98ddb0fffffffe94bfb9ab;
      expv[58] = 192'hfb7bf5dc10d3ede8aedd0f24bc98ddb0fffffffe94bfb9ab;
      expv[59] = 192'h199d65f810d3ede82f82b318bc98ddb099ef9da294bfb9ab;
      expv[60] = 192'h199d65f810d3ede82f82b318bc98ddb0268e18f594bfb9ab;
      expv[61] = 192'h199d65f810d3ede82f82b318bc98ddb028d0d4d794bfb9ab;
      expv[62] = 192'hea3fe62c10d3ede82f82b318bc98ddb0da4a26c994bfb9ab;
      expv[63] = 192'hea3fe62c961c9b842f82b318bc98ddb0da4a26c84fd19a6a;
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
