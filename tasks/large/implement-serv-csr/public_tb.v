// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 25;
  localparam OW = 3;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_csr dut (
    .i_clk(clk),
    .i_rst(in_vec[24:24]),
    .i_trig_irq(in_vec[23:23]),
    .i_en(in_vec[22:22]),
    .i_cnt0to3(in_vec[21:21]),
    .i_cnt3(in_vec[20:20]),
    .i_cnt7(in_vec[19:19]),
    .i_cnt11(in_vec[18:18]),
    .i_cnt12(in_vec[17:17]),
    .i_cnt_done(in_vec[16:16]),
    .i_mem_op(in_vec[15:15]),
    .i_mtip(in_vec[14:14]),
    .i_trap(in_vec[13:13]),
    .i_e_op(in_vec[12:12]),
    .i_ebreak(in_vec[11:11]),
    .i_mem_cmd(in_vec[10:10]),
    .i_mstatus_en(in_vec[9:9]),
    .i_mie_en(in_vec[8:8]),
    .i_mcause_en(in_vec[7:7]),
    .i_csr_source(in_vec[6:5]),
    .i_mret(in_vec[4:4]),
    .i_csr_d_sel(in_vec[3:3]),
    .i_rf_csr_out(in_vec[2:2]),
    .i_csr_imm(in_vec[1:1]),
    .i_rs1(in_vec[0:0]),
    .o_new_irq(out_vec[2:2]),
    .o_csr_in(out_vec[1:1]),
    .o_q(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 25'h12aab14;
    stim[1] = 25'h1ce4f84;
    stim[2] = 25'h07641fc;
    stim[3] = 25'h0dda881;
    stim[4] = 25'h088c6db;
    stim[5] = 25'h04ee49e;
    stim[6] = 25'h0ce8d03;
    stim[7] = 25'h0883b8a;
    stim[8] = 25'h007514b;
    stim[9] = 25'h0e22660;
    stim[10] = 25'h050383b;
    stim[11] = 25'h0153f1e;
    stim[12] = 25'h021b3b9;
    stim[13] = 25'h0c1fbf3;
    stim[14] = 25'h072898e;
    stim[15] = 25'h0232ef3;
    stim[16] = 25'h07c6687;
    stim[17] = 25'h025aacf;
    stim[18] = 25'h0f0bd48;
    stim[19] = 25'h087316a;
    stim[20] = 25'h011b90c;
    stim[21] = 25'h0a3e5d4;
    stim[22] = 25'h0795b86;
    stim[23] = 25'h0a42e6c;
    stim[24] = 25'h02f978b;
    stim[25] = 25'h0835cb8;
    stim[26] = 25'h0341891;
    stim[27] = 25'h0f214d9;
    stim[28] = 25'h0df6856;
    stim[29] = 25'h02981ae;
    stim[30] = 25'h035daac;
    stim[31] = 25'h06288a9;
    stim[32] = 25'h01822fe;
    stim[33] = 25'h09ec315;
    stim[34] = 25'h0935b1d;
    stim[35] = 25'h052abae;
    stim[36] = 25'h0ed4ee0;
    stim[37] = 25'h07ac09e;
    stim[38] = 25'h0e2f7a3;
    stim[39] = 25'h0fa88a6;
    stim[40] = 25'h0305efa;
    stim[41] = 25'h0dde03c;
    stim[42] = 25'h0302cfa;
    stim[43] = 25'h0621c21;
    stim[44] = 25'h085c180;
    stim[45] = 25'h0626ebb;
    stim[46] = 25'h0629487;
    stim[47] = 25'h0fefeab;
    stim[48] = 25'h0657665;
    stim[49] = 25'h01d9be5;
    stim[50] = 25'h0f980be;
    stim[51] = 25'h02ac8f7;
    stim[52] = 25'h087195c;
    stim[53] = 25'h00004c2;
    stim[54] = 25'h0125392;
    stim[55] = 25'h0d27734;
    stim[56] = 25'h06fcf65;
    stim[57] = 25'h062a1d4;
    stim[58] = 25'h0b8db20;
    stim[59] = 25'h078cef0;
    stim[60] = 25'h028c73f;
    stim[61] = 25'h0f4b312;
    stim[62] = 25'h0147de7;
    stim[63] = 25'h1bdb2dc;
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
      expv[0] = 3'hx;
      expv[1] = 3'h3;
      expv[2] = 3'h3;
      expv[3] = 3'hx;
      expv[4] = 3'h2;
      expv[5] = 3'h3;
      expv[6] = 3'h0;
      expv[7] = 3'h0;
      expv[8] = 3'h2;
      expv[9] = 3'h3;
      expv[10] = 3'h2;
      expv[11] = 3'h3;
      expv[12] = 3'h0;
      expv[13] = 3'h0;
      expv[14] = 3'h3;
      expv[15] = 3'h0;
      expv[16] = 3'h3;
      expv[17] = 3'h3;
      expv[18] = 3'h0;
      expv[19] = 3'h0;
      expv[20] = 3'h3;
      expv[21] = 3'h3;
      expv[22] = 3'h3;
      expv[23] = 3'h3;
      expv[24] = 3'h0;
      expv[25] = 3'h0;
      expv[26] = 3'h0;
      expv[27] = 3'h3;
      expv[28] = 3'h3;
      expv[29] = 3'h3;
      expv[30] = 3'h1;
      expv[31] = 3'h0;
      expv[32] = 3'h1;
      expv[33] = 3'h3;
      expv[34] = 3'h3;
      expv[35] = 3'h3;
      expv[36] = 3'h3;
      expv[37] = 3'h3;
      expv[38] = 3'h3;
      expv[39] = 3'h1;
      expv[40] = 3'h0;
      expv[41] = 3'h1;
      expv[42] = 3'h0;
      expv[43] = 3'h2;
      expv[44] = 3'h0;
      expv[45] = 3'h3;
      expv[46] = 3'h3;
      expv[47] = 3'h3;
      expv[48] = 3'h1;
      expv[49] = 3'h1;
      expv[50] = 3'h3;
      expv[51] = 3'h1;
      expv[52] = 3'h3;
      expv[53] = 3'h0;
      expv[54] = 3'h0;
      expv[55] = 3'h1;
      expv[56] = 3'h1;
      expv[57] = 3'h3;
      expv[58] = 3'h0;
      expv[59] = 3'h0;
      expv[60] = 3'h3;
      expv[61] = 3'h3;
      expv[62] = 3'h1;
      expv[63] = 3'h3;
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
