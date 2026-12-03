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
    stim[0] = 52'hb5a86e0b3a27e;
    stim[1] = 52'haef9d5c44dffb;
    stim[2] = 52'h46e53b76743e8;
    stim[3] = 52'h19af0e817a7c4;
    stim[4] = 52'h184bf10bd2a14;
    stim[5] = 52'h2c16d5751d75a;
    stim[6] = 52'h3741e699cd72b;
    stim[7] = 52'h546f60b95a4e3;
    stim[8] = 52'h414220fbaf4c6;
    stim[9] = 52'h083a42ab74f5c;
    stim[10] = 52'h4ffff9a983125;
    stim[11] = 52'h44ec6a8acf206;
    stim[12] = 52'h1ebb10601437c;
    stim[13] = 52'h02046de505c3f;
    stim[14] = 52'h622cf8d08e628;
    stim[15] = 52'h3d0b365910228;
    stim[16] = 52'h2c1dfb4a37373;
    stim[17] = 52'h3c37111ef8ce6;
    stim[18] = 52'h1f7436a1b83c4;
    stim[19] = 52'h4ba3751c58792;
    stim[20] = 52'h372171b6252a9;
    stim[21] = 52'h2f8520a6eb941;
    stim[22] = 52'h4241787616257;
    stim[23] = 52'h0b2377a8fe39c;
    stim[24] = 52'h1d98f11a8c95e;
    stim[25] = 52'h30cc2347e48f1;
    stim[26] = 52'h79fbc74077d91;
    stim[27] = 52'h653abf07d2da3;
    stim[28] = 52'h49021e32f9517;
    stim[29] = 52'h357796500c012;
    stim[30] = 52'h613048fd83300;
    stim[31] = 52'h60fcca753d157;
    stim[32] = 52'h4c01238bf6774;
    stim[33] = 52'h7a2478a8c26bd;
    stim[34] = 52'h2d46d192d1fc0;
    stim[35] = 52'h4699ae0667e5d;
    stim[36] = 52'h721a4ee6c481a;
    stim[37] = 52'h4ab6ffe6df36f;
    stim[38] = 52'h5159d2a8d192b;
    stim[39] = 52'h7c8dcc277d2ae;
    stim[40] = 52'h060c2bb1062a0;
    stim[41] = 52'h008d81278286d;
    stim[42] = 52'h048090e384a7b;
    stim[43] = 52'h787e81e940bc1;
    stim[44] = 52'h7f393bcefd093;
    stim[45] = 52'h4a4fc6230c02f;
    stim[46] = 52'h21625884d257a;
    stim[47] = 52'h4bb41c7dded60;
    stim[48] = 52'h33d936b1445ed;
    stim[49] = 52'h33ce9d69e7790;
    stim[50] = 52'h55dd2d39d6ecf;
    stim[51] = 52'h1b0f7e9a1abe8;
    stim[52] = 52'h5e58af69db322;
    stim[53] = 52'h556ff1297b147;
    stim[54] = 52'h6fd1855436ba9;
    stim[55] = 52'h01799d7429914;
    stim[56] = 52'h771afc6d9edec;
    stim[57] = 52'h18095c7845151;
    stim[58] = 52'h1caa711f08f91;
    stim[59] = 52'h55fd0d66aaf48;
    stim[60] = 52'h28b412184b7de;
    stim[61] = 52'h14926dd865bae;
    stim[62] = 52'h33370d622f617;
    stim[63] = 52'h3030de416ac24;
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
