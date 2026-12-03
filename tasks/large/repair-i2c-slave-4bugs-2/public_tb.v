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
    stim[0] = 52'h9cb9b1c05b6af;
    stim[1] = 52'hda42753676b55;
    stim[2] = 52'h132ca354bf1b8;
    stim[3] = 52'h648bc1fca3b9a;
    stim[4] = 52'h0e8bdf97c4b17;
    stim[5] = 52'h3d6eb95169d2b;
    stim[6] = 52'h3de89e71a192a;
    stim[7] = 52'h5f04057bb8748;
    stim[8] = 52'h034170e173fa3;
    stim[9] = 52'h329b81a696fa3;
    stim[10] = 52'h2ee1f63aa1f9c;
    stim[11] = 52'h0992f3f8c991b;
    stim[12] = 52'h2461fd7baef02;
    stim[13] = 52'h3527647c0936f;
    stim[14] = 52'h6e4760d0f90f5;
    stim[15] = 52'h025172057d234;
    stim[16] = 52'h62a7fb9fa74d6;
    stim[17] = 52'h386e01d0db872;
    stim[18] = 52'h60ad15a497745;
    stim[19] = 52'h40f6f1f973629;
    stim[20] = 52'h399f58d65e8bc;
    stim[21] = 52'h66f310b8e0e46;
    stim[22] = 52'h553cf3cfbcaf4;
    stim[23] = 52'h4164ccc02159c;
    stim[24] = 52'h3d2581e85e921;
    stim[25] = 52'h229cfc9a02e47;
    stim[26] = 52'h3db81d95c1153;
    stim[27] = 52'h2b3545ca9aa35;
    stim[28] = 52'h1f20591de9644;
    stim[29] = 52'h120880ab66996;
    stim[30] = 52'h14e58ce49bb69;
    stim[31] = 52'h3ceace89ea02b;
    stim[32] = 52'h4f082fa6b8594;
    stim[33] = 52'h797d68fa7ddd5;
    stim[34] = 52'h368fe4b960aba;
    stim[35] = 52'h083910d845eb3;
    stim[36] = 52'h13de70ef92e02;
    stim[37] = 52'h4cc6a57ff7601;
    stim[38] = 52'h4167586c765bc;
    stim[39] = 52'h07e0c8f758e1f;
    stim[40] = 52'h329eae7357ea0;
    stim[41] = 52'h38d7195ff5c92;
    stim[42] = 52'h13bb0de38882d;
    stim[43] = 52'h1bc7238a5a7b0;
    stim[44] = 52'hc00c99c98d8f7;
    stim[45] = 52'h58496f5d4c99b;
    stim[46] = 52'h49af9efe08385;
    stim[47] = 52'h6c82734a30d11;
    stim[48] = 52'h5ffda2ffa08bb;
    stim[49] = 52'h18bfe687445a2;
    stim[50] = 52'h7920c7178973b;
    stim[51] = 52'h07e1fae730ace;
    stim[52] = 52'h1f5f0077afeeb;
    stim[53] = 52'h3bf180bbf411f;
    stim[54] = 52'h64552e4afa771;
    stim[55] = 52'h35736ac36ae7e;
    stim[56] = 52'h24b12d4062d1a;
    stim[57] = 52'h04e80dff826b7;
    stim[58] = 52'h25663aec89887;
    stim[59] = 52'h10b481eaaad84;
    stim[60] = 52'h533e212e73b34;
    stim[61] = 52'h2fdc9f9e107b9;
    stim[62] = 52'h7435aaf5bc80f;
    stim[63] = 52'h3f643f2616e22;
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
      expv[28] = 86'h3c00010000000000000040;
      expv[29] = 86'h3c00010000000000000040;
      expv[30] = 86'h3c00010000000000000040;
      expv[31] = 86'h3c00010000000000000040;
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
