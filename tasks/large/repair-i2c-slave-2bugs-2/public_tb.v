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
    stim[0] = 52'h92729666f56be;
    stim[1] = 52'haef02f9491487;
    stim[2] = 52'h0b746baa1a7ee;
    stim[3] = 52'h4996273ebcee3;
    stim[4] = 52'h138766ee055be;
    stim[5] = 52'h543c932e63fa5;
    stim[6] = 52'h41798e87dacc9;
    stim[7] = 52'h4f39d1e44ed60;
    stim[8] = 52'h654b42e989625;
    stim[9] = 52'h21dd2c9ad27f9;
    stim[10] = 52'h36d0d06de7405;
    stim[11] = 52'h4e1878c1d84dc;
    stim[12] = 52'h64438889ecb79;
    stim[13] = 52'h33177e8715721;
    stim[14] = 52'h13cd5813c1a0d;
    stim[15] = 52'h6fbc59109dd4f;
    stim[16] = 52'h35d8266ccd6e9;
    stim[17] = 52'h33fa725e92fd0;
    stim[18] = 52'h5d394a298c17f;
    stim[19] = 52'h737a0c464618f;
    stim[20] = 52'h6db482078fa1c;
    stim[21] = 52'h26bcbd8b22e56;
    stim[22] = 52'h49d37ab1145a6;
    stim[23] = 52'h626008a6ffe50;
    stim[24] = 52'h66b766927dbb7;
    stim[25] = 52'h0ff282239a36c;
    stim[26] = 52'h7c94f0a4940b1;
    stim[27] = 52'h42674349d68b0;
    stim[28] = 52'h53a4f97e3760e;
    stim[29] = 52'h26350446e9b75;
    stim[30] = 52'h00f598f53d553;
    stim[31] = 52'h037d4330c4e2c;
    stim[32] = 52'h5233b12a90b44;
    stim[33] = 52'h438080d771245;
    stim[34] = 52'h7ff47e2a94a24;
    stim[35] = 52'h143092f5d1cc5;
    stim[36] = 52'h91757a1ab063c;
    stim[37] = 52'h16705f96c87c7;
    stim[38] = 52'h676807588cc4f;
    stim[39] = 52'h549ea053b6437;
    stim[40] = 52'h05b05eb2ba4fe;
    stim[41] = 52'h3e10d153af26b;
    stim[42] = 52'h6a84c3ddeabf4;
    stim[43] = 52'h4956de1f0b170;
    stim[44] = 52'h7bdaf1a3ce6bc;
    stim[45] = 52'h506c7a99857cb;
    stim[46] = 52'h62f8b3f84d911;
    stim[47] = 52'h158f4a80ae990;
    stim[48] = 52'h64d649832c541;
    stim[49] = 52'h5c8f4060e7ef3;
    stim[50] = 52'h3f2e3e7bba1c2;
    stim[51] = 52'h52b99ce2bd8de;
    stim[52] = 52'h370bf49c8bbad;
    stim[53] = 52'h097c6d8448ddf;
    stim[54] = 52'h0140e57567c38;
    stim[55] = 52'h755cc4553008c;
    stim[56] = 52'h446a409965049;
    stim[57] = 52'h2f2533a07d8e4;
    stim[58] = 52'h523f6d5a11c54;
    stim[59] = 52'h2677b12d7a185;
    stim[60] = 52'h0dcf39dfa8a77;
    stim[61] = 52'h0cbe0e9addaff;
    stim[62] = 52'h7c15e9bfd4394;
    stim[63] = 52'h1a13988c2e59a;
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
      expv[8] = 86'h3c00010000000000000041;
      expv[9] = 86'h3c00010000000000000041;
      expv[10] = 86'h3c00010000000000000041;
      expv[11] = 86'h3c00010000000000000041;
      expv[12] = 86'h3c00010000000000000041;
      expv[13] = 86'h3c00010000000000000041;
      expv[14] = 86'h3c00010000000000000041;
      expv[15] = 86'h3c00010000000000000041;
      expv[16] = 86'h3c00010000000000000041;
      expv[17] = 86'h3c00010000000000000041;
      expv[18] = 86'h3c00010000000000000041;
      expv[19] = 86'h3c00010000000000000041;
      expv[20] = 86'h3c00010000000000000041;
      expv[21] = 86'h3c00010000000000000041;
      expv[22] = 86'h3c00010000000000000041;
      expv[23] = 86'h3c00010000000000000041;
      expv[24] = 86'h3c00010000000000000041;
      expv[25] = 86'h3c00010000000000000041;
      expv[26] = 86'h3c00010000000000000041;
      expv[27] = 86'h3c00010000000000000041;
      expv[28] = 86'h3c00010000000000000041;
      expv[29] = 86'h3c00010000000000000041;
      expv[30] = 86'h3c00010000000000000041;
      expv[31] = 86'h3c00010000000000000041;
      expv[32] = 86'h3c00010000000000000041;
      expv[33] = 86'h3c00010000000000000041;
      expv[34] = 86'h3c00010000000000000041;
      expv[35] = 86'h3c00010000000000000041;
      expv[36] = 86'h3c00010000000000000041;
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
      expv[60] = 86'h3c00010000000000000040;
      expv[61] = 86'h3c00010000000000000040;
      expv[62] = 86'h3c00010000000000000040;
      expv[63] = 86'h3c00010000000000000040;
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
