// Hidden tests: 5000 cycles of seeded random inputs (seed 2960309492); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 116;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [3:0] i_4;
  reg [3:0] i_5;
  reg [15:0] i_6;
  reg [31:0] i_7;
  reg [0:0] i_8;
  reg [31:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [0:0] i_14;
  reg [0:0] i_15;
  reg [0:0] i_16;
  reg [0:0] i_17;
  reg [0:0] i_18;
  reg [0:0] i_19;
  reg [0:0] i_20;
  reg [0:0] i_21;
  reg [0:0] i_22;
  reg [0:0] i_23;
  reg [0:0] i_24;
  reg [0:0] i_25;
  reg [0:0] i_26;
  reg [0:0] i_27;
  reg [7:0] i_28;
  reg [1:0] i_29;
  reg [0:0] i_30;
  reg [0:0] i_31;
  reg [9:0] i_32;
  reg [31:0] i_33;
  reg [0:0] i_34;
  reg [0:0] i_35;
  reg [31:0] i_36;
  reg [31:0] i_37;
  reg [31:0] i_38;
  reg [31:0] i_39;
  reg [0:0] i_40;
  reg [0:0] i_41;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_execute_alu dut (
    .clk(clk),
    .rst(i_0),
    .padv_decode_i(i_1),
    .padv_execute_i(i_2),
    .pipeline_flush_i(i_3),
    .opc_alu_i(i_4),
    .opc_alu_secondary_i(i_5),
    .imm16_i(i_6),
    .immediate_i(i_7),
    .immediate_sel_i(i_8),
    .decode_immediate_i(i_9),
    .decode_immediate_sel_i(i_10),
    .decode_valid_i(i_11),
    .decode_op_mul_i(i_12),
    .op_alu_i(i_13),
    .op_add_i(i_14),
    .op_mul_i(i_15),
    .op_mul_signed_i(i_16),
    .op_mul_unsigned_i(i_17),
    .op_div_i(i_18),
    .op_div_signed_i(i_19),
    .op_div_unsigned_i(i_20),
    .op_shift_i(i_21),
    .op_ffl1_i(i_22),
    .op_setflag_i(i_23),
    .op_mtspr_i(i_24),
    .op_mfspr_i(i_25),
    .op_movhi_i(i_26),
    .op_ext_i(i_27),
    .op_fpu_i(i_28),
    .fpu_round_mode_i(i_29),
    .op_jbr_i(i_30),
    .op_jr_i(i_31),
    .immjbr_upper_i(i_32),
    .pc_execute_i(i_33),
    .adder_do_sub_i(i_34),
    .adder_do_carry_i(i_35),
    .decode_rfa_i(i_36),
    .decode_rfb_i(i_37),
    .rfa_i(i_38),
    .rfb_i(i_39),
    .flag_i(i_40),
    .carry_i(i_41),
    .flag_set_o(out_dut[115:115]),
    .flag_clear_o(out_dut[114:114]),
    .carry_set_o(out_dut[113:113]),
    .carry_clear_o(out_dut[112:112]),
    .overflow_set_o(out_dut[111:111]),
    .overflow_clear_o(out_dut[110:110]),
    .fpcsr_o(out_dut[109:98]),
    .fpcsr_set_o(out_dut[97:97]),
    .alu_result_o(out_dut[96:65]),
    .alu_valid_o(out_dut[64:64]),
    .mul_result_o(out_dut[63:32]),
    .adder_result_o(out_dut[31:0])
  );
  mor1kx_execute_alu__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .padv_decode_i(i_1),
    .padv_execute_i(i_2),
    .pipeline_flush_i(i_3),
    .opc_alu_i(i_4),
    .opc_alu_secondary_i(i_5),
    .imm16_i(i_6),
    .immediate_i(i_7),
    .immediate_sel_i(i_8),
    .decode_immediate_i(i_9),
    .decode_immediate_sel_i(i_10),
    .decode_valid_i(i_11),
    .decode_op_mul_i(i_12),
    .op_alu_i(i_13),
    .op_add_i(i_14),
    .op_mul_i(i_15),
    .op_mul_signed_i(i_16),
    .op_mul_unsigned_i(i_17),
    .op_div_i(i_18),
    .op_div_signed_i(i_19),
    .op_div_unsigned_i(i_20),
    .op_shift_i(i_21),
    .op_ffl1_i(i_22),
    .op_setflag_i(i_23),
    .op_mtspr_i(i_24),
    .op_mfspr_i(i_25),
    .op_movhi_i(i_26),
    .op_ext_i(i_27),
    .op_fpu_i(i_28),
    .fpu_round_mode_i(i_29),
    .op_jbr_i(i_30),
    .op_jr_i(i_31),
    .immjbr_upper_i(i_32),
    .pc_execute_i(i_33),
    .adder_do_sub_i(i_34),
    .adder_do_carry_i(i_35),
    .decode_rfa_i(i_36),
    .decode_rfb_i(i_37),
    .rfa_i(i_38),
    .rfb_i(i_39),
    .flag_i(i_40),
    .carry_i(i_41),
    .flag_set_o(out_ref[115:115]),
    .flag_clear_o(out_ref[114:114]),
    .carry_set_o(out_ref[113:113]),
    .carry_clear_o(out_ref[112:112]),
    .overflow_set_o(out_ref[111:111]),
    .overflow_clear_o(out_ref[110:110]),
    .fpcsr_o(out_ref[109:98]),
    .fpcsr_set_o(out_ref[97:97]),
    .alu_result_o(out_ref[96:65]),
    .alu_valid_o(out_ref[64:64]),
    .mul_result_o(out_ref[63:32]),
    .adder_result_o(out_ref[31:0])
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
    seed = 2960309492;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b1 : 1'b0;
      i_1 = {$random(seed)};
      i_2 = {$random(seed)};
      i_3 = {$random(seed)};
      i_4 = {$random(seed)};
      i_5 = {$random(seed)};
      i_6 = {$random(seed)};
      i_7 = {$random(seed)};
      i_8 = {$random(seed)};
      i_9 = {$random(seed)};
      i_10 = {$random(seed)};
      i_11 = {$random(seed)};
      i_12 = {$random(seed)};
      i_13 = {$random(seed)};
      i_14 = {$random(seed)};
      i_15 = {$random(seed)};
      i_16 = {$random(seed)};
      i_17 = {$random(seed)};
      i_18 = {$random(seed)};
      i_19 = {$random(seed)};
      i_20 = {$random(seed)};
      i_21 = {$random(seed)};
      i_22 = {$random(seed)};
      i_23 = {$random(seed)};
      i_24 = {$random(seed)};
      i_25 = {$random(seed)};
      i_26 = {$random(seed)};
      i_27 = {$random(seed)};
      i_28 = {$random(seed)};
      i_29 = {$random(seed)};
      i_30 = {$random(seed)};
      i_31 = {$random(seed)};
      i_32 = {$random(seed)};
      i_33 = {$random(seed)};
      i_34 = {$random(seed)};
      i_35 = {$random(seed)};
      i_36 = {$random(seed)};
      i_37 = {$random(seed)};
      i_38 = {$random(seed)};
      i_39 = {$random(seed)};
      i_40 = {$random(seed)};
      i_41 = {$random(seed)};
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
