// Hidden tests: 5000 cycles of seeded random inputs (seed 2785364364); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 317;
  reg clk;
  reg [0:0] i_0;
  reg [31:0] i_1;
  reg [0:0] i_2;
  reg [0:0] i_3;
  reg [0:0] i_4;
  reg [31:0] i_5;
  reg [0:0] i_6;
  reg [43:0] i_7;
  reg [127:0] i_8;
  reg [0:0] i_9;
  reg [0:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [0:0] i_13;
  reg [2:0] i_14;
  reg [0:0] i_15;
  reg [31:0] i_16;
  reg [1:0] i_17;
  reg [6:0] i_18;
  reg [0:0] i_19;
  reg [2:0] i_20;
  reg [0:0] i_21;
  reg [31:0] i_22;
  reg [0:0] i_23;
  reg [0:0] i_24;
  reg [31:0] i_25;
  reg [31:0] i_26;
  reg [31:0] i_27;
  reg [31:0] i_28;
  reg [0:0] i_29;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  ibex_if_stage dut (
    .clk_i(clk),
    .rst_ni(i_0),
    .boot_addr_i(i_1),
    .req_i(i_2),
    .instr_gnt_i(i_3),
    .instr_rvalid_i(i_4),
    .instr_rdata_i(i_5),
    .instr_bus_err_i(i_6),
    .ic_tag_rdata_i(i_7),
    .ic_data_rdata_i(i_8),
    .ic_scr_key_valid_i(i_9),
    .pmp_err_if_i(i_10),
    .pmp_err_if_plus2_i(i_11),
    .instr_valid_clear_i(i_12),
    .pc_set_i(i_13),
    .pc_mux_i(i_14),
    .nt_branch_mispredict_i(i_15),
    .nt_branch_addr_i(i_16),
    .exc_pc_mux_i(i_17),
    .exc_cause(i_18),
    .dummy_instr_en_i(i_19),
    .dummy_instr_mask_i(i_20),
    .dummy_instr_seed_en_i(i_21),
    .dummy_instr_seed_i(i_22),
    .icache_enable_i(i_23),
    .icache_inval_i(i_24),
    .branch_target_ex_i(i_25),
    .csr_mepc_i(i_26),
    .csr_depc_i(i_27),
    .csr_mtvec_i(i_28),
    .id_in_ready_i(i_29),
    .instr_req_o(out_dut[316:316]),
    .instr_addr_o(out_dut[315:284]),
    .instr_intg_err_o(out_dut[283:283]),
    .ic_tag_req_o(out_dut[282:281]),
    .ic_tag_write_o(out_dut[280:280]),
    .ic_tag_addr_o(out_dut[279:272]),
    .ic_tag_wdata_o(out_dut[271:250]),
    .ic_data_req_o(out_dut[249:248]),
    .ic_data_write_o(out_dut[247:247]),
    .ic_data_addr_o(out_dut[246:239]),
    .ic_data_wdata_o(out_dut[238:175]),
    .ic_scr_key_req_o(out_dut[174:174]),
    .instr_valid_id_o(out_dut[173:173]),
    .instr_new_id_o(out_dut[172:172]),
    .instr_rdata_id_o(out_dut[171:140]),
    .instr_rdata_alu_id_o(out_dut[139:108]),
    .instr_rdata_c_id_o(out_dut[107:92]),
    .instr_is_compressed_id_o(out_dut[91:91]),
    .instr_gets_expanded_id_o(out_dut[90:89]),
    .instr_expanded_id_o(out_dut[88:73]),
    .instr_bp_taken_o(out_dut[72:72]),
    .instr_fetch_err_o(out_dut[71:71]),
    .instr_fetch_err_plus2_o(out_dut[70:70]),
    .illegal_c_insn_id_o(out_dut[69:69]),
    .dummy_instr_id_o(out_dut[68:68]),
    .pc_if_o(out_dut[67:36]),
    .pc_id_o(out_dut[35:4]),
    .icache_ecc_error_o(out_dut[3:3]),
    .csr_mtvec_init_o(out_dut[2:2]),
    .pc_mismatch_alert_o(out_dut[1:1]),
    .if_busy_o(out_dut[0:0])
  );
  ibex_if_stage__ref ref_i (
    .clk_i(clk),
    .rst_ni(i_0),
    .boot_addr_i(i_1),
    .req_i(i_2),
    .instr_gnt_i(i_3),
    .instr_rvalid_i(i_4),
    .instr_rdata_i(i_5),
    .instr_bus_err_i(i_6),
    .ic_tag_rdata_i(i_7),
    .ic_data_rdata_i(i_8),
    .ic_scr_key_valid_i(i_9),
    .pmp_err_if_i(i_10),
    .pmp_err_if_plus2_i(i_11),
    .instr_valid_clear_i(i_12),
    .pc_set_i(i_13),
    .pc_mux_i(i_14),
    .nt_branch_mispredict_i(i_15),
    .nt_branch_addr_i(i_16),
    .exc_pc_mux_i(i_17),
    .exc_cause(i_18),
    .dummy_instr_en_i(i_19),
    .dummy_instr_mask_i(i_20),
    .dummy_instr_seed_en_i(i_21),
    .dummy_instr_seed_i(i_22),
    .icache_enable_i(i_23),
    .icache_inval_i(i_24),
    .branch_target_ex_i(i_25),
    .csr_mepc_i(i_26),
    .csr_depc_i(i_27),
    .csr_mtvec_i(i_28),
    .id_in_ready_i(i_29),
    .instr_req_o(out_ref[316:316]),
    .instr_addr_o(out_ref[315:284]),
    .instr_intg_err_o(out_ref[283:283]),
    .ic_tag_req_o(out_ref[282:281]),
    .ic_tag_write_o(out_ref[280:280]),
    .ic_tag_addr_o(out_ref[279:272]),
    .ic_tag_wdata_o(out_ref[271:250]),
    .ic_data_req_o(out_ref[249:248]),
    .ic_data_write_o(out_ref[247:247]),
    .ic_data_addr_o(out_ref[246:239]),
    .ic_data_wdata_o(out_ref[238:175]),
    .ic_scr_key_req_o(out_ref[174:174]),
    .instr_valid_id_o(out_ref[173:173]),
    .instr_new_id_o(out_ref[172:172]),
    .instr_rdata_id_o(out_ref[171:140]),
    .instr_rdata_alu_id_o(out_ref[139:108]),
    .instr_rdata_c_id_o(out_ref[107:92]),
    .instr_is_compressed_id_o(out_ref[91:91]),
    .instr_gets_expanded_id_o(out_ref[90:89]),
    .instr_expanded_id_o(out_ref[88:73]),
    .instr_bp_taken_o(out_ref[72:72]),
    .instr_fetch_err_o(out_ref[71:71]),
    .instr_fetch_err_plus2_o(out_ref[70:70]),
    .illegal_c_insn_id_o(out_ref[69:69]),
    .dummy_instr_id_o(out_ref[68:68]),
    .pc_if_o(out_ref[67:36]),
    .pc_id_o(out_ref[35:4]),
    .icache_ecc_error_o(out_ref[3:3]),
    .csr_mtvec_init_o(out_ref[2:2]),
    .pc_mismatch_alert_o(out_ref[1:1]),
    .if_busy_o(out_ref[0:0])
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
    seed = 2785364364;
    clk = 1'b0;
    mismatches = 0;
    shown = 0;
    for (c = 0; c < N; c = c + 1) begin
      i_0 = (c < 2 || ($random(seed) & 63) == 0) ? 1'b0 : 1'b1;
      i_1 = {$random(seed)};
      i_2 = {$random(seed)};
      i_3 = {$random(seed)};
      i_4 = {$random(seed)};
      i_5 = {$random(seed)};
      i_6 = {$random(seed)};
      i_7 = {$random(seed), $random(seed)};
      i_8 = {$random(seed), $random(seed), $random(seed), $random(seed)};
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
