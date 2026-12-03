// Hidden tests: 5000 cycles of seeded random inputs (seed 954452575); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 57;
  reg clk;
  reg [29:0] i_0;
  reg [0:0] i_1;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  serv_decode dut (
    .clk(clk),
    .i_wb_rdt(i_0),
    .i_wb_en(i_1),
    .o_sh_right(out_dut[56:56]),
    .o_bne_or_bge(out_dut[55:55]),
    .o_cond_branch(out_dut[54:54]),
    .o_e_op(out_dut[53:53]),
    .o_ebreak(out_dut[52:52]),
    .o_branch_op(out_dut[51:51]),
    .o_shift_op(out_dut[50:50]),
    .o_rd_op(out_dut[49:49]),
    .o_two_stage_op(out_dut[48:48]),
    .o_dbus_en(out_dut[47:47]),
    .o_mdu_op(out_dut[46:46]),
    .o_ext_funct3(out_dut[45:43]),
    .o_bufreg_rs1_en(out_dut[42:42]),
    .o_bufreg_imm_en(out_dut[41:41]),
    .o_bufreg_clr_lsb(out_dut[40:40]),
    .o_bufreg_sh_signed(out_dut[39:39]),
    .o_ctrl_jal_or_jalr(out_dut[38:38]),
    .o_ctrl_utype(out_dut[37:37]),
    .o_ctrl_pc_rel(out_dut[36:36]),
    .o_ctrl_mret(out_dut[35:35]),
    .o_alu_sub(out_dut[34:34]),
    .o_alu_bool_op(out_dut[33:32]),
    .o_alu_cmp_eq(out_dut[31:31]),
    .o_alu_cmp_sig(out_dut[30:30]),
    .o_alu_rd_sel(out_dut[29:27]),
    .o_mem_signed(out_dut[26:26]),
    .o_mem_word(out_dut[25:25]),
    .o_mem_half(out_dut[24:24]),
    .o_mem_cmd(out_dut[23:23]),
    .o_csr_en(out_dut[22:22]),
    .o_csr_addr(out_dut[21:20]),
    .o_csr_mstatus_en(out_dut[19:19]),
    .o_csr_mie_en(out_dut[18:18]),
    .o_csr_mcause_en(out_dut[17:17]),
    .o_csr_source(out_dut[16:15]),
    .o_csr_d_sel(out_dut[14:14]),
    .o_csr_imm_en(out_dut[13:13]),
    .o_mtval_pc(out_dut[12:12]),
    .o_immdec_ctrl(out_dut[11:8]),
    .o_immdec_en(out_dut[7:4]),
    .o_op_b_source(out_dut[3:3]),
    .o_rd_mem_en(out_dut[2:2]),
    .o_rd_csr_en(out_dut[1:1]),
    .o_rd_alu_en(out_dut[0:0])
  );
  serv_decode__ref ref_i (
    .clk(clk),
    .i_wb_rdt(i_0),
    .i_wb_en(i_1),
    .o_sh_right(out_ref[56:56]),
    .o_bne_or_bge(out_ref[55:55]),
    .o_cond_branch(out_ref[54:54]),
    .o_e_op(out_ref[53:53]),
    .o_ebreak(out_ref[52:52]),
    .o_branch_op(out_ref[51:51]),
    .o_shift_op(out_ref[50:50]),
    .o_rd_op(out_ref[49:49]),
    .o_two_stage_op(out_ref[48:48]),
    .o_dbus_en(out_ref[47:47]),
    .o_mdu_op(out_ref[46:46]),
    .o_ext_funct3(out_ref[45:43]),
    .o_bufreg_rs1_en(out_ref[42:42]),
    .o_bufreg_imm_en(out_ref[41:41]),
    .o_bufreg_clr_lsb(out_ref[40:40]),
    .o_bufreg_sh_signed(out_ref[39:39]),
    .o_ctrl_jal_or_jalr(out_ref[38:38]),
    .o_ctrl_utype(out_ref[37:37]),
    .o_ctrl_pc_rel(out_ref[36:36]),
    .o_ctrl_mret(out_ref[35:35]),
    .o_alu_sub(out_ref[34:34]),
    .o_alu_bool_op(out_ref[33:32]),
    .o_alu_cmp_eq(out_ref[31:31]),
    .o_alu_cmp_sig(out_ref[30:30]),
    .o_alu_rd_sel(out_ref[29:27]),
    .o_mem_signed(out_ref[26:26]),
    .o_mem_word(out_ref[25:25]),
    .o_mem_half(out_ref[24:24]),
    .o_mem_cmd(out_ref[23:23]),
    .o_csr_en(out_ref[22:22]),
    .o_csr_addr(out_ref[21:20]),
    .o_csr_mstatus_en(out_ref[19:19]),
    .o_csr_mie_en(out_ref[18:18]),
    .o_csr_mcause_en(out_ref[17:17]),
    .o_csr_source(out_ref[16:15]),
    .o_csr_d_sel(out_ref[14:14]),
    .o_csr_imm_en(out_ref[13:13]),
    .o_mtval_pc(out_ref[12:12]),
    .o_immdec_ctrl(out_ref[11:8]),
    .o_immdec_en(out_ref[7:4]),
    .o_op_b_source(out_ref[3:3]),
    .o_rd_mem_en(out_ref[2:2]),
    .o_rd_csr_en(out_ref[1:1]),
    .o_rd_alu_en(out_ref[0:0])
  );

  task check;
    begin
      bad = 0;
      for (b = 0; b < OW; b = b + 1)
        if (out_ref[b] !== 1'bx && out_dut[b] !== out_ref[b]) bad = 1;
      if (bad) begin
        mismatches = mismatches + 1;
        if (shown < 10) begin
          $display("MISMATCH cycle %0d: expected=%h got=%h", c, out_ref, out_dut);
          shown = shown + 1;
        end
      end
    end
  endtask

  initial begin
    seed = 954452575;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = {$random(seed)};
      i_1 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
