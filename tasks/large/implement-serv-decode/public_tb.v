// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 31;
  localparam OW = 57;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_decode dut (
    .clk(clk),
    .i_wb_rdt(in_vec[30:1]),
    .i_wb_en(in_vec[0:0]),
    .o_sh_right(out_vec[56:56]),
    .o_bne_or_bge(out_vec[55:55]),
    .o_cond_branch(out_vec[54:54]),
    .o_e_op(out_vec[53:53]),
    .o_ebreak(out_vec[52:52]),
    .o_branch_op(out_vec[51:51]),
    .o_shift_op(out_vec[50:50]),
    .o_rd_op(out_vec[49:49]),
    .o_two_stage_op(out_vec[48:48]),
    .o_dbus_en(out_vec[47:47]),
    .o_mdu_op(out_vec[46:46]),
    .o_ext_funct3(out_vec[45:43]),
    .o_bufreg_rs1_en(out_vec[42:42]),
    .o_bufreg_imm_en(out_vec[41:41]),
    .o_bufreg_clr_lsb(out_vec[40:40]),
    .o_bufreg_sh_signed(out_vec[39:39]),
    .o_ctrl_jal_or_jalr(out_vec[38:38]),
    .o_ctrl_utype(out_vec[37:37]),
    .o_ctrl_pc_rel(out_vec[36:36]),
    .o_ctrl_mret(out_vec[35:35]),
    .o_alu_sub(out_vec[34:34]),
    .o_alu_bool_op(out_vec[33:32]),
    .o_alu_cmp_eq(out_vec[31:31]),
    .o_alu_cmp_sig(out_vec[30:30]),
    .o_alu_rd_sel(out_vec[29:27]),
    .o_mem_signed(out_vec[26:26]),
    .o_mem_word(out_vec[25:25]),
    .o_mem_half(out_vec[24:24]),
    .o_mem_cmd(out_vec[23:23]),
    .o_csr_en(out_vec[22:22]),
    .o_csr_addr(out_vec[21:20]),
    .o_csr_mstatus_en(out_vec[19:19]),
    .o_csr_mie_en(out_vec[18:18]),
    .o_csr_mcause_en(out_vec[17:17]),
    .o_csr_source(out_vec[16:15]),
    .o_csr_d_sel(out_vec[14:14]),
    .o_csr_imm_en(out_vec[13:13]),
    .o_mtval_pc(out_vec[12:12]),
    .o_immdec_ctrl(out_vec[11:8]),
    .o_immdec_en(out_vec[7:4]),
    .o_op_b_source(out_vec[3:3]),
    .o_rd_mem_en(out_vec[2:2]),
    .o_rd_csr_en(out_vec[1:1]),
    .o_rd_alu_en(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 31'h4d588dfc;
    stim[1] = 31'h29bde890;
    stim[2] = 31'h02c1816f;
    stim[3] = 31'h5738552a;
    stim[4] = 31'h5707670f;
    stim[5] = 31'h59c5dc54;
    stim[6] = 31'h5ba7aa85;
    stim[7] = 31'h2e12ba2c;
    stim[8] = 31'h71c67bd2;
    stim[9] = 31'h1ccfff67;
    stim[10] = 31'h25946a96;
    stim[11] = 31'h026fef51;
    stim[12] = 31'h2c6a97c8;
    stim[13] = 31'h4345ae1c;
    stim[14] = 31'h7a9ab2e4;
    stim[15] = 31'h45b65933;
    stim[16] = 31'h3c8c1f11;
    stim[17] = 31'h3c5ace74;
    stim[18] = 31'h524ac1c7;
    stim[19] = 31'h7a4af52d;
    stim[20] = 31'h060a4be7;
    stim[21] = 31'h1080d75b;
    stim[22] = 31'h5f7a0174;
    stim[23] = 31'h76977d0d;
    stim[24] = 31'h7a7d085b;
    stim[25] = 31'h7dde4b3a;
    stim[26] = 31'h2914bba5;
    stim[27] = 31'h32924b5b;
    stim[28] = 31'h212f6b3a;
    stim[29] = 31'h7619af3a;
    stim[30] = 31'h3d700661;
    stim[31] = 31'h229142c1;
    stim[32] = 31'h6d6ccc0f;
    stim[33] = 31'h42047ec4;
    stim[34] = 31'h1f7821ab;
    stim[35] = 31'h2c3ecec3;
    stim[36] = 31'h2efff5cd;
    stim[37] = 31'h201a62b1;
    stim[38] = 31'h49679a8e;
    stim[39] = 31'h168ff8ef;
    stim[40] = 31'h374f5f63;
    stim[41] = 31'h2ab07a60;
    stim[42] = 31'h3e5ee9d0;
    stim[43] = 31'h49bd0c50;
    stim[44] = 31'h0707cf48;
    stim[45] = 31'h55c06cd7;
    stim[46] = 31'h75cf6892;
    stim[47] = 31'h7606f270;
    stim[48] = 31'h1e4a9513;
    stim[49] = 31'h55878d47;
    stim[50] = 31'h6a6542bd;
    stim[51] = 31'h7d425fdd;
    stim[52] = 31'h10d49069;
    stim[53] = 31'h1a4fead3;
    stim[54] = 31'h554b8525;
    stim[55] = 31'h58fb88ad;
    stim[56] = 31'h11b25336;
    stim[57] = 31'h4c05cbf1;
    stim[58] = 31'h0d791aef;
    stim[59] = 31'h4c6addef;
    stim[60] = 31'h2e61f761;
    stim[61] = 31'h7c809fcc;
    stim[62] = 31'h59db60fb;
    stim[63] = 31'h18ae3fdf;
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
      expv[0] = 57'hxxxxxxxxxxxxxxx;
      expv[1] = 57'hxxxxxxxxxxxxxxx;
      expv[2] = 57'hxxxxxxxxxxxxxxx;
      expv[3] = 57'h02e0154cc0018e0;
      expv[4] = 57'h02e0154cc0018e0;
      expv[5] = 57'h1062430600040e0;
      expv[6] = 57'h1062430600040e0;
      expv[7] = 57'h1c3ae156100c0e4;
      expv[8] = 57'h1c3ae156100c0e4;
      expv[9] = 57'h1c3ae156100c0e4;
      expv[10] = 57'h19b3b572311d8e0;
      expv[11] = 57'h19b3b572311d8e0;
      expv[12] = 57'h1d1ae1561a0c39c;
      expv[13] = 57'h1d1ae1561a0c39c;
      expv[14] = 57'h1d1ae1561a0c39c;
      expv[15] = 57'h1d1ae1561a0c39c;
      expv[16] = 57'h08b1e4717919ac8;
      expv[17] = 57'h0d19e971791839c;
      expv[18] = 57'h0d19e971791839c;
      expv[19] = 57'h0118610cc200070;
      expv[20] = 57'h15a309622617ce2;
      expv[21] = 57'h09b0b55c52098e0;
      expv[22] = 57'h0021426569100e8;
      expv[23] = 57'h0021426569100e8;
      expv[24] = 57'h1c23c972311c0c1;
      expv[25] = 57'h0960ca5c5b080e8;
      expv[26] = 57'h0960ca5c5b080e8;
      expv[27] = 57'h1cb3a872311dce4;
      expv[28] = 57'h0860ca5c59080e8;
      expv[29] = 57'h0860ca5c59080e8;
      expv[30] = 57'h0860ca5c59080e8;
      expv[31] = 57'h04b0394cc101ec4;
      expv[32] = 57'h0438690cc1002c4;
      expv[33] = 57'h0960cb5c51080e0;
      expv[34] = 57'h0960cb5c51080e0;
      expv[35] = 57'h11e2454607078e2;
      expv[36] = 57'h0918e95c5108250;
      expv[37] = 57'h1523496223140c1;
      expv[38] = 57'h159239460905f9c;
      expv[39] = 57'h159239460905f9c;
      expv[40] = 57'h19a39572361f8e2;
      expv[41] = 57'h09b1ec717219ac0;
      expv[42] = 57'h09b1ec717219ac0;
      expv[43] = 57'h09b1ec717219ac0;
      expv[44] = 57'h09b1ec717219ac0;
      expv[45] = 57'h09b1ec717219ac0;
      expv[46] = 57'h181ae156190c0f8;
      expv[47] = 57'h181ae156190c0f8;
      expv[48] = 57'h181ae156190c0f8;
      expv[49] = 57'h011960656a102d8;
      expv[50] = 57'h0818e15c5108070;
      expv[51] = 57'h06e0084cc801cc8;
      expv[52] = 57'h0c31c8717918089;
      expv[53] = 57'h04a1106561b1ec2;
      expv[54] = 57'h191ae0561a0c2d8;
      expv[55] = 57'h05b0204cc101ce4;
      expv[56] = 57'h0de0815c5509cc2;
      expv[57] = 57'h0de0815c5509cc2;
      expv[58] = 57'h0c90b15c5909f9c;
      expv[59] = 57'h09a1957175198e2;
      expv[60] = 57'h09a1957175198e2;
      expv[61] = 57'h14b339622015ec4;
      expv[62] = 57'h14b339622015ec4;
      expv[63] = 57'h11e245460d078ea;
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
