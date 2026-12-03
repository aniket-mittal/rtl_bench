// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 165;
  localparam OW = 69;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_controller dut (
    .clk_i(clk),
    .rst_ni(in_vec[164:164]),
    .illegal_insn_i(in_vec[163:163]),
    .ecall_insn_i(in_vec[162:162]),
    .mret_insn_i(in_vec[161:161]),
    .dret_insn_i(in_vec[160:160]),
    .wfi_insn_i(in_vec[159:159]),
    .ebrk_insn_i(in_vec[158:158]),
    .csr_pipe_flush_i(in_vec[157:157]),
    .instr_valid_i(in_vec[156:156]),
    .instr_i(in_vec[155:124]),
    .instr_compressed_i(in_vec[123:108]),
    .instr_is_compressed_i(in_vec[107:107]),
    .instr_gets_expanded_i(in_vec[106:105]),
    .instr_bp_taken_i(in_vec[104:104]),
    .instr_fetch_err_i(in_vec[103:103]),
    .instr_fetch_err_plus2_i(in_vec[102:102]),
    .pc_id_i(in_vec[101:70]),
    .instr_exec_i(in_vec[69:69]),
    .lsu_addr_last_i(in_vec[68:37]),
    .load_err_i(in_vec[36:36]),
    .store_err_i(in_vec[35:35]),
    .mem_resp_intg_err_i(in_vec[34:34]),
    .branch_set_i(in_vec[33:33]),
    .branch_not_set_i(in_vec[32:32]),
    .jump_set_i(in_vec[31:31]),
    .csr_mstatus_mie_i(in_vec[30:30]),
    .irq_pending_i(in_vec[29:29]),
    .irqs_i(in_vec[28:11]),
    .irq_nm_ext_i(in_vec[10:10]),
    .debug_req_i(in_vec[9:9]),
    .debug_single_step_i(in_vec[8:8]),
    .debug_ebreakm_i(in_vec[7:7]),
    .debug_ebreaku_i(in_vec[6:6]),
    .trigger_match_i(in_vec[5:5]),
    .priv_mode_i(in_vec[4:3]),
    .stall_id_i(in_vec[2:2]),
    .stall_wb_i(in_vec[1:1]),
    .ready_wb_i(in_vec[0:0]),
    .ctrl_busy_o(out_vec[68:68]),
    .instr_valid_clear_o(out_vec[67:67]),
    .id_in_ready_o(out_vec[66:66]),
    .controller_run_o(out_vec[65:65]),
    .instr_req_o(out_vec[64:64]),
    .pc_set_o(out_vec[63:63]),
    .pc_mux_o(out_vec[62:60]),
    .nt_branch_mispredict_o(out_vec[59:59]),
    .exc_pc_mux_o(out_vec[58:57]),
    .exc_cause_o(out_vec[56:50]),
    .wb_exception_o(out_vec[49:49]),
    .id_exception_o(out_vec[48:48]),
    .nmi_mode_o(out_vec[47:47]),
    .debug_cause_o(out_vec[46:44]),
    .debug_csr_save_o(out_vec[43:43]),
    .debug_mode_o(out_vec[42:42]),
    .debug_mode_entering_o(out_vec[41:41]),
    .csr_save_if_o(out_vec[40:40]),
    .csr_save_id_o(out_vec[39:39]),
    .csr_save_wb_o(out_vec[38:38]),
    .csr_restore_mret_id_o(out_vec[37:37]),
    .csr_restore_dret_id_o(out_vec[36:36]),
    .csr_save_cause_o(out_vec[35:35]),
    .csr_mtval_o(out_vec[34:3]),
    .flush_id_o(out_vec[2:2]),
    .perf_jump_o(out_vec[1:1]),
    .perf_tbranch_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 165'h05f1275097c75791b552df82b1c5cc01afefa19c42;
    stim[1] = 165'h05d639dc53961ecbce07305280c7e917bbfa79651b;
    stim[2] = 165'h136038e2834ef5de755cfc5013fc8fa0d9baa3c727;
    stim[3] = 165'h1c595dbd2815186c8760cc4268745f49252cacdb9e;
    stim[4] = 165'h111584b73b6a3b7bb161a12bf3966dfce62d14a5be;
    stim[5] = 165'h1b48cdc5bba6e7618a3e98c7e4e8ffcfeb75d3c9aa;
    stim[6] = 165'h1cdc1c0e2f39f3a482404cd18a75cfd2cf5877a1f3;
    stim[7] = 165'h1fe4cdd870231274ba38e60f24f8e4828185f9a767;
    stim[8] = 165'h104b0db9ab855e9d6466810b7c0c6c20b5573ddfae;
    stim[9] = 165'h18b61b3fb6540403c711b6ed3c0789f9dfbb376937;
    stim[10] = 165'h19d933e1f55af0e5c3ffdce62babd592bff7d5bd67;
    stim[11] = 165'h13b756f9d403d1808d001dbdfd52e805435e7b15b2;
    stim[12] = 165'h18914d5082fd6e5a8842faf20ca70da77505044049;
    stim[13] = 165'h1b9ac754c9e63326b250a6d8aa8489152f47620626;
    stim[14] = 165'h10c2098be149882268d6cbbacb976788d15c213d66;
    stim[15] = 165'h19c78801bb917f02b84deaf1ba436e019e7b3f6116;
    stim[16] = 165'h1ccce11afd3c47a611066cba0039280dd8e86a29de;
    stim[17] = 165'h117fecd31f62372bdd6f0bfeb03c3af4277b88964b;
    stim[18] = 165'h1b2e030919f4c9ad8ab7d482114494c6c79cb06292;
    stim[19] = 165'h156b4bf0b966b13f11b2ee6a273648fef5cc2c0df2;
    stim[20] = 165'h132340c8c0220a9b0e8b8fb8948ff61390c6438780;
    stim[21] = 165'h11bd3c9a992fbecb5236dd0ed97a76a7a3f3f1911e;
    stim[22] = 165'h1b7aa51ad75b24d37214c10602d790b57de6ce1e20;
    stim[23] = 165'h1c5d11c54d73b66519e31c2fc30271b76e1e6f93a7;
    stim[24] = 165'h01d2971aed22f754768f20fa956f73f86222c91e5c;
    stim[25] = 165'h1d856d69275b4e23782229844a8fa4d11a2b7d062e;
    stim[26] = 165'h1d0f5a1f3f24e04e53dfae147e9573a71784428912;
    stim[27] = 165'h16e6fb781024fb61cb0b55f1f379a06fd8e44eb9b1;
    stim[28] = 165'h19cff24d4bbad5a59b8f62da5f359719ac6868d935;
    stim[29] = 165'h10c0efa312d4866cb59aaa2aee8c5812bc2c484746;
    stim[30] = 165'h1ba3785d891938877bb4e02b99004fac271ace2a5f;
    stim[31] = 165'h1dc783cc4e1f8e63a3a0cf4191a50cfddb49c293ee;
    stim[32] = 165'h1186c177381d01737b5437723f9ba8da7b77743bc2;
    stim[33] = 165'h1190c5951b5086f95d3dd1812e015d3ea1f9c16650;
    stim[34] = 165'h1c36f014ec6e91d3e1e06e3634cd7f38f2da9884e6;
    stim[35] = 165'h1c8be04687b2e6c39b5f4f2c8926da497bbb804d39;
    stim[36] = 165'h148491daa6aeb8289a92c87e6ea4e9c0130cdc66d7;
    stim[37] = 165'h1ae52714ec24356e38e11b26862cc675bd9dba81d0;
    stim[38] = 165'h19e452856fb07695726a25764bc79ea7b4371ee750;
    stim[39] = 165'h164b51ea428455fafb9f4a62dbafd04c2066259eb0;
    stim[40] = 165'h1cb22627bf7d21656b0e84a2be9494fd01deca74de;
    stim[41] = 165'h12d985c9c78723b79a7916cdb318ca427b20469181;
    stim[42] = 165'h1d9ec0a071e07924ed93513724532da5fc48126094;
    stim[43] = 165'h12e4a71f178d34fda90987efa353b7c4c6e26ddb25;
    stim[44] = 165'h199f5540e42881e072dd5f4fef993c48591de6085f;
    stim[45] = 165'h1581c4dbed216fe2b84d9b73e187c5dd99caae1b3c;
    stim[46] = 165'h17b18ae46aa85ef6a20079eb2e7e2d6c2b2eca8c5f;
    stim[47] = 165'h113c1245714f05bbd5f8c2abb4e36ada0e8b1e5675;
    stim[48] = 165'h1c1d8633f8e42d51256f24c4daa56e6885e80b1f65;
    stim[49] = 165'h1ff65f3a26eb9df75ebf084a9b4b64511de8f03c4d;
    stim[50] = 165'h12275fbc0b89095a0e1cd602ee2133304c8c7a1992;
    stim[51] = 165'h1a725b7d22667d1f5ae2307ba024b4d8b12830754d;
    stim[52] = 165'h119f307aaa2a063c3a41f27d9dee1907de3963ed89;
    stim[53] = 165'h1cf4619c8602d2a7830faff8752ad6f2ca4047fb1d;
    stim[54] = 165'h1ed7201600ef10f0dae9834ca2fd5044e4f2a9420e;
    stim[55] = 165'h16b600e772e3d3e5411f7d11ae01a8068218c49c75;
    stim[56] = 165'h18d9b06a7d8fbba3b44eabf144c3c47a281f4595b1;
    stim[57] = 165'h1a186fb9d88c28ded3b7633bf5cc6dc3b14f85d6d5;
    stim[58] = 165'h150cae02d14a67f786f5865c8165638ca0580046d8;
    stim[59] = 165'h16c020a5aca1d801bc9d51e1055c688fc1dc0ef35d;
    stim[60] = 165'h196e0181def984ebe09c24d95fa3e546249ebbbb05;
    stim[61] = 165'h1b7990e39a10ca7d352c1ca0b52db0d97a33bd83c2;
    stim[62] = 165'h1ab15cefc1dccf4edb0ab534c7a26377e5e1302f07;
    stim[63] = 165'h19438340f9c475cd201cffc3fe4451fd2fd4763f11;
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
      expv[0] = 69'h108202000000000000;
      expv[1] = 69'h108202000000000000;
      expv[2] = 69'h108202000000000000;
      expv[3] = 69'h118202200000000000;
      expv[4] = 69'h110201300000000000;
      expv[5] = 69'h110202200000000000;
      expv[6] = 69'h19a4022b0800000004;
      expv[7] = 69'h139202240000000002;
      expv[8] = 69'h19a60a24880002af4c;
      expv[9] = 69'h139202240000000003;
      expv[10] = 69'h19a61e244aeaf564ac;
      expv[11] = 69'h139202240000000001;
      expv[12] = 69'h19a6062489085f5e44;
      expv[13] = 69'h139202040000000001;
      expv[14] = 69'h19a61e244ae5d9e234;
      expv[15] = 69'h139202240000000001;
      expv[16] = 69'h19a61e04480e4a0374;
      expv[17] = 69'h139202040000000001;
      expv[18] = 69'h19a600348800000004;
      expv[19] = 69'h139202340000000002;
      expv[20] = 69'h19a616244d23fd84e4;
      expv[21] = 69'h139202340000000003;
      expv[22] = 69'h19b202042000000004;
      expv[23] = 69'h139202240000000001;
      expv[24] = 69'h108201000000000000;
      expv[25] = 69'h108202000000000000;
      expv[26] = 69'h118202200000000000;
      expv[27] = 69'h190202000000000000;
      expv[28] = 69'h19a4022b0800000004;
      expv[29] = 69'h131202240000000000;
      expv[30] = 69'h19a61e344e4013eb0c;
      expv[31] = 69'h139202340000000001;
      expv[32] = 69'h19a61e244fe6ea369c;
      expv[33] = 69'h139202340000000002;
      expv[34] = 69'h190202340000000004;
      expv[35] = 69'h139202240000000003;
      expv[36] = 69'h19a61e244ba93a7004;
      expv[37] = 69'h139202340000000002;
      expv[38] = 69'h19a61e044af1e7a9ec;
      expv[39] = 69'h1b1202340000000000;
      expv[40] = 69'h139201240000000002;
      expv[41] = 69'h139202040000000001;
      expv[42] = 69'h19a61e044914cb697c;
      expv[43] = 69'h139202040000000003;
      expv[44] = 69'h131202240000000000;
      expv[45] = 69'h19a61e044861f17764;
      expv[46] = 69'h139202240000000001;
      expv[47] = 69'h19a61e044d38dab684;
      expv[48] = 69'h139202240000000002;
      expv[49] = 69'h19a60a248b2f9d1374;
      expv[50] = 69'h139202040000000002;
      expv[51] = 69'h19a61e0448092d362c;
      expv[52] = 69'h139202040000000001;
      expv[53] = 69'h19a61e044d4ab5bcb4;
      expv[54] = 69'h139202340000000002;
      expv[55] = 69'h19a608348b0073b974;
      expv[56] = 69'h131202240000000000;
      expv[57] = 69'h19a61e244d731b70ec;
      expv[58] = 69'h1b1202340000000000;
      expv[59] = 69'h139200340000000002;
      expv[60] = 69'h139201340000000002;
      expv[61] = 69'h19a60a34880000653c;
      expv[62] = 69'h139202340000000002;
      expv[63] = 69'h19a60a348800023ae4;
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
