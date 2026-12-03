// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 101;
  localparam OW = 307;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  picorv32 dut (
    .clk(clk),
    .resetn(in_vec[100:100]),
    .mem_ready(in_vec[99:99]),
    .mem_rdata(in_vec[98:67]),
    .pcpi_wr(in_vec[66:66]),
    .pcpi_rd(in_vec[65:34]),
    .pcpi_wait(in_vec[33:33]),
    .pcpi_ready(in_vec[32:32]),
    .irq(in_vec[31:0]),
    .trap(out_vec[306:306]),
    .mem_valid(out_vec[305:305]),
    .mem_instr(out_vec[304:304]),
    .mem_addr(out_vec[303:272]),
    .mem_wdata(out_vec[271:240]),
    .mem_wstrb(out_vec[239:236]),
    .mem_la_read(out_vec[235:235]),
    .mem_la_write(out_vec[234:234]),
    .mem_la_addr(out_vec[233:202]),
    .mem_la_wdata(out_vec[201:170]),
    .mem_la_wstrb(out_vec[169:166]),
    .pcpi_valid(out_vec[165:165]),
    .pcpi_insn(out_vec[164:133]),
    .pcpi_rs1(out_vec[132:101]),
    .pcpi_rs2(out_vec[100:69]),
    .eoi(out_vec[68:37]),
    .trace_valid(out_vec[36:36]),
    .trace_data(out_vec[35:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 101'h0a6f75e5cdc6c4babb16f41b17;
    stim[1] = 101'h053d80f7aaee2b7c926710372a;
    stim[2] = 101'h1b6a84cc9cdc35ec80c6522fb6;
    stim[3] = 101'h163220198a6d33c53a9faaaffe;
    stim[4] = 101'h1947831ca1187e1c4d614ca97a;
    stim[5] = 101'h139ee9b00a7d14c1bb1e3aee14;
    stim[6] = 101'h1d080424e550ea2a3ea0a1f75e;
    stim[7] = 101'h121b3d4cdf15949c2d7f9cbcd5;
    stim[8] = 101'h17190c0635178b4fefc7a3673c;
    stim[9] = 101'h1974bd8c1f85abc53806dc5b99;
    stim[10] = 101'h1d4491ad803907c251d3a7b689;
    stim[11] = 101'h147e086cb41f9057a2ced4d010;
    stim[12] = 101'h14f9c2a8612ce699f69c5e73d6;
    stim[13] = 101'h14aedf7628166d749824e5b092;
    stim[14] = 101'h1c06880837801385130d950da4;
    stim[15] = 101'h129844204f8b892f10ff7aa265;
    stim[16] = 101'h11573b2f87b394645bcd0be4b2;
    stim[17] = 101'h162d58015eeb7b62872b9b431a;
    stim[18] = 101'h10d84deb3a15f78f5c86803901;
    stim[19] = 101'h1f056352428761f9e5e67dace2;
    stim[20] = 101'h138a28670590cf0b9644ba68e8;
    stim[21] = 101'h1d0a0264b012475921db5e382d;
    stim[22] = 101'h1413ab6857676f350f3759d252;
    stim[23] = 101'h14bde0c158418365403f9f25ae;
    stim[24] = 101'h12be0a6ef6001ac48b6738bf22;
    stim[25] = 101'h13eef387d0363d06c65b230524;
    stim[26] = 101'h1982637318a00c178618b7c395;
    stim[27] = 101'h1e3db9378dc1b7441167b5659b;
    stim[28] = 101'h1b102fb67f2a39be33065cb361;
    stim[29] = 101'h1dd260e792925401e0c29b7d91;
    stim[30] = 101'h145cb96c4b5b0bc60cd7528691;
    stim[31] = 101'h1331edd3240de5ca37b2a30177;
    stim[32] = 101'h1edb19f1c036527b674b0b6718;
    stim[33] = 101'h1184cc1e5bba710f9726485915;
    stim[34] = 101'h11e94e1f566b899047e602e021;
    stim[35] = 101'h1507c8e3f16a27028c76e489ea;
    stim[36] = 101'h13f43715711ee9e3906dafa062;
    stim[37] = 101'h14072670ad23ee50408f46f948;
    stim[38] = 101'h1b220f5f2a791c7ebfc5b80eb8;
    stim[39] = 101'h1760fead49db63a964191e4a1c;
    stim[40] = 101'h1caa3196dee4db80f83926b988;
    stim[41] = 101'h1f6a6c2254e236a2f8d8f4a796;
    stim[42] = 101'h185fd5c9a70c6fee7092bf575d;
    stim[43] = 101'h1c5f13e8350a49fb44bbf6e6a7;
    stim[44] = 101'h18565fd82edb0ec0d598f27fc3;
    stim[45] = 101'h15f3e9f136b809ae58783a86f2;
    stim[46] = 101'h15f01ff891e3f94339c6ef1c16;
    stim[47] = 101'h1eeb1186c2d99293577771c59e;
    stim[48] = 101'h1b978919ee7d45e90d40f1bd6b;
    stim[49] = 101'h1f7dd7a25c87e08761a01f50bb;
    stim[50] = 101'h15b18b44b4c33ae60a3a911257;
    stim[51] = 101'h10b2231ea2c39167508e85d793;
    stim[52] = 101'h1dbab6c0e819937f4967743c32;
    stim[53] = 101'h18b0f5a0bad1c5b2918e600f6c;
    stim[54] = 101'h13a2bfa4587f4ab421260681ed;
    stim[55] = 101'h175c01f44d01f10f33b7945488;
    stim[56] = 101'h1ab4eb8ae4b7273639ca7400cb;
    stim[57] = 101'h16b152331714e83d46d506c955;
    stim[58] = 101'h195d496309b030375571628203;
    stim[59] = 101'h0c63565a134af42722f770cc08;
    stim[60] = 101'h1a77a661dee9da20a3be878c3f;
    stim[61] = 101'h10f20ee2a39233c85081c2e341;
    stim[62] = 101'h1c70d28ece9232478194591d1b;
    stim[63] = 101'h14c2d783ff2c63f925418b2b59;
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
      expv[0] = 307'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx;
      expv[1] = 307'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[2] = 307'hxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[3] = 307'hxxxxxxxxxxxxxxxxxx80000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[4] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[5] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[6] = 307'h100000000xxxxxxxx080000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[7] = 307'h300000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[8] = 307'h700000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[9] = 307'h700000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[10] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[11] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[12] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[13] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[14] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[15] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[16] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[17] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[18] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[19] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[20] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[21] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[22] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[23] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[24] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[25] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[26] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[27] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[28] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[29] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[30] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[31] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[32] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[33] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[34] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[35] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[36] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[37] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[38] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[39] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[40] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[41] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[42] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[43] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[44] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[45] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[46] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[47] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[48] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[49] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[50] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[51] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[52] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[53] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[54] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[55] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[56] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[57] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[58] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[59] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[60] = 307'h100000004xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[61] = 307'h100000004xxxxxxxx080000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[62] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[63] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
