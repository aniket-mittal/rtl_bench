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
    stim[0] = 52'hf9f9f9c1489a4;
    stim[1] = 52'hff4843f7dd371;
    stim[2] = 52'h00b2d8eac4abd;
    stim[3] = 52'h58f5ff5c1bdd7;
    stim[4] = 52'h474b35ef64d0a;
    stim[5] = 52'h1b27e8080e641;
    stim[6] = 52'h61023e804a166;
    stim[7] = 52'h37ec26aba12b0;
    stim[8] = 52'h4751746d213ff;
    stim[9] = 52'h71685e1dba1d8;
    stim[10] = 52'h37cb0dd89d699;
    stim[11] = 52'h49f0a57dd0462;
    stim[12] = 52'h6b7efc59a104f;
    stim[13] = 52'h00cacb758686e;
    stim[14] = 52'h78df1967e0cd5;
    stim[15] = 52'h4fb43183915db;
    stim[16] = 52'h65751c85e981a;
    stim[17] = 52'h200f69d01f91c;
    stim[18] = 52'h2e6f32a257eb6;
    stim[19] = 52'h56b2afa50e43b;
    stim[20] = 52'h1b8360213aec2;
    stim[21] = 52'h64b4b53b1f376;
    stim[22] = 52'h3455764289c20;
    stim[23] = 52'h2f223d5d47c60;
    stim[24] = 52'h3b7b3c6ec4c11;
    stim[25] = 52'h66128ecbee097;
    stim[26] = 52'h1d34d61cddbdc;
    stim[27] = 52'h34387f36c1b6c;
    stim[28] = 52'h74b8f3770bbc5;
    stim[29] = 52'h4e5fc96223b77;
    stim[30] = 52'h6a1341e4aa399;
    stim[31] = 52'h70fc185ee9b40;
    stim[32] = 52'h697471d5dbfc5;
    stim[33] = 52'h2d19c5aeb295b;
    stim[34] = 52'h7745baaa5c9be;
    stim[35] = 52'h3a9ad61cbc40b;
    stim[36] = 52'h61b6f9674f992;
    stim[37] = 52'h32d34c2922fe2;
    stim[38] = 52'h1d31882628fc1;
    stim[39] = 52'h1ef526e2f6a13;
    stim[40] = 52'h52ceaac4c8e95;
    stim[41] = 52'h535956d742aeb;
    stim[42] = 52'h0f86d5d4a2aed;
    stim[43] = 52'h586410a41c4f7;
    stim[44] = 52'h2228efba0ae2d;
    stim[45] = 52'hf1b118d2914ee;
    stim[46] = 52'h4a6687d2675a7;
    stim[47] = 52'h47274a9c4f984;
    stim[48] = 52'h6cfb5615aad85;
    stim[49] = 52'h0016621714620;
    stim[50] = 52'h000aa2a0aa3a2;
    stim[51] = 52'h7dbb97251d48e;
    stim[52] = 52'h2ad9b23a11fb6;
    stim[53] = 52'h58659b133444b;
    stim[54] = 52'h2ea8b577f3050;
    stim[55] = 52'h2dd20b895306d;
    stim[56] = 52'h75ec9ad18f7cf;
    stim[57] = 52'h224dda4110330;
    stim[58] = 52'h06dcbe7d37a54;
    stim[59] = 52'h4dc7e177f3e42;
    stim[60] = 52'h4bb2616d3dbee;
    stim[61] = 52'h6c9d58795c3c0;
    stim[62] = 52'h54ea0c74a1d01;
    stim[63] = 52'h4dcfc6605e9e4;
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
      expv[44] = 86'h3c00010000000000000041;
      expv[45] = 86'h3c00010000000000000041;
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
