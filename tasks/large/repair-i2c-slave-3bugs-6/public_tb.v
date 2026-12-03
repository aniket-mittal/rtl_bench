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
    stim[0] = 52'hd7fec3c70d904;
    stim[1] = 52'he445fd293dec9;
    stim[2] = 52'h667b64a15d08e;
    stim[3] = 52'h7a1b19a6e9e1f;
    stim[4] = 52'h5016e7a478233;
    stim[5] = 52'h090e22fb7f9f6;
    stim[6] = 52'h66fb431c3828f;
    stim[7] = 52'h44dcced2dfdad;
    stim[8] = 52'h7c93c0bde544c;
    stim[9] = 52'h69d42c1eae97d;
    stim[10] = 52'h5894918420e03;
    stim[11] = 52'h6c190ad2e92f7;
    stim[12] = 52'h149349e738f61;
    stim[13] = 52'h41b14a02a8539;
    stim[14] = 52'h1c46683af0de7;
    stim[15] = 52'h73a165a336302;
    stim[16] = 52'h1bef31d13ca3a;
    stim[17] = 52'h17243845fef67;
    stim[18] = 52'h0068ab1a00e0c;
    stim[19] = 52'h2d69882b1daa4;
    stim[20] = 52'h1e26109b5cf43;
    stim[21] = 52'h64159011a65cd;
    stim[22] = 52'h2accb81836a3f;
    stim[23] = 52'h3b1f69879f9c9;
    stim[24] = 52'h05c2684693605;
    stim[25] = 52'h74e9c4dcb7c8f;
    stim[26] = 52'h4309416e23f9b;
    stim[27] = 52'h6ac60f8bcc231;
    stim[28] = 52'h4178e63bf28d2;
    stim[29] = 52'h6ae2d649893bd;
    stim[30] = 52'h422281c460f96;
    stim[31] = 52'h06528f412183d;
    stim[32] = 52'h0db9b28df747a;
    stim[33] = 52'h41064177ec641;
    stim[34] = 52'h30f7facb82495;
    stim[35] = 52'h186f1638e2647;
    stim[36] = 52'h16f946e3102db;
    stim[37] = 52'h156c133590770;
    stim[38] = 52'h0d8d85fe3e3e6;
    stim[39] = 52'h097c3af835cb2;
    stim[40] = 52'h1ab9e9bae83e1;
    stim[41] = 52'h3eba757503647;
    stim[42] = 52'h7d30a8b64889a;
    stim[43] = 52'h165f4a3b3524c;
    stim[44] = 52'h6932a5b4f8479;
    stim[45] = 52'h7b9e8b53016f0;
    stim[46] = 52'h287cc52e2258a;
    stim[47] = 52'h257d3d0c0d393;
    stim[48] = 52'h303be8b871a5c;
    stim[49] = 52'h7ce9f283ebc4a;
    stim[50] = 52'h2df61c0dc78bf;
    stim[51] = 52'h4d5bd9602b778;
    stim[52] = 52'h65cbac65a9143;
    stim[53] = 52'h12cee25c56e8c;
    stim[54] = 52'h1001c91247325;
    stim[55] = 52'h5f6eb3f547a02;
    stim[56] = 52'h348d71d557ae5;
    stim[57] = 52'h79ed6342d790a;
    stim[58] = 52'h765c5f5b15e09;
    stim[59] = 52'h7e482953d9161;
    stim[60] = 52'h76a7b22a00662;
    stim[61] = 52'h60d2bd0b3a747;
    stim[62] = 52'h4658009d1f9c9;
    stim[63] = 52'h5e49a158458ce;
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
      expv[36] = 86'h3c00010000000000000041;
      expv[37] = 86'h3c00010000000000000041;
      expv[38] = 86'h3c00010000000000000041;
      expv[39] = 86'h3c00010000000000000041;
      expv[40] = 86'h3c00010000000000000041;
      expv[41] = 86'h3c00010000000000000041;
      expv[42] = 86'h3c00010000000000000041;
      expv[43] = 86'h3c00010000000000000041;
      expv[44] = 86'h3c00010000000000000041;
      expv[45] = 86'h3c00010000000000000041;
      expv[46] = 86'h3c00010000000000000041;
      expv[47] = 86'h3c00010000000000000041;
      expv[48] = 86'h3c00010000000000000041;
      expv[49] = 86'h3c00010000000000000041;
      expv[50] = 86'h3c00010000000000000041;
      expv[51] = 86'h3c00010000000000000041;
      expv[52] = 86'h3c00010000000000000041;
      expv[53] = 86'h3c00010000000000000041;
      expv[54] = 86'h3c00010000000000000041;
      expv[55] = 86'h3c00010000000000000041;
      expv[56] = 86'h3c00010000000000000041;
      expv[57] = 86'h3c00010000000000000041;
      expv[58] = 86'h3c00010000000000000041;
      expv[59] = 86'h3c00010000000000000041;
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
