// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 132;
  localparam OW = 32;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  mor1kx_wb_mux_cappuccino dut (
    .clk(clk),
    .rst(in_vec[131:131]),
    .alu_result_i(in_vec[130:99]),
    .lsu_result_i(in_vec[98:67]),
    .mul_result_i(in_vec[66:35]),
    .spr_i(in_vec[34:3]),
    .op_mul_i(in_vec[2:2]),
    .op_lsu_load_i(in_vec[1:1]),
    .op_mfspr_i(in_vec[0:0]),
    .rf_result_o(out_vec[31:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 132'hfe82db53b3a762ccda0639aa21049ab51;
    stim[1] = 132'hd3bf82f7049636a4f8e71d955d520fe88;
    stim[2] = 132'h44951b4f6f950d62d3e9543ade1294e75;
    stim[3] = 132'h4a03275bc0d356f415246f4fe6aab1f9a;
    stim[4] = 132'h55d5932e7aa15236263c8988fd0f7bb89;
    stim[5] = 132'h287c5cf21ceb6881d93111ae0d9bd7bb5;
    stim[6] = 132'h6ee0651336aa0e10e1b5d137c27b79482;
    stim[7] = 132'h435de657d763d104b480dcaa7c8fdbf6d;
    stim[8] = 132'h4b2dfe696b854e4741882299ffca235ef;
    stim[9] = 132'h52468ea676fb967c5467d7f61bf0485e3;
    stim[10] = 132'h57919125548010f0abe43997d506e21af;
    stim[11] = 132'h49ed1bef0e71a42e033a3bf0a7a1efc33;
    stim[12] = 132'h407f4d47ba1d4005134b3d2b7c56820a3;
    stim[13] = 132'h55fbc88ccbde271c6aacc8382427202ff;
    stim[14] = 132'h69ce150b63f33176c63b174afc10ea3a5;
    stim[15] = 132'h0ede2ee827aeab103c012d0000d8f27d8;
    stim[16] = 132'h4bf117330a0f63444bd6a02e8873ed343;
    stim[17] = 132'h5275ccab917d64f7ef31b09a785d09399;
    stim[18] = 132'h29d1740758cdacb1b7ca9b559f0c25e6a;
    stim[19] = 132'h3750986f8051445b8c4dcb796310525d6;
    stim[20] = 132'h25656596b1dae3a5528f4a56cd2fec2c3;
    stim[21] = 132'h0c4a8b0780d5edf34d06737976d15fc0b;
    stim[22] = 132'h308971bc239a083f94068994dbf20f574;
    stim[23] = 132'h09db5f002dd2145a8daa27dcf066e9cee;
    stim[24] = 132'h096102a277dc199f3f62b512cb8c5e9b2;
    stim[25] = 132'h46f71a89eebc0c86545670305e20f2fec;
    stim[26] = 132'h393f07e377cea39f5c4f3e016239909d9;
    stim[27] = 132'h4e79af7126686b89a1aa80be6a317aca0;
    stim[28] = 132'h2377145a797d1d2ef33f67cdb273f3c7e;
    stim[29] = 132'h06f433f91f729a5eb309c82330e114152;
    stim[30] = 132'h1245a3f58b2048eaab48686065a9dd6bd;
    stim[31] = 132'h49a7db03073e86a3a012b51cf80371d35;
    stim[32] = 132'h51be3bbafb12f01c63cf83d91a44f3cdb;
    stim[33] = 132'h4ac24883b093d394fe1fb5d21baa7972e;
    stim[34] = 132'h7920a1f8f508dd47d7c86e94a9b656635;
    stim[35] = 132'h734477cd8b5e8a99c2e15cef32b844ed4;
    stim[36] = 132'h0933ae5edfb50990ff16015ddd2a47c60;
    stim[37] = 132'h4e19002de23f8b76dd27e1d0c714a8dab;
    stim[38] = 132'h0b93522715965a944c5d3182d58f74816;
    stim[39] = 132'h1df7a72456faea40cd41b22feec3d299f;
    stim[40] = 132'h090b7da8a3f2046514f4578422cc51d79;
    stim[41] = 132'h68852ad203f9962b4e183fbcc8051098b;
    stim[42] = 132'h2c5e6dd541d72f176406f7ec335af5ec1;
    stim[43] = 132'h5cc1f07609a618c93674e2188f45865c9;
    stim[44] = 132'h79da8aea17270af1730939b5eda4ba2f1;
    stim[45] = 132'h7a7c627bd0e2d1a8504dd8be716ce865c;
    stim[46] = 132'h67ef6173422bede8e4099c703c912d77b;
    stim[47] = 132'h2597055bae164ef72a8626dc2d9747014;
    stim[48] = 132'h786b01182f90f03b845b479167451da19;
    stim[49] = 132'h7ba94eaa5daddb51949a9bfb49a845f4c;
    stim[50] = 132'h4ac99dec11adf2b54cd1b2fd5542d3a7e;
    stim[51] = 132'h4cba8085215d0da94410ad0399d9f2b62;
    stim[52] = 132'h1a7f5c13647b857652d7898bc1be12407;
    stim[53] = 132'h3baed3ee373605f8f6eb7f02638fde670;
    stim[54] = 132'h018efa29fb1e0559e6d1782abf45a1d13;
    stim[55] = 132'h6717be142fe2a0ccbfb18e317c07e6ba5;
    stim[56] = 132'h7d2168c5f353e7da20bc17918ddb16e6b;
    stim[57] = 132'h7ca6717af34ae761d6e600ed825f1f484;
    stim[58] = 132'h6b724442b349d08e7e04e38e8fddd583b;
    stim[59] = 132'h69d328f4b33134a050b74036a34f91981;
    stim[60] = 132'h50e78dbea55753c57ad7fdb37cf199ebf;
    stim[61] = 132'h4908b66d9cf159d91955a849e1edba9c6;
    stim[62] = 132'h1f77df5b88085c54edcf1420bd68254c5;
    stim[63] = 132'h0a7bef63084cca0d829150838387e168f;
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
      expv[0] = 32'hxxxxxxxx;
      expv[1] = 32'h4209356a;
      expv[2] = 32'ha77f05ee;
      expv[3] = 32'h2a48de9f;
      expv[4] = 32'h81a6ade8;
      expv[5] = 32'hfa1ef771;
      expv[6] = 32'hc36ba26f;
      expv[7] = 32'h6d541c21;
      expv[8] = 32'h83104533;
      expv[9] = 32'ha8cfafec;
      expv[10] = 32'h37e090bc;
      expv[11] = 32'h067477e1;
      expv[12] = 32'h4f43df86;
      expv[13] = 32'hf8ad0414;
      expv[14] = 32'h8c762e95;
      expv[15] = 32'h78025a00;
      expv[16] = 32'h1dbc5dd0;
      expv[17] = 32'h10e7da68;
      expv[18] = 32'hf0ba1273;
      expv[19] = 32'hb19b5963;
      expv[20] = 32'ha51e94ad;
      expv[21] = 32'h9a5fd858;
      expv[22] = 32'heda2bf81;
      expv[23] = 32'h1b544fb9;
      expv[24] = 32'h7ec56a25;
      expv[25] = 32'hefb8333e;
      expv[26] = 32'hb89e7c02;
      expv[27] = 32'hc473213b;
      expv[28] = 32'h9cf35ee2;
      expv[29] = 32'h66139046;
      expv[30] = 32'h3ee534bd;
      expv[31] = 32'h40256a39;
      expv[32] = 32'hc79f07b2;
      expv[33] = 32'h3489e79b;
      expv[34] = 32'haf90dd29;
      expv[35] = 32'h85c2b9de;
      expv[36] = 32'hfe2c02bb;
      expv[37] = 32'h12675cbd;
      expv[38] = 32'h8e2951b5;
      expv[39] = 32'h9a83645f;
      expv[40] = 32'h29e8af08;
      expv[41] = 32'h4598a3af;
      expv[42] = 32'h900a2131;
      expv[43] = 32'h66b5ebd8;
      expv[44] = 32'h1e8b0cb9;
      expv[45] = 32'hdb49745e;
      expv[46] = 32'hc81338e0;
      expv[47] = 32'h79225aef;
      expv[48] = 32'h08b68f22;
      expv[49] = 32'hce8a3b43;
      expv[50] = 32'h99a365fa;
      expv[51] = 32'h88215a07;
      expv[52] = 32'h42ba1b52;
      expv[53] = 32'hedd6fe04;
      expv[54] = 32'h775da7dc;
      expv[55] = 32'h7e8b43a2;
      expv[56] = 32'h41782f23;
      expv[57] = 32'h1bb62dcd;
      expv[58] = 32'hfc09c71d;
      expv[59] = 32'h1fbbab07;
      expv[60] = 32'h469f2330;
      expv[61] = 32'h32ab5093;
      expv[62] = 32'hdb9e2841;
      expv[63] = 32'h0522a107;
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
