// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 30;
  localparam OW = 25;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_slave dut (
    .clk(clk),
    .rst(in_vec[29:29]),
    .release_bus(in_vec[28:28]),
    .s_axis_data_tdata(in_vec[27:20]),
    .s_axis_data_tvalid(in_vec[19:19]),
    .s_axis_data_tlast(in_vec[18:18]),
    .m_axis_data_tready(in_vec[17:17]),
    .scl_i(in_vec[16:16]),
    .sda_i(in_vec[15:15]),
    .enable(in_vec[14:14]),
    .device_address(in_vec[13:7]),
    .device_address_mask(in_vec[6:0]),
    .s_axis_data_tready(out_vec[24:24]),
    .m_axis_data_tdata(out_vec[23:16]),
    .m_axis_data_tvalid(out_vec[15:15]),
    .m_axis_data_tlast(out_vec[14:14]),
    .scl_o(out_vec[13:13]),
    .scl_t(out_vec[12:12]),
    .sda_o(out_vec[11:11]),
    .sda_t(out_vec[10:10]),
    .busy(out_vec[9:9]),
    .bus_address(out_vec[8:2]),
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
    stim[0] = 30'h238e3336;
    stim[1] = 30'h38971194;
    stim[2] = 30'h140ebb65;
    stim[3] = 30'h0ad9c779;
    stim[4] = 30'h1fa37919;
    stim[5] = 30'h05a95d55;
    stim[6] = 30'h1449a3f9;
    stim[7] = 30'h1ef67c04;
    stim[8] = 30'h0e758941;
    stim[9] = 30'h1de06848;
    stim[10] = 30'h0241faa7;
    stim[11] = 30'h1aa845c3;
    stim[12] = 30'h0b2212b9;
    stim[13] = 30'h1ec3d345;
    stim[14] = 30'h1c14635f;
    stim[15] = 30'h0ce38ce1;
    stim[16] = 30'h01ca3889;
    stim[17] = 30'h04221cc1;
    stim[18] = 30'h1cd332da;
    stim[19] = 30'h168b5c2d;
    stim[20] = 30'h03ebceb1;
    stim[21] = 30'h10876526;
    stim[22] = 30'h1f5283e3;
    stim[23] = 30'h1caaa6ca;
    stim[24] = 30'h190979ba;
    stim[25] = 30'h14b796df;
    stim[26] = 30'h1b633d8c;
    stim[27] = 30'h032c7ea7;
    stim[28] = 30'h04b7a776;
    stim[29] = 30'h1d054206;
    stim[30] = 30'h10957f33;
    stim[31] = 30'h03c2ac08;
    stim[32] = 30'h08e3de1a;
    stim[33] = 30'h1cc19be3;
    stim[34] = 30'h08eb7729;
    stim[35] = 30'h09be2e6b;
    stim[36] = 30'h14a4f551;
    stim[37] = 30'h03b684ba;
    stim[38] = 30'h089ba354;
    stim[39] = 30'h1012e36a;
    stim[40] = 30'h0350497b;
    stim[41] = 30'h127ca877;
    stim[42] = 30'h1666351b;
    stim[43] = 30'h2ebe2423;
    stim[44] = 30'h16cae1e4;
    stim[45] = 30'h10f233c8;
    stim[46] = 30'h07641db8;
    stim[47] = 30'h133fc38e;
    stim[48] = 30'h16d1d0c0;
    stim[49] = 30'h0666cbaf;
    stim[50] = 30'h017cd75d;
    stim[51] = 30'h1e305d6a;
    stim[52] = 30'h05979d9e;
    stim[53] = 30'h090e00b5;
    stim[54] = 30'h16779627;
    stim[55] = 30'h0ef03d34;
    stim[56] = 30'h1badd167;
    stim[57] = 30'h1e973b2f;
    stim[58] = 30'h1e742f0a;
    stim[59] = 30'h1db4a5de;
    stim[60] = 30'h03706e9c;
    stim[61] = 30'h060d16a5;
    stim[62] = 30'h140977af;
    stim[63] = 30'h0db9f811;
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
      expv[0] = 25'h0003c00;
      expv[1] = 25'h0003c00;
      expv[2] = 25'h0007c00;
      expv[3] = 25'h0007c00;
      expv[4] = 25'h0007c00;
      expv[5] = 25'h0007c00;
      expv[6] = 25'h0007c00;
      expv[7] = 25'h0007c00;
      expv[8] = 25'h0007c00;
      expv[9] = 25'h0007c00;
      expv[10] = 25'h0007c00;
      expv[11] = 25'h0007c00;
      expv[12] = 25'h0007c00;
      expv[13] = 25'h0007c00;
      expv[14] = 25'h0007c00;
      expv[15] = 25'h0007c00;
      expv[16] = 25'h0007c00;
      expv[17] = 25'h0007c00;
      expv[18] = 25'h0007c00;
      expv[19] = 25'h0007c00;
      expv[20] = 25'h0007c00;
      expv[21] = 25'h0007c00;
      expv[22] = 25'h0007c01;
      expv[23] = 25'h0007e01;
      expv[24] = 25'h0007c01;
      expv[25] = 25'h0007c01;
      expv[26] = 25'h0007c01;
      expv[27] = 25'h0007c01;
      expv[28] = 25'h0007c01;
      expv[29] = 25'h0007c01;
      expv[30] = 25'h0007c01;
      expv[31] = 25'h0007c01;
      expv[32] = 25'h0007c01;
      expv[33] = 25'h0007c01;
      expv[34] = 25'h0007c01;
      expv[35] = 25'h0007c01;
      expv[36] = 25'h0007c01;
      expv[37] = 25'h0007c01;
      expv[38] = 25'h0007c01;
      expv[39] = 25'h0007c01;
      expv[40] = 25'h0007c01;
      expv[41] = 25'h0007c01;
      expv[42] = 25'h0007c00;
      expv[43] = 25'h0007c00;
      expv[44] = 25'h0007c00;
      expv[45] = 25'h0007c00;
      expv[46] = 25'h0007c00;
      expv[47] = 25'h0007c00;
      expv[48] = 25'h0007c00;
      expv[49] = 25'h0007c00;
      expv[50] = 25'h0007c00;
      expv[51] = 25'h0007c00;
      expv[52] = 25'h0007c00;
      expv[53] = 25'h0007c00;
      expv[54] = 25'h0007c00;
      expv[55] = 25'h0007c00;
      expv[56] = 25'h0007c00;
      expv[57] = 25'h0007c00;
      expv[58] = 25'h0007c00;
      expv[59] = 25'h0007c00;
      expv[60] = 25'h0007c00;
      expv[61] = 25'h0007c00;
      expv[62] = 25'h0007c00;
      expv[63] = 25'h0007c00;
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
