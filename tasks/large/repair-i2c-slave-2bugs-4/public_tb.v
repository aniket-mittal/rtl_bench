// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 52;
  localparam OW = 86;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_slave_axil_master dut (
    .clk(clk),
    .rst(in_vec[51:51]),
    .i2c_scl_i(in_vec[50:50]),
    .i2c_sda_i(in_vec[49:49]),
    .m_axil_awready(in_vec[48:48]),
    .m_axil_wready(in_vec[47:47]),
    .m_axil_bresp(in_vec[46:45]),
    .m_axil_bvalid(in_vec[44:44]),
    .m_axil_arready(in_vec[43:43]),
    .m_axil_rdata(in_vec[42:11]),
    .m_axil_rresp(in_vec[10:9]),
    .m_axil_rvalid(in_vec[8:8]),
    .enable(in_vec[7:7]),
    .device_address(in_vec[6:0]),
    .i2c_scl_o(out_vec[85:85]),
    .i2c_scl_t(out_vec[84:84]),
    .i2c_sda_o(out_vec[83:83]),
    .i2c_sda_t(out_vec[82:82]),
    .m_axil_awaddr(out_vec[81:66]),
    .m_axil_awprot(out_vec[65:63]),
    .m_axil_awvalid(out_vec[62:62]),
    .m_axil_wdata(out_vec[61:30]),
    .m_axil_wstrb(out_vec[29:26]),
    .m_axil_wvalid(out_vec[25:25]),
    .m_axil_bready(out_vec[24:24]),
    .m_axil_araddr(out_vec[23:8]),
    .m_axil_arprot(out_vec[7:5]),
    .m_axil_arvalid(out_vec[4:4]),
    .m_axil_rready(out_vec[3:3]),
    .busy(out_vec[2:2]),
    .bus_addressed(out_vec[1:1]),
    .bus_active(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 52'haa50ff17133b1;
    stim[1] = 52'hcec0252864c3e;
    stim[2] = 52'h3ed0bd9023362;
    stim[3] = 52'h4218eea3fb475;
    stim[4] = 52'h3e65fafc3a05b;
    stim[5] = 52'h0ab1934ca1112;
    stim[6] = 52'h3becdd75ed9b5;
    stim[7] = 52'h7e8a72ebbba84;
    stim[8] = 52'h50ae97a8886f7;
    stim[9] = 52'h7d830af83f322;
    stim[10] = 52'h0b6d321858795;
    stim[11] = 52'h7cde5d9c4294c;
    stim[12] = 52'h3dfbace84c156;
    stim[13] = 52'h3c9ddebcd0018;
    stim[14] = 52'h4ad628e3af374;
    stim[15] = 52'h709b81755af13;
    stim[16] = 52'h38d9f63678ae7;
    stim[17] = 52'h554a9ef2beef9;
    stim[18] = 52'h146138beec67a;
    stim[19] = 52'h32440e815dcdc;
    stim[20] = 52'h7c1be50c06663;
    stim[21] = 52'h76317341c89fc;
    stim[22] = 52'h1a26e4c103911;
    stim[23] = 52'h0f4409716ab18;
    stim[24] = 52'h09e42914cca60;
    stim[25] = 52'h5dfc24b31f551;
    stim[26] = 52'h657e677dcbc5a;
    stim[27] = 52'h7e240762c5788;
    stim[28] = 52'h3f6c7d7188141;
    stim[29] = 52'h6170f5d367ad8;
    stim[30] = 52'h5287c0ca6fc20;
    stim[31] = 52'h42a59a7ee49df;
    stim[32] = 52'h0cd4cf36d8781;
    stim[33] = 52'h6a59000cfa43d;
    stim[34] = 52'h7ee9b8431d4f7;
    stim[35] = 52'h5da2d15b10556;
    stim[36] = 52'h3063026d4577b;
    stim[37] = 52'h3e9789c30b7be;
    stim[38] = 52'h7dfb2e5ddd590;
    stim[39] = 52'h260d6c3a5b928;
    stim[40] = 52'h6af0212cc9164;
    stim[41] = 52'h66a9ad66df8ce;
    stim[42] = 52'h31f7401093a9c;
    stim[43] = 52'h6b4c0b1989574;
    stim[44] = 52'h20b77cdabf7d4;
    stim[45] = 52'h05d38ada2d715;
    stim[46] = 52'h6b149338bc3f1;
    stim[47] = 52'h575f808894351;
    stim[48] = 52'h661671f82b84d;
    stim[49] = 52'h782fc4555225b;
    stim[50] = 52'h31b4772984f83;
    stim[51] = 52'h66734e24a5862;
    stim[52] = 52'h47e9f27779495;
    stim[53] = 52'h236f3305d03fe;
    stim[54] = 52'h46f8d17e83ac6;
    stim[55] = 52'h059e0042bbdde;
    stim[56] = 52'h040531dae3d75;
    stim[57] = 52'h171077fb1bea8;
    stim[58] = 52'h40b6fad6cd88e;
    stim[59] = 52'h6092a7ea6d770;
    stim[60] = 52'h0b450313b4392;
    stim[61] = 52'h5e5a82a840ed2;
    stim[62] = 52'h3c3c8f564507d;
    stim[63] = 52'h05ace341462a9;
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
      expv[0] = 86'h3c00010000000000000040;
      expv[1] = 86'h3c00010000000000000040;
      expv[2] = 86'h3c00010000000000000040;
      expv[3] = 86'h3c00010000000000000040;
      expv[4] = 86'h3c00010000000000000040;
      expv[5] = 86'h3c00010000000000000040;
      expv[6] = 86'h3c00010000000000000040;
      expv[7] = 86'h3c00010000000000000040;
      expv[8] = 86'h3c00010000000000000040;
      expv[9] = 86'h3c00010000000000000040;
      expv[10] = 86'h3c00010000000000000040;
      expv[11] = 86'h3c00010000000000000040;
      expv[12] = 86'h3c00010000000000000040;
      expv[13] = 86'h3c00010000000000000040;
      expv[14] = 86'h3c00010000000000000040;
      expv[15] = 86'h3c00010000000000000040;
      expv[16] = 86'h3c00010000000000000040;
      expv[17] = 86'h3c00010000000000000040;
      expv[18] = 86'h3c00010000000000000040;
      expv[19] = 86'h3c00010000000000000040;
      expv[20] = 86'h3c00010000000000000040;
      expv[21] = 86'h3c00010000000000000040;
      expv[22] = 86'h3c00010000000000000040;
      expv[23] = 86'h3c00010000000000000040;
      expv[24] = 86'h3c00010000000000000040;
      expv[25] = 86'h3c00010000000000000040;
      expv[26] = 86'h3c00010000000000000040;
      expv[27] = 86'h3c00010000000000000040;
      expv[28] = 86'h3c00010000000000000041;
      expv[29] = 86'h3c00010000000000000041;
      expv[30] = 86'h3c00010000000000000041;
      expv[31] = 86'h3c00010000000000000041;
      expv[32] = 86'h3c00010000000000000040;
      expv[33] = 86'h3c00010000000000000040;
      expv[34] = 86'h3c00010000000000000040;
      expv[35] = 86'h3c00010000000000000040;
      expv[36] = 86'h3c00010000000000000040;
      expv[37] = 86'h3c00010000000000000040;
      expv[38] = 86'h3c00010000000000000040;
      expv[39] = 86'h3c00010000000000000040;
      expv[40] = 86'h3c00010000000000000040;
      expv[41] = 86'h3c00010000000000000040;
      expv[42] = 86'h3c00010000000000000040;
      expv[43] = 86'h3c00010000000000000040;
      expv[44] = 86'h3c00010000000000000040;
      expv[45] = 86'h3c00010000000000000040;
      expv[46] = 86'h3c00010000000000000040;
      expv[47] = 86'h3c00010000000000000040;
      expv[48] = 86'h3c00010000000000000040;
      expv[49] = 86'h3c00010000000000000040;
      expv[50] = 86'h3c00010000000000000040;
      expv[51] = 86'h3c00010000000000000040;
      expv[52] = 86'h3c00010000000000000040;
      expv[53] = 86'h3c00010000000000000040;
      expv[54] = 86'h3c00010000000000000040;
      expv[55] = 86'h3c00010000000000000040;
      expv[56] = 86'h3c00010000000000000040;
      expv[57] = 86'h3c00010000000000000040;
      expv[58] = 86'h3c00010000000000000040;
      expv[59] = 86'h3c00010000000000000040;
      expv[60] = 86'h3c00010000000000000041;
      expv[61] = 86'h3c00010000000000000041;
      expv[62] = 86'h3c00010000000000000041;
      expv[63] = 86'h3c00010000000000000041;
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
