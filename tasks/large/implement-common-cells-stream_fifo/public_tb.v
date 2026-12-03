// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 14;
  localparam OW = 12;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cc_stream_fifo dut (
    .clk_i(clk),
    .rst_ni(in_vec[13:13]),
    .clr_i(in_vec[12:12]),
    .flush_i(in_vec[11:11]),
    .data_i(in_vec[10:2]),
    .valid_i(in_vec[1:1]),
    .ready_i(in_vec[0:0]),
    .usage_o(out_vec[11:11]),
    .ready_o(out_vec[10:10]),
    .data_o(out_vec[9:1]),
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
    stim[0] = 14'h04b5;
    stim[1] = 14'h151e;
    stim[2] = 14'h3109;
    stim[3] = 14'h2980;
    stim[4] = 14'h20e1;
    stim[5] = 14'h308b;
    stim[6] = 14'h2665;
    stim[7] = 14'h280a;
    stim[8] = 14'h31f1;
    stim[9] = 14'h3a69;
    stim[10] = 14'h24d9;
    stim[11] = 14'h3c20;
    stim[12] = 14'h3bbd;
    stim[13] = 14'h3803;
    stim[14] = 14'h3a7c;
    stim[15] = 14'h295c;
    stim[16] = 14'h3895;
    stim[17] = 14'h226d;
    stim[18] = 14'h3799;
    stim[19] = 14'h2be2;
    stim[20] = 14'h21fb;
    stim[21] = 14'h227e;
    stim[22] = 14'h3b2e;
    stim[23] = 14'h376b;
    stim[24] = 14'h3644;
    stim[25] = 14'h3c63;
    stim[26] = 14'h3338;
    stim[27] = 14'h2168;
    stim[28] = 14'h3c34;
    stim[29] = 14'h2565;
    stim[30] = 14'h2b88;
    stim[31] = 14'h2083;
    stim[32] = 14'h24b3;
    stim[33] = 14'h2c3c;
    stim[34] = 14'h34d2;
    stim[35] = 14'h340c;
    stim[36] = 14'h3bd8;
    stim[37] = 14'h3986;
    stim[38] = 14'h2b6a;
    stim[39] = 14'h2b09;
    stim[40] = 14'h34f7;
    stim[41] = 14'h23d4;
    stim[42] = 14'h3bcd;
    stim[43] = 14'h2a57;
    stim[44] = 14'h25b1;
    stim[45] = 14'h2cc4;
    stim[46] = 14'h2a69;
    stim[47] = 14'h2fea;
    stim[48] = 14'h34b0;
    stim[49] = 14'h236f;
    stim[50] = 14'h3296;
    stim[51] = 14'h30da;
    stim[52] = 14'h367d;
    stim[53] = 14'h342b;
    stim[54] = 14'h2513;
    stim[55] = 14'h381d;
    stim[56] = 14'h31b4;
    stim[57] = 14'h2145;
    stim[58] = 14'h28d6;
    stim[59] = 14'h26f8;
    stim[60] = 14'h2c71;
    stim[61] = 14'h2aec;
    stim[62] = 14'h33e1;
    stim[63] = 14'h2479;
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
      expv[0] = 12'h400;
      expv[1] = 12'h68f;
      expv[2] = 12'h400;
      expv[3] = 12'h400;
      expv[4] = 12'h400;
      expv[5] = 12'h445;
      expv[6] = 12'h400;
      expv[7] = 12'h405;
      expv[8] = 12'h404;
      expv[9] = 12'h400;
      expv[10] = 12'h400;
      expv[11] = 12'h400;
      expv[12] = 12'h400;
      expv[13] = 12'h401;
      expv[14] = 12'h400;
      expv[15] = 12'h400;
      expv[16] = 12'h400;
      expv[17] = 12'h400;
      expv[18] = 12'h400;
      expv[19] = 12'h5f1;
      expv[20] = 12'h4fd;
      expv[21] = 12'h53f;
      expv[22] = 12'h93f;
      expv[23] = 12'h7b5;
      expv[24] = 12'h400;
      expv[25] = 12'h631;
      expv[26] = 12'h400;
      expv[27] = 12'h400;
      expv[28] = 12'h400;
      expv[29] = 12'h400;
      expv[30] = 12'h400;
      expv[31] = 12'h441;
      expv[32] = 12'h659;
      expv[33] = 12'h658;
      expv[34] = 12'h669;
      expv[35] = 12'h400;
      expv[36] = 12'h400;
      expv[37] = 12'h4c3;
      expv[38] = 12'h5b5;
      expv[39] = 12'h5b4;
      expv[40] = 12'h67b;
      expv[41] = 12'h400;
      expv[42] = 12'h400;
      expv[43] = 12'h52b;
      expv[44] = 12'h52a;
      expv[45] = 12'h52a;
      expv[46] = 12'h52a;
      expv[47] = 12'h7f5;
      expv[48] = 12'h7f4;
      expv[49] = 12'h5b7;
      expv[50] = 12'h54b;
      expv[51] = 12'h46d;
      expv[52] = 12'h400;
      expv[53] = 12'h615;
      expv[54] = 12'h689;
      expv[55] = 12'h688;
      expv[56] = 12'h400;
      expv[57] = 12'h400;
      expv[58] = 12'h46b;
      expv[59] = 12'h46a;
      expv[60] = 12'h46a;
      expv[61] = 12'h46a;
      expv[62] = 12'h46a;
      expv[63] = 12'h400;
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
