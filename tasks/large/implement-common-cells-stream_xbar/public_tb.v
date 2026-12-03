// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 8;
  localparam OW = 4;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_stream_xbar dut (
    .clk_i(clk),
    .rst_ni(in_vec[7:7]),
    .clr_i(in_vec[6:6]),
    .clr_arb_i(in_vec[5:5]),
    .rr_i(in_vec[4:4]),
    .data_i(in_vec[3:3]),
    .sel_i(in_vec[2:2]),
    .valid_i(in_vec[1:1]),
    .ready_i(in_vec[0:0]),
    .ready_o(out_vec[3:3]),
    .data_o(out_vec[2:2]),
    .idx_o(out_vec[1:1]),
    .valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 8'h23;
    stim[1] = 8'h16;
    stim[2] = 8'hf4;
    stim[3] = 8'h4d;
    stim[4] = 8'hc9;
    stim[5] = 8'hce;
    stim[6] = 8'h92;
    stim[7] = 8'hc6;
    stim[8] = 8'hca;
    stim[9] = 8'h90;
    stim[10] = 8'ha4;
    stim[11] = 8'h9c;
    stim[12] = 8'hd4;
    stim[13] = 8'hc4;
    stim[14] = 8'hb4;
    stim[15] = 8'hc3;
    stim[16] = 8'he1;
    stim[17] = 8'ha4;
    stim[18] = 8'h90;
    stim[19] = 8'heb;
    stim[20] = 8'had;
    stim[21] = 8'h9e;
    stim[22] = 8'hb7;
    stim[23] = 8'ha5;
    stim[24] = 8'hdb;
    stim[25] = 8'h8b;
    stim[26] = 8'hfd;
    stim[27] = 8'hfd;
    stim[28] = 8'hc6;
    stim[29] = 8'h9e;
    stim[30] = 8'hf9;
    stim[31] = 8'hec;
    stim[32] = 8'hcf;
    stim[33] = 8'hd8;
    stim[34] = 8'h8f;
    stim[35] = 8'hf4;
    stim[36] = 8'hf4;
    stim[37] = 8'ha3;
    stim[38] = 8'h8b;
    stim[39] = 8'ha9;
    stim[40] = 8'h93;
    stim[41] = 8'ha8;
    stim[42] = 8'hf1;
    stim[43] = 8'h99;
    stim[44] = 8'hf1;
    stim[45] = 8'h9e;
    stim[46] = 8'hdc;
    stim[47] = 8'hc1;
    stim[48] = 8'hf9;
    stim[49] = 8'h87;
    stim[50] = 8'hb1;
    stim[51] = 8'hd2;
    stim[52] = 8'hbd;
    stim[53] = 8'hb7;
    stim[54] = 8'haa;
    stim[55] = 8'h9b;
    stim[56] = 8'ha5;
    stim[57] = 8'h8d;
    stim[58] = 8'he5;
    stim[59] = 8'he1;
    stim[60] = 8'h97;
    stim[61] = 8'hcf;
    stim[62] = 8'h8b;
    stim[63] = 8'ha2;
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
      expv[0] = 4'h9;
      expv[1] = 4'hx;
      expv[2] = 4'hx;
      expv[3] = 4'hx;
      expv[4] = 4'hc;
      expv[5] = 4'hx;
      expv[6] = 4'h1;
      expv[7] = 4'hx;
      expv[8] = 4'h5;
      expv[9] = 4'h0;
      expv[10] = 4'hx;
      expv[11] = 4'hx;
      expv[12] = 4'hx;
      expv[13] = 4'hx;
      expv[14] = 4'hx;
      expv[15] = 4'h9;
      expv[16] = 4'h8;
      expv[17] = 4'hx;
      expv[18] = 4'h0;
      expv[19] = 4'hd;
      expv[20] = 4'hx;
      expv[21] = 4'hx;
      expv[22] = 4'hx;
      expv[23] = 4'hx;
      expv[24] = 4'hd;
      expv[25] = 4'hd;
      expv[26] = 4'hx;
      expv[27] = 4'hx;
      expv[28] = 4'hx;
      expv[29] = 4'hx;
      expv[30] = 4'hc;
      expv[31] = 4'hx;
      expv[32] = 4'hx;
      expv[33] = 4'h4;
      expv[34] = 4'hx;
      expv[35] = 4'hx;
      expv[36] = 4'hx;
      expv[37] = 4'h9;
      expv[38] = 4'hd;
      expv[39] = 4'hc;
      expv[40] = 4'h9;
      expv[41] = 4'h4;
      expv[42] = 4'h8;
      expv[43] = 4'hc;
      expv[44] = 4'h8;
      expv[45] = 4'hx;
      expv[46] = 4'hx;
      expv[47] = 4'h8;
      expv[48] = 4'hc;
      expv[49] = 4'hx;
      expv[50] = 4'h8;
      expv[51] = 4'h1;
      expv[52] = 4'hx;
      expv[53] = 4'hx;
      expv[54] = 4'h5;
      expv[55] = 4'hd;
      expv[56] = 4'hx;
      expv[57] = 4'hx;
      expv[58] = 4'hx;
      expv[59] = 4'h8;
      expv[60] = 4'hx;
      expv[61] = 4'hx;
      expv[62] = 4'hd;
      expv[63] = 4'h1;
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
