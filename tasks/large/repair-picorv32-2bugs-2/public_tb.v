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
    stim[0] = 101'h040a388700184f6e7896e17e74;
    stim[1] = 101'h044b16ec1ee06e463add8491a3;
    stim[2] = 101'h105fe5dbd0132144179724b040;
    stim[3] = 101'h16251566ddecd1c64cfe3f416a;
    stim[4] = 101'h1a34a1b897ad26fda37a9efcd5;
    stim[5] = 101'h1aa33f60e680adf5f72d08f06a;
    stim[6] = 101'h119cd2190a20a8f20dcb5c8b80;
    stim[7] = 101'h1783bbe3a3626238fb736de024;
    stim[8] = 101'h10d5910e1da7488b2d36093168;
    stim[9] = 101'h12c9414a12fbed112b9b7c16f0;
    stim[10] = 101'h1ff78dce691a0258d58b23a1aa;
    stim[11] = 101'h1f51072110ba27e28ebc0532bb;
    stim[12] = 101'h19f4fde27d3b8a4639ec818985;
    stim[13] = 101'h12d788ec66dddc043a1e11a5ee;
    stim[14] = 101'h1f66e5c43838ba5170ae57722e;
    stim[15] = 101'h12ab30dba931dbdd7d441123cb;
    stim[16] = 101'h1d1239e3cc90d1c144c6fdb2cd;
    stim[17] = 101'h1c83657f01b20413708fffbcbf;
    stim[18] = 101'h165ff3d323cbffda1c069ea664;
    stim[19] = 101'h1b4f71922999179dd7a2cc8486;
    stim[20] = 101'h1030518551245b5b69148f38c2;
    stim[21] = 101'h1d1bc15d04c7fcb6f4d920484d;
    stim[22] = 101'h1f178d5d78cb4cc7d044ba79b5;
    stim[23] = 101'h13866783e6784e185f1785bcff;
    stim[24] = 101'h19e312705a06439245053fee2d;
    stim[25] = 101'h1173259c31affc475d8ac4a8f0;
    stim[26] = 101'h113cb092d365fe6b81ae7f282c;
    stim[27] = 101'h15384fbb032dac4195a2496deb;
    stim[28] = 101'h13d768c13f402f42038008f4b8;
    stim[29] = 101'h18bfc84824a216d21a08b5bc72;
    stim[30] = 101'h11a025e251dba47ae1ced2aa4d;
    stim[31] = 101'h1a4202dc730d97724ca8fa0457;
    stim[32] = 101'h10e94e8b1caa4f4c0fb1e61fd8;
    stim[33] = 101'h161a22e75e216d35b8eb46139b;
    stim[34] = 101'h1faf18ef061383f67739a3a19f;
    stim[35] = 101'h17f521e9b420be1494317462d5;
    stim[36] = 101'h1516c03cec0a8272576749fbf0;
    stim[37] = 101'h17baeef3f517c1dc03eaf1572d;
    stim[38] = 101'h1fe33a8b6462e27db0ddade4ff;
    stim[39] = 101'h12d9ece966a967d25bc41031f9;
    stim[40] = 101'h1ae2de8f052104b03b72efa7b4;
    stim[41] = 101'h12a539d8ad6895ffd5373dc4c9;
    stim[42] = 101'h161011138600fc01f7ec53ac8b;
    stim[43] = 101'h186050c18986410f243bc3dd40;
    stim[44] = 101'h1e4699ae61589c0bf538e57250;
    stim[45] = 101'h1b9c1bf1db455bb3ada0afa2ee;
    stim[46] = 101'h1032ba5cddbbc7d6b967513788;
    stim[47] = 101'h1bd462b8bf400f86c92a2f340f;
    stim[48] = 101'h1c5a51cdf2b59c7a4fcd16d6ed;
    stim[49] = 101'h19bb8d2459ac9062fdc0d87887;
    stim[50] = 101'h10220803f5e36c8371963cd8bd;
    stim[51] = 101'h125e543a550a55341a38b7b3d5;
    stim[52] = 101'h14dddb2f210f04f0924ce4e050;
    stim[53] = 101'h1ce32e2ff274047f93a6d6871d;
    stim[54] = 101'h17e029f96ec7d21ede3d498a04;
    stim[55] = 101'h10f0c18945dd4e4b97c3cbf7ff;
    stim[56] = 101'h1e8de06a7266a59fd8fd8f7043;
    stim[57] = 101'h1f2b059ce139f3d929d3d02d2c;
    stim[58] = 101'h1f8070e557c030c2062d1f607c;
    stim[59] = 101'h18668877752f0fad68c60f1b6b;
    stim[60] = 101'h10bf07e00cf4c000137b9cfbe3;
    stim[61] = 101'h18a8a8e0b2cc46f2fc4fc07e91;
    stim[62] = 101'h17bb69b5aff556dad34d7680bf;
    stim[63] = 101'h18b490a20d95c9eda64faa9429;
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
