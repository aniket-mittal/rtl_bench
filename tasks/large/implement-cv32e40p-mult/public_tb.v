// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 212;
  localparam OW = 35;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_mult dut (
    .clk(clk),
    .rst_n(in_vec[211:211]),
    .enable_i(in_vec[210:210]),
    .operator_i(in_vec[209:207]),
    .short_subword_i(in_vec[206:206]),
    .short_signed_i(in_vec[205:204]),
    .op_a_i(in_vec[203:172]),
    .op_b_i(in_vec[171:140]),
    .op_c_i(in_vec[139:108]),
    .imm_i(in_vec[107:103]),
    .dot_signed_i(in_vec[102:101]),
    .dot_op_a_i(in_vec[100:69]),
    .dot_op_b_i(in_vec[68:37]),
    .dot_op_c_i(in_vec[36:5]),
    .is_clpx_i(in_vec[4:4]),
    .clpx_shift_i(in_vec[3:2]),
    .clpx_img_i(in_vec[1:1]),
    .ex_ready_i(in_vec[0:0]),
    .result_o(out_vec[34:3]),
    .multicycle_o(out_vec[2:2]),
    .mulh_active_o(out_vec[1:1]),
    .ready_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 212'h6478b9c18269fd9a6b8024bd0372e793dfaeac1a01c4f41055111;
    stim[1] = 212'h1b9ab72851cc72dfd2e2491450b0c12f4aee0e45fb6f543a4aad3;
    stim[2] = 212'ha4378c015fd0daea709dad12cc1651c831f40c00a555472781248;
    stim[3] = 212'hedc5907435b2834b0683e50f0af6c507d6750745ae66935538f73;
    stim[4] = 212'h858286462cd355a27b910b74c1f4b2ca0fe82d918b34726be1ebe;
    stim[5] = 212'hd55ee0fd1ce3df8794045f806797de02adf08de31b8fd8d5d7d1d;
    stim[6] = 212'hab521860f773fd09bd0138d14478a125bda6af221e2c0867b498d;
    stim[7] = 212'hcc69e9c9d9ca248908e36a0253f13aab4ff44f05fa820cf113351;
    stim[8] = 212'hccf2b4d34912db9335ef817557793723362872c9e22e3ff7a6ba6;
    stim[9] = 212'hdc82e2636f3882dfab8e72594ea9ec162e2751cbb908d09de10fd;
    stim[10] = 212'h966a88321ca0f398d9c522cee37bd6facf89e4370b4a008d628f6;
    stim[11] = 212'hab5d94e40119b99b585761f6be11a0290b538b70d0360f752084b;
    stim[12] = 212'hefecdd600652a58197c1dc3400a1164914e8fa7e06c1fdcb1259c;
    stim[13] = 212'hbd542dade08b00ba108f62a6d6f2bc7748846a6ba3704edfdd3a3;
    stim[14] = 212'h983c74265480e9986896ce8d5c4a2fba37204e6a98f572798f2b0;
    stim[15] = 212'hc60f0ef082f30526dddeb25dc7a522733e71addbfb1ce904d035b;
    stim[16] = 212'hefce7272d66748139be815a298e0328ba3eb23bcd64854ba86b15;
    stim[17] = 212'he2f5a7c38fe3f08bd5d159bf30fd9612d9aba60fe51394cf34c83;
    stim[18] = 212'h86bf4c05bf9ad4dfc55b7ed383b547bad77174e140e8dc914fc71;
    stim[19] = 212'hd5ee705879ac1f9eb2e01e5897c7919afad54918a06ed54459b33;
    stim[20] = 212'ha0b6074332ef129b9c628196af7edc6b1b43810420249c3531387;
    stim[21] = 212'hd158d88fed47e0894311665eddf9e0df3e3b5b9f95e6caa08bb1d;
    stim[22] = 212'h98d3e3012399a381b620f09466758312ef577cfdf8baf4916cb76;
    stim[23] = 212'haa0792673d056dff9a3f0561283e0081373d8a11857cefe331f82;
    stim[24] = 212'h86470f3210362bc2914380758566ad61c451d9074063f2333a016;
    stim[25] = 212'he6a539934e9a757d67ff02281132b13767df79eba22e321dc7a45;
    stim[26] = 212'h9fcf7c94c1cf6202a2318ad3feba518558d712e87d023544046b4;
    stim[27] = 212'he311fc9be2996e7a66afbab8d8906a6621f5ede4952d02cad803c;
    stim[28] = 212'ha3793253570516086f9ad3e967fdfa329434fe8b4036f5f79a6c8;
    stim[29] = 212'h90159c6c0c76aef51ba6bc919217563f4dfa02ed2f7cddd49d3a9;
    stim[30] = 212'hca5fa3c2ba1aecca9133d1c6f9df991df71b7ace1b94778a01022;
    stim[31] = 212'hb01313388d29d465720840f21b312d1ce3fb049515092af06134e;
    stim[32] = 212'hed461b8db91417c94fc39a181fc01420584004d76cb8a7a515f9b;
    stim[33] = 212'hebe020c5bfe08486db1ce984b2caac949dcca6c784066ecc9134e;
    stim[34] = 212'hc245280659f1a174f201d09217d205d0fb244c273efdc80ac26c5;
    stim[35] = 212'ha0698d227808da917e17b3d629ae263479312f91aef865d02d208;
    stim[36] = 212'h9fa44eaaf2bc1ef8cba750f12aa953e272ad1356ec526192dcbf1;
    stim[37] = 212'hc483b8bf5a63bb395d1e4a17ca4b99295631208e5f01165591caf;
    stim[38] = 212'had386588c02aeecfb39e6ee02d44aa96549387ae51eae91122d7f;
    stim[39] = 212'hb2cd3ee48e4bca0978f41678c980264dce10d59b312c47e91393b;
    stim[40] = 212'hfc6f9c03462ae65e08dafd7443ab425a2890f1ef7ecadca18e93b;
    stim[41] = 212'hf33dc7b4105192b4025b541c87ec6bc4e3dc0363ed880c9654d03;
    stim[42] = 212'hfe7afd0e9a8ded691915b24bfb6b6ea80f68820efc3b8440722e3;
    stim[43] = 212'hd75c7f2eb7462f0d9d167bab10b92d472a7b59cfbc6c2b1c11552;
    stim[44] = 212'he0434f8014e2b7e50d1c9ecd492dc364e8c0035d65dd28f5e4f0c;
    stim[45] = 212'he4d883704a655a5aebef1da7879129217c3ce4e17d4caa4d96734;
    stim[46] = 212'hd33dbdbeb3a8afc46caed4bd777f91fc435c6fb32ee6da9832669;
    stim[47] = 212'haeeced684fff2f1ce1be788689afd9faf5d33c281ba7bc2adbc0f;
    stim[48] = 212'h90fc31524c889fff1c81974e4cc80a752e2a12617ecc005798114;
    stim[49] = 212'hdd491170441f76b080e1f5e591ca1b6e6d0c1eadf7e38f0854d84;
    stim[50] = 212'h8dceb7af9f23441b6b3ea02ab4e3b0adb53a0f4c711280640c933;
    stim[51] = 212'he81ad57fdbd56b57160746065ced80d76df5d3439036fd9e66a62;
    stim[52] = 212'hc7874069da783b0fd71b24aae21704085c78b3ae4342fb20af3d6;
    stim[53] = 212'hdfb2dd475b2d27362852243c6e0ae87f84ba93bb4db6ef8143a25;
    stim[54] = 212'hb84b11cb0f5ea7f1544720f536731b2cb2fff7a957e8725bf31e2;
    stim[55] = 212'h823b5cd30c2284abe8c9a5788eb8754b3f741036c1d7b21e02d1a;
    stim[56] = 212'hc8cb92e522d000b37795c8f87a7bb622b9e3e3d81b5bd8d439516;
    stim[57] = 212'ha06f5c889519b90945cef24ae682826d9fcf8caddd256dbe74b4e;
    stim[58] = 212'hcce069b1a304a98b40426d9d0b2d342897f2ecccc29cbf0da2e02;
    stim[59] = 212'h97b7a1afab1b5232b2168747c584e0f0db23bc6d94f16642da7c8;
    stim[60] = 212'hadbf06432cdceed7a47d4c68db1e4dabd25e54087ceb2790fcc3f;
    stim[61] = 212'h9b5ad7ddb9dc9feb4eb0a0c94c0bf67b90da1de6c4ee9f135cc62;
    stim[62] = 212'hdd4c20baa9c6bf6fdfc7c3565b0f1fadb5e3a00e5d23edfc9d399;
    stim[63] = 212'hfe4ccf8cb22757cac9aace8c1bc9b78e751e4911524279be57cde;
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
      expv[0] = 35'h3d0421169;
      expv[1] = 35'h7fffffba9;
      expv[2] = 35'h51c9e59b1;
      expv[3] = 35'h7a644e3d9;
      expv[4] = 35'h684981f29;
      expv[5] = 35'h00000b1a1;
      expv[6] = 35'h16724f101;
      expv[7] = 35'h6d4949459;
      expv[8] = 35'h7ca5e61d1;
      expv[9] = 35'h000002ad9;
      expv[10] = 35'h00009d949;
      expv[11] = 35'h6f6521ba9;
      expv[12] = 35'h7f72f7b81;
      expv[13] = 35'h000000001;
      expv[14] = 35'h002b68001;
      expv[15] = 35'h176aa5009;
      expv[16] = 35'h152ea4bc1;
      expv[17] = 35'h6533df049;
      expv[18] = 35'h3916503f1;
      expv[19] = 35'h7fffffea1;
      expv[20] = 35'h270d2a941;
      expv[21] = 35'h7fffffff9;
      expv[22] = 35'h000043081;
      expv[23] = 35'h47f40b201;
      expv[24] = 35'h67ddf84a9;
      expv[25] = 35'h0c875d329;
      expv[26] = 35'h0000003b1;
      expv[27] = 35'h40b333209;
      expv[28] = 35'h3d7e01ba1;
      expv[29] = 35'h01c5ee5a9;
      expv[30] = 35'h3478dbcf9;
      expv[31] = 35'h003d53839;
      expv[32] = 35'h01e5457e1;
      expv[33] = 35'h20336ef51;
      expv[34] = 35'h25bff31c9;
      expv[35] = 35'h1973e68c9;
      expv[36] = 35'h7ffffefe9;
      expv[37] = 35'h57e052be1;
      expv[38] = 35'h05bfc8b59;
      expv[39] = 35'h00007e451;
      expv[40] = 35'h000000001;
      expv[41] = 35'h000000018;
      expv[42] = 35'h000000006;
      expv[43] = 35'h11a52454e;
      expv[44] = 35'h4a3db39ee;
      expv[45] = 35'h2a93f64cb;
      expv[46] = 35'h4ce2fcd53;
      expv[47] = 35'h75ff1d579;
      expv[48] = 35'h000000349;
      expv[49] = 35'h7ffffffa9;
      expv[50] = 35'h0a8bff1f9;
      expv[51] = 35'h05da1afe1;
      expv[52] = 35'h06d7ab7c1;
      expv[53] = 35'h112255469;
      expv[54] = 35'h000000001;
      expv[55] = 35'h0076dfb71;
      expv[56] = 35'h4f24d7d61;
      expv[57] = 35'h5b6f65fa1;
      expv[58] = 35'h79f959a59;
      expv[59] = 35'h000007671;
      expv[60] = 35'h00b73f309;
      expv[61] = 35'h6cd98aaa9;
      expv[62] = 35'h00b7388f1;
      expv[63] = 35'h000000001;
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
