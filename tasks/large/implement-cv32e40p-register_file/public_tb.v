// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 98;
  localparam OW = 96;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_register_file dut (
    .clk(clk),
    .rst_n(in_vec[97:97]),
    .scan_cg_en_i(in_vec[96:96]),
    .raddr_a_i(in_vec[95:90]),
    .raddr_b_i(in_vec[89:84]),
    .raddr_c_i(in_vec[83:78]),
    .waddr_a_i(in_vec[77:72]),
    .wdata_a_i(in_vec[71:40]),
    .we_a_i(in_vec[39:39]),
    .waddr_b_i(in_vec[38:33]),
    .wdata_b_i(in_vec[32:1]),
    .we_b_i(in_vec[0:0]),
    .rdata_a_o(out_vec[95:64]),
    .rdata_b_o(out_vec[63:32]),
    .rdata_c_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 98'h063bf1a633243b3659a98e3f6;
    stim[1] = 98'h18cd4987201a74a01c9d1de0d;
    stim[2] = 98'h3891d8cddec6e8acfc5f3695e;
    stim[3] = 98'h287301ddf9d696490cd1d5ce6;
    stim[4] = 98'h2a2184bcafa876f4008770345;
    stim[5] = 98'h3e98265f04aafed92a4d13fc3;
    stim[6] = 98'h281951abea433fa5a46c4abaf;
    stim[7] = 98'h3b45f1236cb1d6b2ba736b04a;
    stim[8] = 98'h33077c5d6fec4ecc65ce7158c;
    stim[9] = 98'h39528f30d7d34df64c45869ba;
    stim[10] = 98'h3c6e260581dba5948af38851d;
    stim[11] = 98'h2918088b325ee9e09c85bffca;
    stim[12] = 98'h3b85ceb08411aaf059ba3f026;
    stim[13] = 98'h3f0656c7e148a15483e08b698;
    stim[14] = 98'h352c0a1e9e53030439c7ff5e1;
    stim[15] = 98'h27f49960aa08c480481c7efef;
    stim[16] = 98'h3e1f147e5be4fab01ef467362;
    stim[17] = 98'h3e2b903bc141d6707d8820435;
    stim[18] = 98'h35a6507468ca86df0276a3b8e;
    stim[19] = 98'h39bd60ae4909e649ba67be3bd;
    stim[20] = 98'h292a0f1447abe0ec7929401bd;
    stim[21] = 98'h24e2be8b289b7291989862ec8;
    stim[22] = 98'h27e3136af69dfc1de18009800;
    stim[23] = 98'h322763143ac913248db5be575;
    stim[24] = 98'h3399ee5018b01ca746829592a;
    stim[25] = 98'h2b8fc125da34d35037e33d97b;
    stim[26] = 98'h29101f23c2185e45460540454;
    stim[27] = 98'h309d6a91bdc264849bd3c5b77;
    stim[28] = 98'h227cf9e52710d1ab5aa8c6801;
    stim[29] = 98'h3f5d280ca9ed9912091a2b594;
    stim[30] = 98'h317efd361109aedb666bf9177;
    stim[31] = 98'h2334884ce0f0c4860b382638b;
    stim[32] = 98'h37caba7d2350c49667665290e;
    stim[33] = 98'h3bad5408c88b52e6d2334563f;
    stim[34] = 98'h28a5d21fec8b311689ce477bf;
    stim[35] = 98'h23a6445f71792ff4eca2aa0f2;
    stim[36] = 98'h3ae90f85e16c54bee2520aa47;
    stim[37] = 98'h24dc74febbc34ea3401cb191f;
    stim[38] = 98'h3aa288af9c1f9b53e3531efe7;
    stim[39] = 98'h2d0503a511f7b6846ab71f9f9;
    stim[40] = 98'h269b6e5f180fd845e2aeb0700;
    stim[41] = 98'h3d4f2b7aa32d92be3ff33da0b;
    stim[42] = 98'h3b1cafb4d0cc9418324345a6f;
    stim[43] = 98'h3ea97045a8ec4d0725f3fc44e;
    stim[44] = 98'h3c26674b8be7a826bd045efae;
    stim[45] = 98'h3d66b8322790f7870b1b7414d;
    stim[46] = 98'h32f93e1d734eff7063cad146f;
    stim[47] = 98'h35ab5b2d58229d2b32ab40c12;
    stim[48] = 98'h2200da1b5a9bb4ec1a3cb4566;
    stim[49] = 98'h34ada89c79d18ef7b0f25fe55;
    stim[50] = 98'h34c8d7de448433229fd16c2f0;
    stim[51] = 98'h397a877d7501e7061f50cb83e;
    stim[52] = 98'h236f987a9530d5f6e73ba2d43;
    stim[53] = 98'h3ae000df3d7bc55639f1ed11a;
    stim[54] = 98'h05b5cf9ad327a247c3d24dbd5;
    stim[55] = 98'h2397f6268ec822b362b51ab8a;
    stim[56] = 98'h266be241dd7897b57c6cfc1f7;
    stim[57] = 98'h204be44d16fdc093b2c9d87ef;
    stim[58] = 98'h2696a10b468e55fec11730af7;
    stim[59] = 98'h39e60579e26608e2347c9d54f;
    stim[60] = 98'h38cf2289975695b3738f08193;
    stim[61] = 98'h2dda9b8cbc3bc1dce8646f4c4;
    stim[62] = 98'h2f80ce33a15230dc19c9da690;
    stim[63] = 98'h28fb891d5788129b4c7dae828;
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
      expv[0] = 96'h000000000000000000000000;
      expv[1] = 96'h000000000000000000000000;
      expv[2] = 96'h000000000000000000000000;
      expv[3] = 96'h000000000000000000000000;
      expv[4] = 96'h000000000000000000000000;
      expv[5] = 96'h000000000000000000000000;
      expv[6] = 96'h000000000000000000000000;
      expv[7] = 96'h000000000000000000000000;
      expv[8] = 96'hddec6e8a0000000000000000;
      expv[9] = 96'h000000000000000000000000;
      expv[10] = 96'h000000000000000052689fe1;
      expv[11] = 96'h000000000000000000000000;
      expv[12] = 96'h00000000d6fec4ec00000000;
      expv[13] = 96'h000000000000000000000000;
      expv[14] = 96'h000000000000000000000000;
      expv[15] = 96'h000000000000000000000000;
      expv[16] = 96'h0000000000000000d6fec4ec;
      expv[17] = 96'h000000000000000000000000;
      expv[18] = 96'h000000000000000000000000;
      expv[19] = 96'h000000000000000000000000;
      expv[20] = 96'h0000000000000000ec41021a;
      expv[21] = 96'h000000000000000000000000;
      expv[22] = 96'h000000000000000000000000;
      expv[23] = 96'h000000000000000000000000;
      expv[24] = 96'h000000000000000000000000;
      expv[25] = 96'h000000000000000000000000;
      expv[26] = 96'h0000000000000000468ca86d;
      expv[27] = 96'h40e3f7f7df9d696400000000;
      expv[28] = 96'h52689fe10000000000000000;
      expv[29] = 96'h00000000df9d6964e4909e64;
      expv[30] = 96'hd6fec4ec0000000000000000;
      expv[31] = 96'hddec6e8a0000000000000000;
      expv[32] = 96'h00000000e4909e6400000000;
      expv[33] = 96'h000000000000000000000000;
      expv[34] = 96'h000000000000000000000000;
      expv[35] = 96'h000000000000000000000000;
      expv[36] = 96'h0000000000000000ec41021a;
      expv[37] = 96'h61109aed00000000df9d6964;
      expv[38] = 96'h000000000000000000000000;
      expv[39] = 96'h00000000d6fec4ec00000000;
      expv[40] = 96'h00e58c8f335fc8bb335fc8bb;
      expv[41] = 96'h0000000000000000e4909e64;
      expv[42] = 96'h000000000000000000000000;
      expv[43] = 96'h000000000000000000000000;
      expv[44] = 96'h000000000000000000000000;
      expv[45] = 96'h000000000000000000000000;
      expv[46] = 96'h000000000000000000000000;
      expv[47] = 96'h000000000000000000000000;
      expv[48] = 96'h000000000000000000000000;
      expv[49] = 96'h000000000000000000000000;
      expv[50] = 96'h61109aed0000000000000000;
      expv[51] = 96'h000000000000000000000000;
      expv[52] = 96'hd33df1de0000000000000000;
      expv[53] = 96'h000000000000000000000000;
      expv[54] = 96'h000000000000000000000000;
      expv[55] = 96'h000000000000000000000000;
      expv[56] = 96'h000000000000000000000000;
      expv[57] = 96'h000000000000000000000000;
      expv[58] = 96'h000000000000000000000000;
      expv[59] = 96'h000000000000000000000000;
      expv[60] = 96'h000000000000000000000000;
      expv[61] = 96'h000000000000000000000000;
      expv[62] = 96'h000000000000000000000000;
      expv[63] = 96'h000000000000000000000000;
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
