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
    stim[0] = 101'h09328ecf05e43d06e853a81920;
    stim[1] = 101'h0da55ef1cc253137a6c75f79d8;
    stim[2] = 101'h1325aba9a7a9071bee61640d3d;
    stim[3] = 101'h188b76066cff4de28ac7526793;
    stim[4] = 101'h119d449013eb808b0a52d1cd6e;
    stim[5] = 101'h1ed5b9c785092751eb900bbdab;
    stim[6] = 101'h12a385fe60a866c6e7a11f1034;
    stim[7] = 101'h11bf361c0b108e4fe1adde5073;
    stim[8] = 101'h141f9f30181559889e4bbe3491;
    stim[9] = 101'h1917d420d2b72af96a5d6e7b48;
    stim[10] = 101'h1f4ec80e9aaef68f1785371388;
    stim[11] = 101'h15601db25b551c3506c51e648d;
    stim[12] = 101'h1bbd879e75424fed4a222c8b7b;
    stim[13] = 101'h15ac8290aeaa2dfe989c12f15f;
    stim[14] = 101'h1747be8dad275eba6e2e3df502;
    stim[15] = 101'h14669213d5eb6b574466d38d6d;
    stim[16] = 101'h15b6e467a39c96b912deb61f56;
    stim[17] = 101'h1fdbaf7fe279a9b97a0d1c46ee;
    stim[18] = 101'h1dc595c5a8d01fdea07fa88c1a;
    stim[19] = 101'h1837b60fd6bb6fa555d5488dee;
    stim[20] = 101'h1141f5e41732848c0ac96b52fc;
    stim[21] = 101'h1549cb17c3a163c8459be0feb1;
    stim[22] = 101'h1e2b7215f2ebd6c504a5cf2f88;
    stim[23] = 101'h1e1a42dbdc973be1db3de4005f;
    stim[24] = 101'h17cbd56868088dc45fa6f8076f;
    stim[25] = 101'h10ab6cf178fa6890a5a8ccf300;
    stim[26] = 101'h0ee048cfa4c3755889df80ab50;
    stim[27] = 101'h1c98e765d46cbac276d351a163;
    stim[28] = 101'h13f4b05f37cf82fc0a4f917726;
    stim[29] = 101'h1b52c3f574bc83305574f13c02;
    stim[30] = 101'h10b833e2e8da05007bd280513b;
    stim[31] = 101'h1e97d99ab8417ccbce38126d6a;
    stim[32] = 101'h1fffa7833f11e722b51eed4322;
    stim[33] = 101'h1aa8a9c528b869df2e97aa853e;
    stim[34] = 101'h12d430d836b7c119ff7306dddd;
    stim[35] = 101'h133e70369d5d05c7e1766fd5d3;
    stim[36] = 101'h1c8dd80ca8b08689e9a296e5fd;
    stim[37] = 101'h1190e3230c13723bf75441032a;
    stim[38] = 101'h17eb44476cc6c4d6cf4ed8bd8e;
    stim[39] = 101'h1707dd738ee55753a45069a411;
    stim[40] = 101'h148e19264f70beb81b6360ac2d;
    stim[41] = 101'h1c842b556f1184a08b734a3235;
    stim[42] = 101'h1971162a54a81e45695e7a78e6;
    stim[43] = 101'h1c592c11835b8cea1ba0a821e1;
    stim[44] = 101'h10ee30c6235e43c45d4e6a54da;
    stim[45] = 101'h1f7781c44b5ec0ce0bcb30da0a;
    stim[46] = 101'h16176857e28c8e36945260cd8a;
    stim[47] = 101'h1fba9524a34f1c3713615670e9;
    stim[48] = 101'h14f7468e6a88ba06ddea4bcbbf;
    stim[49] = 101'h154f52bdd34e41c0ce0a3cc36f;
    stim[50] = 101'h112d10bac4fe7cdfc05663263c;
    stim[51] = 101'h13a49ee6dbbb0364047c2667a9;
    stim[52] = 101'h14b97a2c9961a58f03fb159bda;
    stim[53] = 101'h1699b02ebabe4c11094bc0bf1b;
    stim[54] = 101'h101b4f7e01a3240630cbecfdfb;
    stim[55] = 101'h1e84605fdbe244b91b8eb273e8;
    stim[56] = 101'h124bb8e01c9db13a96469388e3;
    stim[57] = 101'h1645bc67bff83b41f277122490;
    stim[58] = 101'h1446570ac5e943665f7a9be9f7;
    stim[59] = 101'h18bd36f2433ea9d57a33c47301;
    stim[60] = 101'h1b6973b58404eb1a393da4e803;
    stim[61] = 101'h14f281cf0679b522dc2f890d19;
    stim[62] = 101'h1ab7bc712d6c218e960f71ba1b;
    stim[63] = 101'h1116e8d4ae41271eda96d0d989;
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
      expv[27] = 307'h100000004xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[28] = 307'h100000004xxxxxxxx080000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[29] = 307'h300000000xxxxxxxx000000000xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[30] = 307'h100000000xxxxxxxx0xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[31] = 307'h100000000xxxxxxxx080000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
      expv[32] = 307'h300000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
      expv[60] = 307'h500000004xxxxxxxx000000001xxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx00000000xxxxxxxxx;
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
