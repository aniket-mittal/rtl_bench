// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 33;
  localparam OW = 27;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_rf_ram_if dut (
    .i_clk(clk),
    .i_rst(in_vec[32:32]),
    .i_wreq(in_vec[31:31]),
    .i_rreq(in_vec[30:30]),
    .i_wreg0(in_vec[29:24]),
    .i_wreg1(in_vec[23:18]),
    .i_wen0(in_vec[17:17]),
    .i_wen1(in_vec[16:16]),
    .i_wdata0(in_vec[15:15]),
    .i_wdata1(in_vec[14:14]),
    .i_rreg0(in_vec[13:8]),
    .i_rreg1(in_vec[7:2]),
    .i_rdata(in_vec[1:0]),
    .o_ready(out_vec[26:26]),
    .o_rdata0(out_vec[25:25]),
    .o_rdata1(out_vec[24:24]),
    .o_waddr(out_vec[23:14]),
    .o_wdata(out_vec[13:12]),
    .o_wen(out_vec[11:11]),
    .o_raddr(out_vec[10:1]),
    .o_ren(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 33'h15caecde7;
    stim[1] = 33'h1835e7d5d;
    stim[2] = 33'h01c235222;
    stim[3] = 33'h0a35d250e;
    stim[4] = 33'h09c3436cb;
    stim[5] = 33'h0731c6532;
    stim[6] = 33'h095402990;
    stim[7] = 33'h04d3f6608;
    stim[8] = 33'h09fc9ef72;
    stim[9] = 33'h0c33e54b6;
    stim[10] = 33'h060c2cbb6;
    stim[11] = 33'h0512a62f7;
    stim[12] = 33'h0e900dd0f;
    stim[13] = 33'h0f440a056;
    stim[14] = 33'h0d55bd04c;
    stim[15] = 33'h0dcbb6f5d;
    stim[16] = 33'h08ca7097f;
    stim[17] = 33'h0ef051fb7;
    stim[18] = 33'h056dabea8;
    stim[19] = 33'h0eb3bcc7e;
    stim[20] = 33'h05cd03e5c;
    stim[21] = 33'h0ba10adca;
    stim[22] = 33'h0498a1c12;
    stim[23] = 33'h0110b8bae;
    stim[24] = 33'h0e70d1c3f;
    stim[25] = 33'h067a9c3f7;
    stim[26] = 33'h05bb2e9ff;
    stim[27] = 33'h0512f3eda;
    stim[28] = 33'h024b0da7a;
    stim[29] = 33'h0cceee037;
    stim[30] = 33'h0f4deea1e;
    stim[31] = 33'h0c503e02c;
    stim[32] = 33'h01ece35e6;
    stim[33] = 33'h0a9cc161f;
    stim[34] = 33'h0a3c178a2;
    stim[35] = 33'h04ab61ef3;
    stim[36] = 33'h088890624;
    stim[37] = 33'h051e37924;
    stim[38] = 33'h0dc579b0e;
    stim[39] = 33'h040ef6726;
    stim[40] = 33'h036825cd5;
    stim[41] = 33'h020c1db0e;
    stim[42] = 33'h01907ec6f;
    stim[43] = 33'h075bc990b;
    stim[44] = 33'h0075d6446;
    stim[45] = 33'h099e6fb6a;
    stim[46] = 33'h012fcc1ac;
    stim[47] = 33'h0c3648ef2;
    stim[48] = 33'h0277a5589;
    stim[49] = 33'h0420afde0;
    stim[50] = 33'h08a7e0c95;
    stim[51] = 33'h0b30b41e6;
    stim[52] = 33'h0c7b2eb9c;
    stim[53] = 33'h06937d122;
    stim[54] = 33'h08f076355;
    stim[55] = 33'h1de58961c;
    stim[56] = 33'h064105503;
    stim[57] = 33'h0807953b1;
    stim[58] = 33'h06d1f8164;
    stim[59] = 33'h16b72e62f;
    stim[60] = 33'h0a6d925a8;
    stim[61] = 33'h0d5bef5cf;
    stim[62] = 33'h0a5ea2b56;
    stim[63] = 33'h0a3793d3d;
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
      expv[0] = 27'hxxxxxxx;
      expv[1] = 27'hx0fxxa0;
      expv[2] = 27'hx739240;
      expv[3] = 27'hx5fbx60;
      expv[4] = 27'h573c6c2;
      expv[5] = 27'h3cfc4a2;
      expv[6] = 27'h5578521;
      expv[7] = 27'h537c4c3;
      expv[8] = 27'h57f85e1;
      expv[9] = 27'h50fe283;
      expv[10] = 27'h183d163;
      expv[11] = 27'h547a441;
      expv[12] = 27'h5a793a1;
      expv[13] = 27'h5d3e403;
      expv[14] = 27'h557f203;
      expv[15] = 27'h573f5e3;
      expv[16] = 27'h533d123;
      expv[17] = 27'h5bfc3e3;
      expv[18] = 27'h15bc7c3;
      expv[19] = 27'h5afa181;
      expv[20] = 27'h573f7c3;
      expv[21] = 27'h5eb95a1;
      expv[22] = 27'h527e383;
      expv[23] = 27'h1479161;
      expv[24] = 27'h50f89e1;
      expv[25] = 27'h39fd063;
      expv[26] = 27'h76fa521;
      expv[27] = 27'h547b7c1;
      expv[28] = 27'h5939341;
      expv[29] = 27'h5ef99a1;
      expv[30] = 27'h6d3fd43;
      expv[31] = 27'h717f403;
      expv[32] = 27'h57bf6a3;
      expv[33] = 27'h5cff0e3;
      expv[34] = 27'h68fc703;
      expv[35] = 27'h32bc3c3;
      expv[36] = 27'h52380c1;
      expv[37] = 27'h547c723;
      expv[38] = 27'h5738361;
      expv[39] = 27'h503e4e3;
      expv[40] = 27'h5db9381;
      expv[41] = 27'h5c3a061;
      expv[42] = 27'h167e583;
      expv[43] = 27'h3bff843;
      expv[44] = 27'h21fb481;
      expv[45] = 27'h7e79341;
      expv[46] = 27'h04be823;
      expv[47] = 27'h667f783;
      expv[48] = 27'h19ff2a3;
      expv[49] = 27'h60bd703;
      expv[50] = 27'h52ba981;
      expv[51] = 27'h4cfd023;
      expv[52] = 27'h41fc563;
      expv[53] = 27'h0a7e223;
      expv[54] = 27'h43fb461;
      expv[55] = 27'h47bd2c3;
      expv[56] = 27'h093a2a0;
      expv[57] = 27'h4039261;
      expv[58] = 27'h4b7c023;
      expv[59] = 27'h0afa4c1;
      expv[60] = 27'h49bb4a0;
      expv[61] = 27'h457d6a2;
      expv[62] = 27'h497e563;
      expv[63] = 27'h48fd7a3;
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
