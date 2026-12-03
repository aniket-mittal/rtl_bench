// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 71;
  localparam OW = 101;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_prefetch_buffer dut (
    .clk_i(clk),
    .rst_ni(in_vec[70:70]),
    .req_i(in_vec[69:69]),
    .branch_i(in_vec[68:68]),
    .addr_i(in_vec[67:36]),
    .ready_i(in_vec[35:35]),
    .instr_gnt_i(in_vec[34:34]),
    .instr_rdata_i(in_vec[33:2]),
    .instr_err_i(in_vec[1:1]),
    .instr_rvalid_i(in_vec[0:0]),
    .valid_o(out_vec[100:100]),
    .rdata_o(out_vec[99:68]),
    .addr_o(out_vec[67:36]),
    .err_o(out_vec[35:35]),
    .err_plus2_o(out_vec[34:34]),
    .instr_req_o(out_vec[33:33]),
    .instr_addr_o(out_vec[32:1]),
    .busy_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 71'h007cad61396541f157;
    stim[1] = 71'h38ad730fc263061c81;
    stim[2] = 71'h5820c8c9a114b643fd;
    stim[3] = 71'h5f336506532ce0a329;
    stim[4] = 71'h5b04db75b1a02d4068;
    stim[5] = 71'h56324c73b4b3c0a1b1;
    stim[6] = 71'h759731194560565284;
    stim[7] = 71'h62b65d318fbc582b40;
    stim[8] = 71'h6acfe5f2cde0f5d1b4;
    stim[9] = 71'h59ea035f9f912195a2;
    stim[10] = 71'h427ba98b448217b485;
    stim[11] = 71'h6afb00bd5bb608d62e;
    stim[12] = 71'h47dabc78cbbf727edc;
    stim[13] = 71'h56ed3e584e098bad01;
    stim[14] = 71'h6112b0a29c6a7eb2e2;
    stim[15] = 71'h3cbeedb1b49208a5a1;
    stim[16] = 71'h408619ac80b24b8f7a;
    stim[17] = 71'h680cde632f4f14665e;
    stim[18] = 71'h438ca097d233d78635;
    stim[19] = 71'h5b65a430d6f3aa201b;
    stim[20] = 71'h5f8bb0e43b1b3149d3;
    stim[21] = 71'h5240cc7e7514e59905;
    stim[22] = 71'h6d3c247fd20e37eddf;
    stim[23] = 71'h700d8f7a928388a861;
    stim[24] = 71'h5ea2fa2dbec09d0b2f;
    stim[25] = 71'h48497527080f595d7d;
    stim[26] = 71'h590d5a59a315a4bc70;
    stim[27] = 71'h761bafe66df7bb2605;
    stim[28] = 71'h6c21e012a420dd56a1;
    stim[29] = 71'h5618dab87be1399882;
    stim[30] = 71'h67e698c9b77820099e;
    stim[31] = 71'h49c9be42bbe8a95991;
    stim[32] = 71'h534362a45ad72305b3;
    stim[33] = 71'h5985984ba0450228b2;
    stim[34] = 71'h7ee2efbf85c1e1547f;
    stim[35] = 71'h55021066052a843465;
    stim[36] = 71'h62b96b5abb3504aba4;
    stim[37] = 71'h55b2eff47e0544181b;
    stim[38] = 71'h4f453a7681d3823ca6;
    stim[39] = 71'h429ae27d9ae7219bd6;
    stim[40] = 71'h74276c3a10aac98bc1;
    stim[41] = 71'h7500c19cbd2b11ef43;
    stim[42] = 71'h6059356ce6b0406665;
    stim[43] = 71'h649fa53d84cb43c9d8;
    stim[44] = 71'h48ba8771b0a5ec2039;
    stim[45] = 71'h54d0c2f45df2c6cae6;
    stim[46] = 71'h421225a08649cbe127;
    stim[47] = 71'h64cbb0173e869695f3;
    stim[48] = 71'h785be32b703b34a236;
    stim[49] = 71'h44e14b6a0c68e0e38f;
    stim[50] = 71'h59666ee5578912fc84;
    stim[51] = 71'h75b24e5e4d50ce30b8;
    stim[52] = 71'h2568f6c0c61c5ac64d;
    stim[53] = 71'h7c81b51a885bbec570;
    stim[54] = 71'h7b52e8747ae651e95f;
    stim[55] = 71'h7429dfeaee89d1ce4f;
    stim[56] = 71'h554f9fb1cdc7d8c609;
    stim[57] = 71'h4dea24c3f103655632;
    stim[58] = 71'h79eeda4cc8e579dc3b;
    stim[59] = 71'h54ec3ad257ad562d40;
    stim[60] = 71'h5e096a09b390d66dbc;
    stim[61] = 71'h4ced127e4bed4c6094;
    stim[62] = 71'h6fd0091d8de8ce5bbb;
    stim[63] = 71'h76ff1ef1936c335101;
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
      expv[0] = 101'h159507c55xxxxxxxxxxxxxxxxx;
      expv[1] = 101'h198c18720xxxxxxxx315ae61f9;
      expv[2] = 101'h1452d90ff8ad730fc104191930;
      expv[3] = 101'h128cacb38820c8c9a1e66ca0c8;
      expv[4] = 101'h0680b501af33650641609b6eb0;
      expv[5] = 101'h1286c2cf0b04db75a0c6498e70;
      expv[6] = 101'h094a158156324c73a2b2e62329;
      expv[7] = 101'h0ef160ad0597311942b2e62331;
      expv[8] = 101'h0783d746d597311940b2e62339;
      expv[9] = 101'h0e44865685973119493d406bf1;
      expv[10] = 101'h02085ed219ea035f813d406bf1;
      expv[11] = 101'h0ed82358b9ea035f8b3d406bf1;
      expv[12] = 101'h0efdc9fb79ea035f833d406bf1;
      expv[13] = 101'h08262eb409ea035f833d406bf1;
      expv[14] = 101'h01a9facb86ed3e584adda7cb09;
      expv[15] = 101'h1248229686ed3e584397ddb631;
      expv[16] = 101'h0e3de2c92cbeedb1a997ddb638;
      expv[17] = 101'h01997d3c5cbeedb1ab97ddb639;
      expv[18] = 101'h1e18d8cf5cbeedb1a197ddb641;
      expv[19] = 101'h188068cf5cbeedb1a56cb48618;
      expv[20] = 101'h1c6cc5274b65a430c9f1761c80;
      expv[21] = 101'h166414539f8bb0e42048198fc8;
      expv[22] = 101'h0fb77838d240cc7e6a48198fc9;
      expv[23] = 101'h12a18838d240cc7e6a48198fc9;
      expv[24] = 101'h1b02742cb00d8f7a8a48198fc9;
      expv[25] = 101'h1575f03d6ea2fa2da1d45f45b0;
      expv[26] = 101'h0c5692f1cea2fa2dc121ab4b30;
      expv[27] = 101'h1c9817dee90d5a59a2c375fcc9;
      expv[28] = 101'h055a8083761bafe662c375fcd1;
      expv[29] = 101'h06620083761bafe66cc31b5708;
      expv[30] = 101'h00267de08618dab86ac31b5709;
      expv[31] = 101'h15664fa2a618dab860c31b5711;
      expv[32] = 101'h1b5c8c16c618dab888686c5488;
      expv[33] = 101'h011408a2c34362a44930b30970;
      expv[34] = 101'h0551f7078985984babdc5df7f1;
      expv[35] = 101'h14aa10d19ee2efbf80a0420cc0;
      expv[36] = 101'h0cd412ae9502106602a0420cc1;
      expv[37] = 101'h18151060650210660aa0420cc1;
      expv[38] = 101'h08f2974e05b2eff468b65dfe88;
      expv[39] = 101'h066f5b9c85b2eff468b65dfe88;
      expv[40] = 101'h162f02ab25b2eff46284ed8741;
      expv[41] = 101'h14ac47bd04276c3a0a84ed8741;
      expv[42] = 101'h11999ac10500c19ca2a0183391;
      expv[43] = 101'h1f276ac10500c19ca2a0183399;
      expv[44] = 101'h1080eac10500c19ca0a01833a1;
      expv[45] = 101'h1080eac10500c19ca09a185e88;
      expv[46] = 101'h19272f8494d0c2f4489a185e88;
      expv[47] = 101'h19272f8494d0c2f44a9a185e89;
      expv[48] = 101'h1a1a5a57c4d0c2f48b0b7c6569;
      expv[49] = 101'h038e31a3885be32b6b0b7c6569;
      expv[50] = 101'h0bf211a3885be32b692ccddca8;
      expv[51] = 101'h054338c2e9666ee542b649cbc9;
      expv[52] = 101'h18716b1935b24e5e42b649cbd1;
      expv[53] = 101'h016efb15c5b24e5e439036a351;
      expv[54] = 101'h1b9947a57c81b51a8b9036a351;
      expv[55] = 101'h07393a274b52e8746b9036a351;
      expv[56] = 101'h1318271f6429dfeae0a9f3f638;
      expv[57] = 101'h040d9558c54f9fb1c8a9f3f638;
      expv[58] = 101'h1395e770e54f9fb1cb3ddb4999;
      expv[59] = 101'h0eb558b509eeda4cc33ddb4999;
      expv[60] = 101'h0e4359b6f4ec3ad241c12d4131;
      expv[61] = 101'h01825fb53e096a09a1c12d4131;
      expv[62] = 101'h096ee7a33e096a09abc12d4131;
      expv[63] = 101'h1d440db0ce096a09a2dfe3de31;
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
