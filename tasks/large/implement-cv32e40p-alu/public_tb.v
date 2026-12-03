// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 124;
  localparam OW = 34;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_alu dut (
    .clk(clk),
    .rst_n(in_vec[123:123]),
    .enable_i(in_vec[122:122]),
    .operator_i(in_vec[121:115]),
    .operand_a_i(in_vec[114:83]),
    .operand_b_i(in_vec[82:51]),
    .operand_c_i(in_vec[50:19]),
    .vector_mode_i(in_vec[18:17]),
    .bmask_a_i(in_vec[16:12]),
    .bmask_b_i(in_vec[11:7]),
    .imm_vec_ext_i(in_vec[6:5]),
    .is_clpx_i(in_vec[4:4]),
    .is_subrot_i(in_vec[3:3]),
    .clpx_shift_i(in_vec[2:1]),
    .ex_ready_i(in_vec[0:0]),
    .result_o(out_vec[33:2]),
    .comparison_result_o(out_vec[1:1]),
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
    stim[0] = 124'h5853e548aca088298372040ee5c72d9;
    stim[1] = 124'h30b1c5c3550eb0f0ed15c5b126c3685;
    stim[2] = 124'hc910100ef794c2c17582de2b69c5c82;
    stim[3] = 124'h93e2193b5fff8ad534a87eabd485d02;
    stim[4] = 124'hdcb63b44c1827a7739388ca43fcfa4b;
    stim[5] = 124'he9210bb75cf5d1fcbea48434602f2b2;
    stim[6] = 124'h826d0734b21909587c45ac0a0b5e920;
    stim[7] = 124'ha127fae6a843b606b81de146b7fe49b;
    stim[8] = 124'hf0c2fc28f45fc4feeca19bfb0803243;
    stim[9] = 124'hc339ce57b306ebf30765772ca1243d9;
    stim[10] = 124'hcd0f64c1b52137e8af1c76ec84b51f3;
    stim[11] = 124'hd795d2a3aa611e1adf2d98fbd7f8990;
    stim[12] = 124'hc5611965738c414fc26a3a5d9da9db4;
    stim[13] = 124'h7ec3509b122680623843aeba3d2293d;
    stim[14] = 124'hc500436bdfd1475b7be140064c707ee;
    stim[15] = 124'h9a7c3345d463f49f91b3d9aa6773419;
    stim[16] = 124'he4e89c41a01e35aeb597c8537cc6c18;
    stim[17] = 124'h84eb24ae853c19e9cfc1d31cc5d9021;
    stim[18] = 124'hdcd8a558c88f163a52f418589f8459a;
    stim[19] = 124'h9394d8eed8d1b628b22c0f3a350948f;
    stim[20] = 124'hefcba49a7ff86b642d3e400f8497e34;
    stim[21] = 124'h9e1fb97bc152084f79b7bfbfb046bb1;
    stim[22] = 124'h9ad8204de274dfee2dc1c06eebd0735;
    stim[23] = 124'ha9e42013265f3e24587b96c5ab759d5;
    stim[24] = 124'hf0150aba3ab8c03b8497f191b0d1530;
    stim[25] = 124'hc4601c529461333307267891afdaece;
    stim[26] = 124'hee83195da514f6ace4f9ca187135e61;
    stim[27] = 124'hd6fb88780328715bc2a94fa3e74585d;
    stim[28] = 124'h90ca9bfe499554c38cf06b0a60bbe73;
    stim[29] = 124'hc680d896a642ef33d5083393492a70b;
    stim[30] = 124'hb1ebce824ceff0ac53d8c09627ca1b1;
    stim[31] = 124'h87b1a2b3054589a51c8b25eaa3e55c0;
    stim[32] = 124'hf25ccde397a6e407cf84c66c533ee56;
    stim[33] = 124'ha0c369591b844a63e63168f36a1fd10;
    stim[34] = 124'hf8aa6e3073664e48750b0e841e6674c;
    stim[35] = 124'heaf3ae3b47b400f5f5d2cef09c541ac;
    stim[36] = 124'h98c0c7aff95a44a435389b8e57ae36a;
    stim[37] = 124'ha941e23b3631278ead7eddccda7d95b;
    stim[38] = 124'h8d749b86f8693b690380387a016680a;
    stim[39] = 124'he30335eeb770c35c25303c362fa18f4;
    stim[40] = 124'hf7dbcf44f63a5f35905eb4b14fde55a;
    stim[41] = 124'hd0ff06f7d3436e38ca80e7fa1c2e43a;
    stim[42] = 124'h8bd7972eb335b0c6c0a5e8794a927f9;
    stim[43] = 124'hac9df8ad4f9634b2db20cec1f2db5ed;
    stim[44] = 124'hce07dbcba7b65cafd5ed5d971f65720;
    stim[45] = 124'hbc98a5ef48ff9c8ebd9f874f6a9d922;
    stim[46] = 124'h989b3f602264dd6cad28ff2ca8b3054;
    stim[47] = 124'hd8ace50c86f2637a5ec877ac71cfe12;
    stim[48] = 124'h94bbddbaba1038d3b56eff58d11edfc;
    stim[49] = 124'h1e0fbf6af0a73f1b4e9060018734911;
    stim[50] = 124'h83189e07613cf16dfc2c9fc71caf54b;
    stim[51] = 124'he2dca8f2e88cf3332845f0c9701fccb;
    stim[52] = 124'ha1cb69ffa9d10629eda1fb99ff511bb;
    stim[53] = 124'hd6be8db4eed3b91206adc41751a6f43;
    stim[54] = 124'hb6809f8f1dcd147497552c56462331a;
    stim[55] = 124'hb2d10a6323ae88dd3496ae1f72b604a;
    stim[56] = 124'hb94f66dec0422ea9a1d9e9c691a60ef;
    stim[57] = 124'h8419d8354d9c497a840b476c4d11f5a;
    stim[58] = 124'hfb48a73fd8ca2b8f3b6d2ecdf2d704e;
    stim[59] = 124'h57062086d122b9ff997bc767cd9cf82;
    stim[60] = 124'he09536a7094166942a7ad109aeabe83;
    stim[61] = 124'h8c02981b3995d6e1c34713fe1817689;
    stim[62] = 124'hf95b83ac746bcfe500d142bce9bc53d;
    stim[63] = 124'hacffe06e1a2b182b1b820c435694e08;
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
      expv[0] = 34'h000000000;
      expv[1] = 34'h000000001;
      expv[2] = 34'h0a61477bd;
      expv[3] = 34'h193b5f801;
      expv[4] = 34'h1b1d813d1;
      expv[5] = 34'h000000001;
      expv[6] = 34'h3fffc0003;
      expv[7] = 34'h000000001;
      expv[8] = 34'h000000001;
      expv[9] = 34'h000000001;
      expv[10] = 34'h0c272a991;
      expv[11] = 34'h3a665cba9;
      expv[12] = 34'h000000001;
      expv[13] = 34'h000000001;
      expv[14] = 34'h3fc03fc03;
      expv[15] = 34'h000000041;
      expv[16] = 34'h000000019;
      expv[17] = 34'h3fffc0003;
      expv[18] = 34'h246469695;
      expv[19] = 34'h26c776c41;
      expv[20] = 34'h000000001;
      expv[21] = 34'h000000001;
      expv[22] = 34'h000000001;
      expv[23] = 34'h000000001;
      expv[24] = 34'h000000001;
      expv[25] = 34'h000000001;
      expv[26] = 34'h000000001;
      expv[27] = 34'h14a7fc019;
      expv[28] = 34'h000000001;
      expv[29] = 34'h3ffffffff;
      expv[30] = 34'h000000001;
      expv[31] = 34'h000000001;
      expv[32] = 34'h000000001;
      expv[33] = 34'h000000001;
      expv[34] = 34'h000000001;
      expv[35] = 34'h000000001;
      expv[36] = 34'h000000001;
      expv[37] = 34'h000000001;
      expv[38] = 34'h3145c5f05;
      expv[39] = 34'h000000001;
      expv[40] = 34'h000000001;
      expv[41] = 34'h000000001;
      expv[42] = 34'h000000001;
      expv[43] = 34'h000000001;
      expv[44] = 34'h00407fffd;
      expv[45] = 34'h000000001;
      expv[46] = 34'h000000001;
      expv[47] = 34'h000000000;
      expv[48] = 34'h000000000;
      expv[49] = 34'h000000001;
      expv[50] = 34'h000000007;
      expv[51] = 34'h000000001;
      expv[52] = 34'h000000001;
      expv[53] = 34'h1f46da775;
      expv[54] = 34'h000000001;
      expv[55] = 34'h000000001;
      expv[56] = 34'h000000001;
      expv[57] = 34'h000000001;
      expv[58] = 34'h000000001;
      expv[59] = 34'h135cffec9;
      expv[60] = 34'h000000001;
      expv[61] = 34'h3fff1a259;
      expv[62] = 34'h000000001;
      expv[63] = 34'h000000001;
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
