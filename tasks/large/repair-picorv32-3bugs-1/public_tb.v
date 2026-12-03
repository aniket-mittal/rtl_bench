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
    stim[0] = 101'h08e77aabdc707a677098273781;
    stim[1] = 101'h0c24258c74db087e019cdcce26;
    stim[2] = 101'h162395b1863444d46613c868b4;
    stim[3] = 101'h14464ddf057f90c563f6185ba4;
    stim[4] = 101'h13821500873b691fce4a671844;
    stim[5] = 101'h1fe79e23ca4f4dc6523eee0728;
    stim[6] = 101'h1f69e131136db5734871bd0e17;
    stim[7] = 101'h1c00d52a71038f2f2af112ba43;
    stim[8] = 101'h135268a4c3b06c19768fc6e2f2;
    stim[9] = 101'h146916e153f81554595a23efff;
    stim[10] = 101'h1a3508836a8df56393b04874e0;
    stim[11] = 101'h112c253acc9fc8c197a225dc5b;
    stim[12] = 101'h1e44128a7c151f47a2ea4d42da;
    stim[13] = 101'h1dfa29c7404fe9f1064d851efa;
    stim[14] = 101'h1e6e8317c33f0028dd56c0e9ea;
    stim[15] = 101'h1fd78e025880a349fdc7b61a99;
    stim[16] = 101'h1b9e820a152e771bac3543d50e;
    stim[17] = 101'h14e33c39b38874c9c9516453fc;
    stim[18] = 101'h117d2764b5466358b48330466b;
    stim[19] = 101'h1114640830d5ff75dd202f28d9;
    stim[20] = 101'h1f9c52f9cb934377295970635c;
    stim[21] = 101'h1a7254d97010f687397913c65a;
    stim[22] = 101'h1224d1aedf3de4ead2166002bd;
    stim[23] = 101'h1ca822def4fdcb1562b55db6c4;
    stim[24] = 101'h1605fcea3b94b089f4e6c82c6e;
    stim[25] = 101'h1f1653fa519bada9730aabd924;
    stim[26] = 101'h1564bc885c3b5af7469e01ac40;
    stim[27] = 101'h1c4af88b6429778bb77e22b282;
    stim[28] = 101'h070234b8bbd103c7112d186a94;
    stim[29] = 101'h1dab1f8001c001c8de90f91eb1;
    stim[30] = 101'h1a79d38f6960d3738f7c95a2c9;
    stim[31] = 101'h16356ff46573abd2162e77e839;
    stim[32] = 101'h17d59cdda66c69507d3b528c3a;
    stim[33] = 101'h1f5e4d9560ee416237bd5725bf;
    stim[34] = 101'h11efafa23732fee006a261105c;
    stim[35] = 101'h10ef48c22ad32b749573ca4853;
    stim[36] = 101'h104f1b81c39be1303a0a2d3c6a;
    stim[37] = 101'h1c14e26e0b86cdb5b21925ddbc;
    stim[38] = 101'h1ac4a74a2e616acae7294b1d03;
    stim[39] = 101'h185b7b6d6990c6f1308df7d162;
    stim[40] = 101'h17fe2cca2d259dd60fd996013e;
    stim[41] = 101'h175c78722f57a58514b31fe227;
    stim[42] = 101'h1015b4074110a4866b03029064;
    stim[43] = 101'h134007f9037a396ad8f7755b56;
    stim[44] = 101'h18fbbb3cff642c10e74598f6f1;
    stim[45] = 101'h1fe0b3bc3cfb43515898ca3874;
    stim[46] = 101'h123a48bc64d8bdd63d67794726;
    stim[47] = 101'h153bd48bd0808e1bfb14fc57e9;
    stim[48] = 101'h18a0af3296e22644496e784d53;
    stim[49] = 101'h0f85381ec7d22a7572195a06cb;
    stim[50] = 101'h1d4578ddb780f9684521571598;
    stim[51] = 101'h13cc03b17da13310081037822d;
    stim[52] = 101'h165160ffb341acdc4dddf2c78a;
    stim[53] = 101'h16a475039995157648a32383a6;
    stim[54] = 101'h174484664dde759dc78650e919;
    stim[55] = 101'h154574102eb03a3e889d9b3d16;
    stim[56] = 101'h139162214a50b567e800c7ed93;
    stim[57] = 101'h1c85fbb93aa8c3a30cd13cc4da;
    stim[58] = 101'h128ea9479ee3c9e2c476b4ea37;
    stim[59] = 101'h10d4c9d15a991ad3c4d796fe95;
    stim[60] = 101'h1eebbf10de0ad8be2b5ff77603;
    stim[61] = 101'h1a854171c75ca0c1965fbac28e;
    stim[62] = 101'h1651aaec2f96bb8c7caa124236;
    stim[63] = 101'h15d889ab6f7c4eb7e0d944c96f;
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
      expv[5] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[6] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[7] = 307'h100000000xxxxxxxx080000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[8] = 307'h300000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[9] = 307'h700000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[10] = 307'h700000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
      expv[29] = 307'h100000004xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[30] = 307'h100000004xxxxxxxx080000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[31] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[32] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[33] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[34] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[35] = 307'h100000000xxxxxxxx080000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[36] = 307'h300000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[37] = 307'h700000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
      expv[50] = 307'h100000004xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[51] = 307'h100000004xxxxxxxx080000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[52] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[53] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[54] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[55] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[56] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[57] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[58] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[59] = 307'h100000000xxxxxxxx080000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[60] = 307'h300000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[61] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[62] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[63] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
