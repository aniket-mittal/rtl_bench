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
    stim[0] = 52'hd4a06c776bc9e;
    stim[1] = 52'hd6cb7b19f930e;
    stim[2] = 52'h67be186426de2;
    stim[3] = 52'h0b8fb376850f6;
    stim[4] = 52'h699262b6125a1;
    stim[5] = 52'h1da4e0f679263;
    stim[6] = 52'h372827b642f39;
    stim[7] = 52'h0063837c8b3f0;
    stim[8] = 52'h0a97241c94055;
    stim[9] = 52'h73c5dcbc69a5f;
    stim[10] = 52'h5295348c65550;
    stim[11] = 52'h6c95fcbc61c56;
    stim[12] = 52'h7b075b2fb4592;
    stim[13] = 52'h455dfe98d08cb;
    stim[14] = 52'h0b6697aaa12d5;
    stim[15] = 52'h16995e0fc9960;
    stim[16] = 52'h593f385abae94;
    stim[17] = 52'h48038b6b3d155;
    stim[18] = 52'h4b7dbbd82c5ad;
    stim[19] = 52'h528956d87cf22;
    stim[20] = 52'h540de98f9cf30;
    stim[21] = 52'he391e460a6a9c;
    stim[22] = 52'h68d7c8f06e81b;
    stim[23] = 52'h6fecf1ef4fb6f;
    stim[24] = 52'h54672a6131b9b;
    stim[25] = 52'h1bc848f687bf2;
    stim[26] = 52'h6f374e8ae966a;
    stim[27] = 52'h7aad6275179eb;
    stim[28] = 52'h489150c93c5e0;
    stim[29] = 52'h6a1b51bdcd992;
    stim[30] = 52'h089dfdf7ed7ec;
    stim[31] = 52'h4892db5fca5f7;
    stim[32] = 52'h2e61b3825ec03;
    stim[33] = 52'h2181221870bef;
    stim[34] = 52'h0c22889d67307;
    stim[35] = 52'h6ba50be592ae2;
    stim[36] = 52'h7ccd10d733e12;
    stim[37] = 52'h172e582483321;
    stim[38] = 52'h5968124b75c0e;
    stim[39] = 52'h325a499ee29e6;
    stim[40] = 52'h0878ab7e3ec36;
    stim[41] = 52'h14a704789b24e;
    stim[42] = 52'h6dd2bf39686b9;
    stim[43] = 52'h63fe1594f5864;
    stim[44] = 52'h6b2c881293df3;
    stim[45] = 52'h41caa2e5122ad;
    stim[46] = 52'h15733e43517e5;
    stim[47] = 52'h45db3f5d2a3db;
    stim[48] = 52'h55fa5e9a53c7f;
    stim[49] = 52'h10457378a1ea8;
    stim[50] = 52'h69bfba23aacc3;
    stim[51] = 52'h45d2ef32b202e;
    stim[52] = 52'h4a89366c68bf3;
    stim[53] = 52'h60e48a5528268;
    stim[54] = 52'h1b32ef298c1f0;
    stim[55] = 52'h142adb9ce4bc2;
    stim[56] = 52'h4850d40b02f1b;
    stim[57] = 52'h4ba33fa456e8f;
    stim[58] = 52'h34b5f9dd2b900;
    stim[59] = 52'h542724d038e39;
    stim[60] = 52'h7c600bfa9fc36;
    stim[61] = 52'h1c804ef420620;
    stim[62] = 52'h10187a6493471;
    stim[63] = 52'h6be600c4ee5bc;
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
      expv[19] = 86'h3c00010000000000000041;
      expv[20] = 86'h3c00010000000000000041;
      expv[21] = 86'h3c00010000000000000041;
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
