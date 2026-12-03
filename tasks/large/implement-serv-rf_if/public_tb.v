// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 36;
  localparam OW = 32;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  serv_rf_if dut (
    .i_cnt_en(in_vec[35:35]),
    .i_rdata0(in_vec[34:34]),
    .i_rdata1(in_vec[33:33]),
    .i_trap(in_vec[32:32]),
    .i_mret(in_vec[31:31]),
    .i_mepc(in_vec[30:30]),
    .i_mtval_pc(in_vec[29:29]),
    .i_bufreg_q(in_vec[28:28]),
    .i_bad_pc(in_vec[27:27]),
    .i_csr_en(in_vec[26:26]),
    .i_csr_addr(in_vec[25:24]),
    .i_csr(in_vec[23:23]),
    .i_rd_wen(in_vec[22:22]),
    .i_rd_waddr(in_vec[21:17]),
    .i_ctrl_rd(in_vec[16:16]),
    .i_alu_rd(in_vec[15:15]),
    .i_rd_alu_en(in_vec[14:14]),
    .i_csr_rd(in_vec[13:13]),
    .i_rd_csr_en(in_vec[12:12]),
    .i_mem_rd(in_vec[11:11]),
    .i_rd_mem_en(in_vec[10:10]),
    .i_rs1_raddr(in_vec[9:5]),
    .i_rs2_raddr(in_vec[4:0]),
    .o_wreg0(out_vec[31:26]),
    .o_wreg1(out_vec[25:20]),
    .o_wen0(out_vec[19:19]),
    .o_wen1(out_vec[18:18]),
    .o_wdata0(out_vec[17:17]),
    .o_wdata1(out_vec[16:16]),
    .o_rreg0(out_vec[15:10]),
    .o_rreg1(out_vec[9:4]),
    .o_csr_pc(out_vec[3:3]),
    .o_csr(out_vec[2:2]),
    .o_rs1(out_vec[1:1]),
    .o_rs2(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 36'hc03f47c0d;
    stim[1] = 36'h6c1110fbb;
    stim[2] = 36'h589d828bd;
    stim[3] = 36'h8ac66127d;
    stim[4] = 36'h6046b7c5f;
    stim[5] = 36'h36c3963a7;
    stim[6] = 36'h184cd6e27;
    stim[7] = 36'h926d6ddc0;
    stim[8] = 36'hfa758467d;
    stim[9] = 36'h5b3911e19;
    stim[10] = 36'hce21709ca;
    stim[11] = 36'hca6e7c72b;
    stim[12] = 36'h7d443e29b;
    stim[13] = 36'h95b183ac2;
    stim[14] = 36'h02ee85ac8;
    stim[15] = 36'he05de2102;
    stim[16] = 36'hbc9c11aa5;
    stim[17] = 36'h874916194;
    stim[18] = 36'h4b16afb70;
    stim[19] = 36'h581c0c201;
    stim[20] = 36'hc87536b1e;
    stim[21] = 36'ha015035cb;
    stim[22] = 36'hd59c04eb3;
    stim[23] = 36'ha99b42680;
    stim[24] = 36'h78c3af510;
    stim[25] = 36'h0a4dec0d9;
    stim[26] = 36'hc9736dd75;
    stim[27] = 36'h8a00ae16e;
    stim[28] = 36'h9af99201b;
    stim[29] = 36'h0e81e6cc2;
    stim[30] = 36'h456156fe5;
    stim[31] = 36'h15dccff10;
    stim[32] = 36'h1068a2b5b;
    stim[33] = 36'h700c4bfee;
    stim[34] = 36'h7b15c954e;
    stim[35] = 36'hc70739707;
    stim[36] = 36'h6d3367d72;
    stim[37] = 36'h60ad77ce6;
    stim[38] = 36'hb29add70c;
    stim[39] = 36'hb90f62bd5;
    stim[40] = 36'heae928078;
    stim[41] = 36'hf9a05106e;
    stim[42] = 36'hb256935f1;
    stim[43] = 36'hf34e2e8ee;
    stim[44] = 36'h6cf8b9aca;
    stim[45] = 36'h8957f0039;
    stim[46] = 36'hd13235e40;
    stim[47] = 36'he07899e02;
    stim[48] = 36'hc6b724d21;
    stim[49] = 36'h93f9c5dfd;
    stim[50] = 36'h22b05b288;
    stim[51] = 36'hb3f1e1ca0;
    stim[52] = 36'h49e101446;
    stim[53] = 36'hf1365ac49;
    stim[54] = 36'h1d9d323fd;
    stim[55] = 36'h4f098a246;
    stim[56] = 36'hd34f87ee2;
    stim[57] = 36'hcc7360e85;
    stim[58] = 36'h9901c2888;
    stim[59] = 36'h84d962987;
    stim[60] = 36'h3223b91f7;
    stim[61] = 36'h896ee9b53;
    stim[62] = 36'h4cf484970;
    stim[63] = 36'h40e5a5956;
    for (c = 0; c < N; c = c + 1) begin
      in_vec = stim[c];
      #1 sample;
      #1;
    end
    if ($value$plusargs("actual=%s", act_file)) begin
      fd = $fopen(act_file, "w");
      for (c = 0; c < N; c = c + 1) $fdisplay(fd, "%h", act[c]);
      $fclose(fd);
    end
    if (!$test$plusargs("nocheck")) begin
      expv[0] = 32'h6a3b00d2;
      expv[1] = 32'h2212762b;
      expv[2] = 32'h8e201632;
      expv[3] = 32'h4e0c4e20;
      expv[4] = 32'h56020a0f;
      expv[5] = 32'h8e23761d;
      expv[6] = 32'h8e204630;
      expv[7] = 32'h8e2c3a30;
      expv[8] = 32'h8e2c4e3f;
      expv[9] = 32'h8e204232;
      expv[10] = 32'h2e223a22;
      expv[11] = 32'h4e2f6622;
      expv[12] = 32'h8e23523f;
      expv[13] = 32'h8e2f5a10;
      expv[14] = 32'h52215a20;
      expv[15] = 32'h3e1d221f;
      expv[16] = 32'h8e2d5639;
      expv[17] = 32'h22073200;
      expv[18] = 32'h56126e22;
      expv[19] = 32'h8e204232;
      expv[20] = 32'h263e6232;
      expv[21] = 32'h221a38b9;
      expv[22] = 32'h8e2f5612;
      expv[23] = 32'h6a115229;
      expv[24] = 32'h8e20223f;
      expv[25] = 32'h3e031a20;
      expv[26] = 32'h6e362e32;
      expv[27] = 32'h16022e20;
      expv[28] = 32'h8e2e0230;
      expv[29] = 32'h3e021a20;
      expv[30] = 32'h2a227e22;
      expv[31] = 32'h8e236210;
      expv[32] = 32'h8e206a30;
      expv[33] = 32'h8e207e1b;
      expv[34] = 32'h8e202a3b;
      expv[35] = 32'h660a6072;
      expv[36] = 32'h6e322e2b;
      expv[37] = 32'h2e231c6b;
      expv[38] = 32'h8e2e6219;
      expv[39] = 32'h8e2e7a39;
      expv[40] = 32'h26250e2f;
      expv[41] = 32'h8e2e0e3b;
      expv[42] = 32'h8e2c3e1d;
      expv[43] = 32'h8e2c1e1f;
      expv[44] = 32'h16335a3f;
      expv[45] = 32'h7e1e0630;
      expv[46] = 32'h8e2e4a12;
      expv[47] = 32'h1237423f;
      expv[48] = 32'h663a2412;
      expv[49] = 32'h8e2e3e30;
      expv[50] = 32'h0a325089;
      expv[51] = 32'h8e2e163d;
      expv[52] = 32'h22200a22;
      expv[53] = 32'h8e2e0a1b;
      expv[54] = 32'h8e237e30;
      expv[55] = 32'h32014a22;
      expv[56] = 32'h8e2c5e12;
      expv[57] = 32'h6e365232;
      expv[58] = 32'h8e2e1230;
      expv[59] = 32'h2e153210;
      expv[60] = 32'h8e203e19;
      expv[61] = 32'h5e2d6a20;
      expv[62] = 32'h12302e32;
      expv[63] = 32'h36202a22;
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
