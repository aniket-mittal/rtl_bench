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

  cc_stream_omega_net dut (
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
    stim[0] = 8'h41;
    stim[1] = 8'h5f;
    stim[2] = 8'h98;
    stim[3] = 8'hb3;
    stim[4] = 8'hc1;
    stim[5] = 8'h89;
    stim[6] = 8'hb0;
    stim[7] = 8'ha0;
    stim[8] = 8'hbd;
    stim[9] = 8'h9f;
    stim[10] = 8'hde;
    stim[11] = 8'hf5;
    stim[12] = 8'h96;
    stim[13] = 8'hea;
    stim[14] = 8'hf8;
    stim[15] = 8'h87;
    stim[16] = 8'hae;
    stim[17] = 8'h89;
    stim[18] = 8'hf4;
    stim[19] = 8'hb1;
    stim[20] = 8'hba;
    stim[21] = 8'hde;
    stim[22] = 8'hb4;
    stim[23] = 8'hb3;
    stim[24] = 8'hd8;
    stim[25] = 8'ha2;
    stim[26] = 8'ha4;
    stim[27] = 8'hb8;
    stim[28] = 8'ha2;
    stim[29] = 8'hcd;
    stim[30] = 8'ha3;
    stim[31] = 8'h8d;
    stim[32] = 8'hf0;
    stim[33] = 8'he5;
    stim[34] = 8'hab;
    stim[35] = 8'hf1;
    stim[36] = 8'h8b;
    stim[37] = 8'h93;
    stim[38] = 8'hda;
    stim[39] = 8'h71;
    stim[40] = 8'hc6;
    stim[41] = 8'ha3;
    stim[42] = 8'hdd;
    stim[43] = 8'he2;
    stim[44] = 8'hd6;
    stim[45] = 8'h19;
    stim[46] = 8'hee;
    stim[47] = 8'hcf;
    stim[48] = 8'h9a;
    stim[49] = 8'h9b;
    stim[50] = 8'he0;
    stim[51] = 8'haf;
    stim[52] = 8'hbf;
    stim[53] = 8'hf9;
    stim[54] = 8'ha0;
    stim[55] = 8'ha7;
    stim[56] = 8'ha3;
    stim[57] = 8'ha8;
    stim[58] = 8'hae;
    stim[59] = 8'hef;
    stim[60] = 8'hce;
    stim[61] = 8'hb4;
    stim[62] = 8'he1;
    stim[63] = 8'hca;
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
      expv[0] = 4'h8;
      expv[1] = 4'hx;
      expv[2] = 4'h4;
      expv[3] = 4'h9;
      expv[4] = 4'h8;
      expv[5] = 4'hc;
      expv[6] = 4'h0;
      expv[7] = 4'h0;
      expv[8] = 4'hx;
      expv[9] = 4'hx;
      expv[10] = 4'hx;
      expv[11] = 4'hx;
      expv[12] = 4'hx;
      expv[13] = 4'h5;
      expv[14] = 4'h4;
      expv[15] = 4'hx;
      expv[16] = 4'hx;
      expv[17] = 4'hc;
      expv[18] = 4'hx;
      expv[19] = 4'h8;
      expv[20] = 4'h5;
      expv[21] = 4'hx;
      expv[22] = 4'hx;
      expv[23] = 4'h9;
      expv[24] = 4'h4;
      expv[25] = 4'h1;
      expv[26] = 4'hx;
      expv[27] = 4'h4;
      expv[28] = 4'h1;
      expv[29] = 4'hx;
      expv[30] = 4'h9;
      expv[31] = 4'hx;
      expv[32] = 4'h0;
      expv[33] = 4'hx;
      expv[34] = 4'hd;
      expv[35] = 4'h8;
      expv[36] = 4'hd;
      expv[37] = 4'h9;
      expv[38] = 4'h5;
      expv[39] = 4'h8;
      expv[40] = 4'hx;
      expv[41] = 4'h9;
      expv[42] = 4'hx;
      expv[43] = 4'h1;
      expv[44] = 4'hx;
      expv[45] = 4'hc;
      expv[46] = 4'hx;
      expv[47] = 4'hx;
      expv[48] = 4'h5;
      expv[49] = 4'hd;
      expv[50] = 4'h0;
      expv[51] = 4'hx;
      expv[52] = 4'hx;
      expv[53] = 4'hc;
      expv[54] = 4'h0;
      expv[55] = 4'hx;
      expv[56] = 4'h9;
      expv[57] = 4'h4;
      expv[58] = 4'hx;
      expv[59] = 4'hx;
      expv[60] = 4'hx;
      expv[61] = 4'hx;
      expv[62] = 4'h8;
      expv[63] = 4'h5;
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
