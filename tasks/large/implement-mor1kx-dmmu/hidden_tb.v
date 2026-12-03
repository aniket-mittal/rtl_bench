// Hidden tests: 5000 cycles of seeded random inputs (seed 1621729340); the submission must match reference.v
// cycle by cycle. Reference outputs that are x are don't care. Verifier only; the grader renames reference.v's
// modules to <name>__ref before compiling.
`timescale 1ns/1ps
module tb;
  localparam N = 5000;
  localparam OW = 103;
  reg clk;
  reg [0:0] i_0;
  reg [0:0] i_1;
  reg [31:0] i_2;
  reg [31:0] i_3;
  reg [0:0] i_4;
  reg [0:0] i_5;
  reg [0:0] i_6;
  reg [0:0] i_7;
  reg [31:0] i_8;
  reg [0:0] i_9;
  reg [15:0] i_10;
  reg [0:0] i_11;
  reg [0:0] i_12;
  reg [31:0] i_13;
  wire [OW-1:0] out_dut, out_ref;
  integer seed, c, b, bad, mismatches, shown;

  mor1kx_dmmu dut (
    .clk(clk),
    .rst(i_0),
    .enable_i(i_1),
    .virt_addr_i(i_2),
    .virt_addr_match_i(i_3),
    .op_store_i(i_4),
    .op_load_i(i_5),
    .supervisor_mode_i(i_6),
    .tlb_reload_ack_i(i_7),
    .tlb_reload_data_i(i_8),
    .tlb_reload_pagefault_clear_i(i_9),
    .spr_bus_addr_i(i_10),
    .spr_bus_we_i(i_11),
    .spr_bus_stb_i(i_12),
    .spr_bus_dat_i(i_13),
    .phys_addr_o(out_dut[102:71]),
    .cache_inhibit_o(out_dut[70:70]),
    .tlb_miss_o(out_dut[69:69]),
    .pagefault_o(out_dut[68:68]),
    .tlb_reload_req_o(out_dut[67:67]),
    .tlb_reload_busy_o(out_dut[66:66]),
    .tlb_reload_addr_o(out_dut[65:34]),
    .tlb_reload_pagefault_o(out_dut[33:33]),
    .spr_bus_dat_o(out_dut[32:1]),
    .spr_bus_ack_o(out_dut[0:0])
  );
  mor1kx_dmmu__ref ref_i (
    .clk(clk),
    .rst(i_0),
    .enable_i(i_1),
    .virt_addr_i(i_2),
    .virt_addr_match_i(i_3),
    .op_store_i(i_4),
    .op_load_i(i_5),
    .supervisor_mode_i(i_6),
    .tlb_reload_ack_i(i_7),
    .tlb_reload_data_i(i_8),
    .tlb_reload_pagefault_clear_i(i_9),
    .spr_bus_addr_i(i_10),
    .spr_bus_we_i(i_11),
    .spr_bus_stb_i(i_12),
    .spr_bus_dat_i(i_13),
    .phys_addr_o(out_ref[102:71]),
    .cache_inhibit_o(out_ref[70:70]),
    .tlb_miss_o(out_ref[69:69]),
    .pagefault_o(out_ref[68:68]),
    .tlb_reload_req_o(out_ref[67:67]),
    .tlb_reload_busy_o(out_ref[66:66]),
    .tlb_reload_addr_o(out_ref[65:34]),
    .tlb_reload_pagefault_o(out_ref[33:33]),
    .spr_bus_dat_o(out_ref[32:1]),
    .spr_bus_ack_o(out_ref[0:0])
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
    seed = 1621729340;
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
      #4 check;
      #1 clk = 1'b1;
      #5 clk = 1'b0;
    end
    if (mismatches == 0) $display("PASS %0d/%0d cycles", N, N);
    else $display("FAIL %0d/%0d cycles mismatched", mismatches, N);
    $finish;
  end
endmodule
