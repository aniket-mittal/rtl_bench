// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 74;
  localparam OW = 39;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_prefetch_controller dut (
    .clk(clk),
    .rst_n(in_vec[73:73]),
    .req_i(in_vec[72:72]),
    .branch_i(in_vec[71:71]),
    .branch_addr_i(in_vec[70:39]),
    .hwlp_jump_i(in_vec[38:38]),
    .hwlp_target_i(in_vec[37:6]),
    .trans_ready_i(in_vec[5:5]),
    .resp_valid_i(in_vec[4:4]),
    .fetch_ready_i(in_vec[3:3]),
    .fifo_cnt_i(in_vec[2:1]),
    .fifo_empty_i(in_vec[0:0]),
    .busy_o(out_vec[38:38]),
    .trans_valid_o(out_vec[37:37]),
    .trans_addr_o(out_vec[36:5]),
    .fetch_valid_o(out_vec[4:4]),
    .fifo_push_o(out_vec[3:3]),
    .fifo_pop_o(out_vec[2:2]),
    .fifo_flush_o(out_vec[1:1]),
    .fifo_flush_but_first_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 74'h13c073a2410807ec5aa;
    stim[1] = 74'h1def994137eb20ae182;
    stim[2] = 74'h273484fae69ea5d439a;
    stim[3] = 74'h3aed7f87a24dc4f22a0;
    stim[4] = 74'h238c904a2bf635436ca;
    stim[5] = 74'h33aa84a2490d04efb44;
    stim[6] = 74'h359bd0191c8b28705b0;
    stim[7] = 74'h3548fac99f5f85ba42c;
    stim[8] = 74'h21ad521e410c72afcd4;
    stim[9] = 74'h33d75c69b8a274701c3;
    stim[10] = 74'h36754b7cabd24c6128b;
    stim[11] = 74'h366fc145bdd6f7ab04a;
    stim[12] = 74'h33b20d60d546849cdab;
    stim[13] = 74'h26ac5b4036f05575ef4;
    stim[14] = 74'h27fd36e97cf59b26d57;
    stim[15] = 74'h3e7f019a90ed8f5ef87;
    stim[16] = 74'h39e1451d4afe655c6cc;
    stim[17] = 74'h2ba68c494c536a95743;
    stim[18] = 74'h35827b340a270d0afea;
    stim[19] = 74'h3bbb1ec1dffb685cbf9;
    stim[20] = 74'h2880f599d3484f78765;
    stim[21] = 74'h276ac7de33e2d322c39;
    stim[22] = 74'h384fe93df137b05f9c3;
    stim[23] = 74'h3d93de423c12451030a;
    stim[24] = 74'h27ff4bad840f3ce0d4c;
    stim[25] = 74'h3663da884cb6651e3d8;
    stim[26] = 74'h32757341b716c74dd9d;
    stim[27] = 74'h3c3d652b377cf4cc38f;
    stim[28] = 74'h393f19f17280fa70fc6;
    stim[29] = 74'h3e7d2db72f6048caef5;
    stim[30] = 74'h38e857a8c67031c6a94;
    stim[31] = 74'h295cd969fffb671ae6f;
    stim[32] = 74'h259bbf50d3aa53daed5;
    stim[33] = 74'h32bdac319ef0ba5e87c;
    stim[34] = 74'h35ca4e7c8f656f82ad3;
    stim[35] = 74'h2799bc661337caa173b;
    stim[36] = 74'h2a8dbe35113f7ea93b0;
    stim[37] = 74'h2a25a254c0fc4a80135;
    stim[38] = 74'h240767abaff50bb2e4f;
    stim[39] = 74'h201249f1414a08274b2;
    stim[40] = 74'h3814d4b6c2c956e6853;
    stim[41] = 74'h2291c161c8c3b70fb5d;
    stim[42] = 74'h3254b398d59823641f6;
    stim[43] = 74'h3d6e768a8d292726a89;
    stim[44] = 74'h2a1da1b91ff02823da7;
    stim[45] = 74'h281560dd4e43f917d7d;
    stim[46] = 74'h3425711a169a93daecc;
    stim[47] = 74'h22db5f9b2b877233a8d;
    stim[48] = 74'h32d03c562c19a59ab6d;
    stim[49] = 74'h31ac7e0f4fc2dec5719;
    stim[50] = 74'h2706f89181ff9dfe172;
    stim[51] = 74'h3db5f35ebda1bb6e9d3;
    stim[52] = 74'h2d191c7d738b0c8dba0;
    stim[53] = 74'h31b4b6aa76b05001a28;
    stim[54] = 74'h3241cbb349b912e5732;
    stim[55] = 74'h3dcfc081299d6e0435e;
    stim[56] = 74'h2bf9abc62cc5d24b8ab;
    stim[57] = 74'h3b6436718990831335e;
    stim[58] = 74'h277516ed604de94f3ea;
    stim[59] = 74'h24b306ebaa9bb247024;
    stim[60] = 74'h368c20e0962f2c5137a;
    stim[61] = 74'h3063c3fa3de6d2be623;
    stim[62] = 74'h23d35123fd8ad7a15d6;
    stim[63] = 74'h36696fd5825b627528d;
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
      expv[0] = 39'h6000000094;
      expv[1] = 39'h77be650483;
      expv[2] = 39'h14f52ea1de;
      expv[3] = 39'h4bb5fe1e82;
      expv[4] = 39'h4bb5fe1e84;
      expv[5] = 39'h4bb5fe1e80;
      expv[6] = 39'h4bb5fe1e81;
      expv[7] = 39'h4bb5fe1e86;
      expv[8] = 39'h4bb5fe1e80;
      expv[9] = 39'h4bb5fe1e80;
      expv[10] = 39'h4bb5fe1e80;
      expv[11] = 39'h6bb5fe1e86;
      expv[12] = 39'h6bb5fe1e80;
      expv[13] = 39'h5782abaf61;
      expv[14] = 39'h5782abaf60;
      expv[15] = 39'h79fc066a02;
      expv[16] = 39'h6785147506;
      expv[17] = 39'h0e9a312502;
      expv[18] = 39'h6e9a312514;
      expv[19] = 39'h6eec7b0702;
      expv[20] = 39'h4203d66702;
      expv[21] = 39'h4203d66700;
      expv[22] = 39'h613fa4f782;
      expv[23] = 39'h764f790886;
      expv[24] = 39'h164f790896;
      expv[25] = 39'h764f79089e;
      expv[26] = 39'h564f790890;
      expv[27] = 39'h50f594ac82;
      expv[28] = 39'h44fc67c582;
      expv[29] = 39'h59f4b6dc82;
      expv[30] = 39'h63a15ea303;
      expv[31] = 39'h057365a782;
      expv[32] = 39'h057365a798;
      expv[33] = 39'h457365a79e;
      expv[34] = 39'h457365a780;
      expv[35] = 39'h457365a780;
      expv[36] = 39'h0a36f8d402;
      expv[37] = 39'h4896895302;
      expv[38] = 39'h4896895300;
      expv[39] = 39'h4896895300;
      expv[40] = 39'h605352db02;
      expv[41] = 39'h005352db10;
      expv[42] = 39'h405352db19;
      expv[43] = 39'h55b9da2a02;
      expv[44] = 39'h487686e402;
      expv[45] = 39'h4055837502;
      expv[46] = 39'h6055837506;
      expv[47] = 39'h4055837500;
      expv[48] = 39'h6055837500;
      expv[49] = 39'h5e16f62b80;
      expv[50] = 39'h5e16f62b80;
      expv[51] = 39'h76d7cd7a82;
      expv[52] = 39'h546471f582;
      expv[53] = 39'h546471f586;
      expv[54] = 39'h546471f580;
      expv[55] = 39'h573f020486;
      expv[56] = 39'h4fe6af1882;
      expv[57] = 39'h6d90d9c606;
      expv[58] = 39'h0d90d9c614;
      expv[59] = 39'h0d90d9c610;
      expv[60] = 39'h6d90d9c61e;
      expv[61] = 39'h6f3695f300;
      expv[62] = 39'h4c56bd0af9;
      expv[63] = 39'h0c56bd0ae0;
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
