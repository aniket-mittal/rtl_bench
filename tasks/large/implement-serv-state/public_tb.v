// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 22;
  localparam OW = 24;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_state dut (
    .i_clk(clk),
    .i_rst(in_vec[21:21]),
    .i_new_irq(in_vec[20:20]),
    .i_alu_cmp(in_vec[19:19]),
    .i_ctrl_misalign(in_vec[18:18]),
    .i_sh_done(in_vec[17:17]),
    .i_mem_misalign(in_vec[16:16]),
    .i_bne_or_bge(in_vec[15:15]),
    .i_cond_branch(in_vec[14:14]),
    .i_dbus_en(in_vec[13:13]),
    .i_two_stage_op(in_vec[12:12]),
    .i_branch_op(in_vec[11:11]),
    .i_shift_op(in_vec[10:10]),
    .i_sh_right(in_vec[9:9]),
    .i_alu_rd_sel1(in_vec[8:8]),
    .i_rd_alu_en(in_vec[7:7]),
    .i_e_op(in_vec[6:6]),
    .i_rd_op(in_vec[5:5]),
    .i_mdu_op(in_vec[4:4]),
    .i_mdu_ready(in_vec[3:3]),
    .i_dbus_ack(in_vec[2:2]),
    .i_ibus_ack(in_vec[1:1]),
    .i_rf_ready(in_vec[0:0]),
    .o_init(out_vec[23:23]),
    .o_cnt_en(out_vec[22:22]),
    .o_cnt0to3(out_vec[21:21]),
    .o_cnt12to31(out_vec[20:20]),
    .o_cnt0(out_vec[19:19]),
    .o_cnt1(out_vec[18:18]),
    .o_cnt2(out_vec[17:17]),
    .o_cnt3(out_vec[16:16]),
    .o_cnt7(out_vec[15:15]),
    .o_cnt11(out_vec[14:14]),
    .o_cnt12(out_vec[13:13]),
    .o_cnt_done(out_vec[12:12]),
    .o_bufreg_en(out_vec[11:11]),
    .o_ctrl_pc_en(out_vec[10:10]),
    .o_ctrl_jump(out_vec[9:9]),
    .o_ctrl_trap(out_vec[8:8]),
    .o_mem_bytecnt(out_vec[7:6]),
    .o_mdu_valid(out_vec[5:5]),
    .o_dbus_cyc(out_vec[4:4]),
    .o_ibus_cyc(out_vec[3:3]),
    .o_rf_rreq(out_vec[2:2]),
    .o_rf_wreq(out_vec[1:1]),
    .o_rf_rd_en(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 22'h3c45bb;
    stim[1] = 22'h35b58d;
    stim[2] = 22'h01f429;
    stim[3] = 22'h039ae9;
    stim[4] = 22'h0de016;
    stim[5] = 22'h10108f;
    stim[6] = 22'h0e3744;
    stim[7] = 22'h12f541;
    stim[8] = 22'h1c0a79;
    stim[9] = 22'h0264ae;
    stim[10] = 22'h09b564;
    stim[11] = 22'h14c941;
    stim[12] = 22'h036542;
    stim[13] = 22'h00100e;
    stim[14] = 22'h169678;
    stim[15] = 22'h1c1ae5;
    stim[16] = 22'h179f43;
    stim[17] = 22'h0fa106;
    stim[18] = 22'h017a57;
    stim[19] = 22'h08a15b;
    stim[20] = 22'h0d1be8;
    stim[21] = 22'h1a7738;
    stim[22] = 22'h0c504b;
    stim[23] = 22'h133510;
    stim[24] = 22'h0821e5;
    stim[25] = 22'h087f9a;
    stim[26] = 22'h1b6db1;
    stim[27] = 22'h1d6701;
    stim[28] = 22'h0c1803;
    stim[29] = 22'h197043;
    stim[30] = 22'h195572;
    stim[31] = 22'h10fec1;
    stim[32] = 22'h15253e;
    stim[33] = 22'h14905c;
    stim[34] = 22'h0ce24c;
    stim[35] = 22'h0c42d3;
    stim[36] = 22'h10338a;
    stim[37] = 22'h072b0f;
    stim[38] = 22'h0e3470;
    stim[39] = 22'h0a47c0;
    stim[40] = 22'h05179b;
    stim[41] = 22'h172853;
    stim[42] = 22'h114d66;
    stim[43] = 22'h198ba9;
    stim[44] = 22'h1fce57;
    stim[45] = 22'h1e9164;
    stim[46] = 22'h07b4dc;
    stim[47] = 22'h1ce4f5;
    stim[48] = 22'h116385;
    stim[49] = 22'h068e09;
    stim[50] = 22'h117064;
    stim[51] = 22'h111c3a;
    stim[52] = 22'h0f7074;
    stim[53] = 22'h047482;
    stim[54] = 22'h1af7e6;
    stim[55] = 22'h081ad4;
    stim[56] = 22'h0f94eb;
    stim[57] = 22'h1ce8be;
    stim[58] = 22'h0345ac;
    stim[59] = 22'h17c90d;
    stim[60] = 22'h1e1318;
    stim[61] = 22'h0e5bd5;
    stim[62] = 22'h03aa80;
    stim[63] = 22'h07b3c2;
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
      expv[0] = 24'hxxxxx5;
      expv[1] = 24'h200102;
      expv[2] = 24'ha00008;
      expv[3] = 24'he80908;
      expv[4] = 24'h6c040e;
      expv[5] = 24'h660d0e;
      expv[6] = 24'heb090a;
      expv[7] = 24'h408d08;
      expv[8] = 24'h400549;
      expv[9] = 24'h40444f;
      expv[10] = 24'hd0294a;
      expv[11] = 24'h500588;
      expv[12] = 24'h50058c;
      expv[13] = 24'hd008ce;
      expv[14] = 24'h501dc1;
      expv[15] = 24'h670d0b;
      expv[16] = 24'h408d0c;
      expv[17] = 24'h40444e;
      expv[18] = 24'hd0294e;
      expv[19] = 24'h502544;
      expv[20] = 24'hd00988;
      expv[21] = 24'h500d89;
      expv[22] = 24'hd009cc;
      expv[23] = 24'h501dc0;
      expv[24] = 24'h67050b;
      expv[25] = 24'hc0880c;
      expv[26] = 24'h404541;
      expv[27] = 24'h502540;
      expv[28] = 24'hd02844;
      expv[29] = 24'h500d84;
      expv[30] = 24'h500d8d;
      expv[31] = 24'h500dc8;
      expv[32] = 24'h5015cf;
      expv[33] = 24'h670d0a;
      expv[34] = 24'h40850a;
      expv[35] = 24'h40454c;
      expv[36] = 24'h502d4c;
      expv[37] = 24'h50044e;
      expv[38] = 24'hd00988;
      expv[39] = 24'h500588;
      expv[40] = 24'hd008cc;
      expv[41] = 24'h5005c4;
      expv[42] = 24'h5015cf;
      expv[43] = 24'h670509;
      expv[44] = 24'h40850e;
      expv[45] = 24'h404d4b;
      expv[46] = 24'hd0294a;
      expv[47] = 24'h50054b;
      expv[48] = 24'h50058a;
      expv[49] = 24'h500488;
      expv[50] = 24'h500dcb;
      expv[51] = 24'h500dcd;
      expv[52] = 24'hd019ce;
      expv[53] = 24'h650d04;
      expv[54] = 24'h400d0f;
      expv[55] = 24'h408d0a;
      expv[56] = 24'h400d4d;
      expv[57] = 24'h40454f;
      expv[58] = 24'h502c4b;
      expv[59] = 24'h50054a;
      expv[60] = 24'h500d88;
      expv[61] = 24'h500d8a;
      expv[62] = 24'h5004c8;
      expv[63] = 24'h500dcc;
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
