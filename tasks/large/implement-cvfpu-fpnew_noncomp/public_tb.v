// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 82;
  localparam OW = 56;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  fpnew_noncomp_C2090 dut (
    .clk_i(clk),
    .rst_ni(in_vec[81:81]),
    .operands_i(in_vec[80:17]),
    .is_boxed_i(in_vec[16:15]),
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
    .in_ready_o(out_vec[55:55]),
    .result_o(out_vec[54:23]),
    .status_o(out_vec[22:18]),
    .extension_bit_o(out_vec[17:17]),
    .class_mask_o(out_vec[16:7]),
    .is_class_o(out_vec[6:6]),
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
    stim[0] = 82'h03e93ccde1ef79876caab;
    stim[1] = 82'h086364c1f3bfdaf56a60c;
    stim[2] = 82'h3fc5d84146636ddf08295;
    stim[3] = 82'h24c1d81d16bd79202c94f;
    stim[4] = 82'h2cc04934c1979c02bbd99;
    stim[5] = 82'h34bf369cb17b6bf5465dc;
    stim[6] = 82'h2d099f237c81eb4c33dce;
    stim[7] = 82'h213ea5b2af7d7cec8efb4;
    stim[8] = 82'h3deeec549aca661b4522f;
    stim[9] = 82'h2bcf76700d6b4e3796511;
    stim[10] = 82'h3e688ccc1c1af1dc79ddc;
    stim[11] = 82'h25ccedff1a8e128dcfd27;
    stim[12] = 82'h358c82d2748378613bc88;
    stim[13] = 82'h3f32fdb87decd171989a3;
    stim[14] = 82'h2fc95ff0cb1413321a652;
    stim[15] = 82'h2aa225074bf6045501f0b;
    stim[16] = 82'h213aef9cf8e78824bfb5a;
    stim[17] = 82'h246c7d1b19a68a2a039b8;
    stim[18] = 82'h29167b91cbdeca9b1b494;
    stim[19] = 82'h2e5f6d1db68072df15613;
    stim[20] = 82'h385e2be2d355d1003d5cd;
    stim[21] = 82'h259048d0c985c5ed9217a;
    stim[22] = 82'h2365432cd4a97a3ee98a5;
    stim[23] = 82'h39768366cbc768319f1c3;
    stim[24] = 82'h2be41ec2c3416b2846c5d;
    stim[25] = 82'h2db44ba1ecb68768c3405;
    stim[26] = 82'h2b5f69eb2aaf4b3fc299a;
    stim[27] = 82'h3960f3494c1e165ade2ff;
    stim[28] = 82'h3362268397c36418d4bfe;
    stim[29] = 82'h394863e519532f64fb99e;
    stim[30] = 82'h2f327de6685f631e87566;
    stim[31] = 82'h3f2944535d2423a84b1d9;
    stim[32] = 82'h36d0a66c4040369b1e9ee;
    stim[33] = 82'h236be77bb52392acc3581;
    stim[34] = 82'h35dff91e079cfbc0bb569;
    stim[35] = 82'h36f9efb00214f910d2cab;
    stim[36] = 82'h3aa9c71ed384e76ed865c;
    stim[37] = 82'h30cea0f08cf585177a9c7;
    stim[38] = 82'h2ddaed94bee121f944d44;
    stim[39] = 82'h202552a31f67e0661b7b0;
    stim[40] = 82'h2c9d6541c76f7c757d672;
    stim[41] = 82'h34fc26030f03e60f13e05;
    stim[42] = 82'h2a1c9add6a1a57cce6576;
    stim[43] = 82'h225544077898d859daf8f;
    stim[44] = 82'h368b0270dfd5e826b9202;
    stim[45] = 82'h2ad87286fee104c3b1274;
    stim[46] = 82'h3aa1132e2ba5effcdd41e;
    stim[47] = 82'h3969c66ec79facc0491a6;
    stim[48] = 82'h3bf19f6bf99e0d05dcf05;
    stim[49] = 82'h3ff37fb6b436d432010c5;
    stim[50] = 82'h381f7e19b60756a30f822;
    stim[51] = 82'h31985831494d0f03f132b;
    stim[52] = 82'h2b5437c7307c68cc9432f;
    stim[53] = 82'h265c1e52bcf4f5d20c197;
    stim[54] = 82'h33d51d671417e02d77370;
    stim[55] = 82'h217cba706d6e3578e3b2e;
    stim[56] = 82'h307ea475461ec6b0b7ff8;
    stim[57] = 82'h337c61ee7da0cff568535;
    stim[58] = 82'h36a96a4051f6bf229aecd;
    stim[59] = 82'h2fbec7b2d6f0271059433;
    stim[60] = 82'h2d13935ef4233dbd1f125;
    stim[61] = 82'h220c924c9ffa0f78943fe;
    stim[62] = 82'h3635dabfcfbc3fcace5b7;
    stim[63] = 82'h34e692bcfa911b85d2426;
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
      expv[0] = 56'hc0400000fe2016;
      expv[1] = 56'h4eff6bd5820106;
      expv[2] = 56'h40400000fe2008;
      expv[3] = 56'hc0400000800166;
      expv[4] = 56'h40400000fe200e;
      expv[5] = 56'h40400000ff002e;
      expv[6] = 56'hc0400000ff0026;
      expv[7] = 56'h40400000fe2018;
      expv[8] = 56'hc0400000ff0016;
      expv[9] = 56'h40400000ff0008;
      expv[10] = 56'h40400000fe012e;
      expv[11] = 56'hc0400000fe0110;
      expv[12] = 56'h40400000fe0106;
      expv[13] = 56'hc0400000800150;
      expv[14] = 56'hac504cc8022028;
      expv[15] = 56'hc0400000ff0006;
      expv[16] = 56'hc0400000fe012e;
      expv[17] = 56'h4040000081005e;
      expv[18] = 56'h40400000fe2008;
      expv[19] = 56'hc0400000830008;
      expv[20] = 56'h40400000fe0126;
      expv[21] = 56'hc0400000ff003e;
      expv[22] = 56'h00000000400110;
      expv[23] = 56'hc0400000fe2020;
      expv[24] = 56'h40400000ff002e;
      expv[25] = 56'h40400000ff0000;
      expv[26] = 56'hc040000081004e;
      expv[27] = 56'hc0400000fe203e;
      expv[28] = 56'hc0400000ff003e;
      expv[29] = 56'hc040000080014e;
      expv[30] = 56'hc0400000ff0030;
      expv[31] = 56'h40400000fe012e;
      expv[32] = 56'hc0400000802076;
      expv[33] = 56'h40400000ff0000;
      expv[34] = 56'h40400000fe2036;
      expv[35] = 56'hc0400000ff0016;
      expv[36] = 56'h4e139dbb02012e;
      expv[37] = 56'hc0400000802060;
      expv[38] = 56'h40400000ff0020;
      expv[39] = 56'h40400000820118;
      expv[40] = 56'hc0400000822038;
      expv[41] = 56'h40400000ff0000;
      expv[42] = 56'hc0400000ff0038;
      expv[43] = 56'hc0400000fe0106;
      expv[44] = 56'hc0400000fe0100;
      expv[45] = 56'h40400000ff0038;
      expv[46] = 56'hc0400000fe200e;
      expv[47] = 56'hc0400000fe2010;
      expv[48] = 56'h40400000fe0100;
      expv[49] = 56'h40400000ff0020;
      expv[50] = 56'hc0400000800110;
      expv[51] = 56'hc0400000ff0016;
      expv[52] = 56'hc0400000ff0016;
      expv[53] = 56'hc0400000fe0108;
      expv[54] = 56'h40400000ff0038;
      expv[55] = 56'hc0400000ff0016;
      expv[56] = 56'h40400000ff003e;
      expv[57] = 56'h40400000fe0118;
      expv[58] = 56'h40400000fe0126;
      expv[59] = 56'hc0400000fe0118;
      expv[60] = 56'h40400000fe0110;
      expv[61] = 56'hc0400000ff003e;
      expv[62] = 56'hc0400000fe2018;
      expv[63] = 56'hc0400000ff0010;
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
