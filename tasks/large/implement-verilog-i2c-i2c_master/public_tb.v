// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 44;
  localparam OW = 20;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_master dut (
    .clk(clk),
    .rst(in_vec[43:43]),
    .s_axis_cmd_address(in_vec[42:36]),
    .s_axis_cmd_start(in_vec[35:35]),
    .s_axis_cmd_read(in_vec[34:34]),
    .s_axis_cmd_write(in_vec[33:33]),
    .s_axis_cmd_write_multiple(in_vec[32:32]),
    .s_axis_cmd_stop(in_vec[31:31]),
    .s_axis_cmd_valid(in_vec[30:30]),
    .s_axis_data_tdata(in_vec[29:22]),
    .s_axis_data_tvalid(in_vec[21:21]),
    .s_axis_data_tlast(in_vec[20:20]),
    .m_axis_data_tready(in_vec[19:19]),
    .scl_i(in_vec[18:18]),
    .sda_i(in_vec[17:17]),
    .prescale(in_vec[16:1]),
    .stop_on_idle(in_vec[0:0]),
    .s_axis_cmd_ready(out_vec[19:19]),
    .s_axis_data_tready(out_vec[18:18]),
    .m_axis_data_tdata(out_vec[17:10]),
    .m_axis_data_tvalid(out_vec[9:9]),
    .m_axis_data_tlast(out_vec[8:8]),
    .scl_o(out_vec[7:7]),
    .scl_t(out_vec[6:6]),
    .sda_o(out_vec[5:5]),
    .sda_t(out_vec[4:4]),
    .busy(out_vec[3:3]),
    .bus_control(out_vec[2:2]),
    .bus_active(out_vec[1:1]),
    .missed_ack(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 44'h845549ce79c;
    stim[1] = 44'h9db5c08f163;
    stim[2] = 44'h57094ba0637;
    stim[3] = 44'h1d57a705743;
    stim[4] = 44'h4cf7fbfd71e;
    stim[5] = 44'h20debe590c3;
    stim[6] = 44'h279de35484a;
    stim[7] = 44'h516bd525e0c;
    stim[8] = 44'h3f1fc75e3fb;
    stim[9] = 44'h39e53152425;
    stim[10] = 44'h224ecc2eaac;
    stim[11] = 44'h57aa05fc0a9;
    stim[12] = 44'h1aa732be11c;
    stim[13] = 44'h17277703dae;
    stim[14] = 44'h45d6846e4fb;
    stim[15] = 44'h7284bfea931;
    stim[16] = 44'h57f087ac064;
    stim[17] = 44'h0999e982903;
    stim[18] = 44'h0b64af18c72;
    stim[19] = 44'h10cc054b2e5;
    stim[20] = 44'h21fe11609f3;
    stim[21] = 44'h4209e529c4d;
    stim[22] = 44'h79bb7172645;
    stim[23] = 44'h3dd1217434d;
    stim[24] = 44'h240eab11b03;
    stim[25] = 44'h0507f2c10b7;
    stim[26] = 44'h51e1c424c50;
    stim[27] = 44'h500c526c554;
    stim[28] = 44'h0add0045fb2;
    stim[29] = 44'h71fd2471d69;
    stim[30] = 44'h02b81a38815;
    stim[31] = 44'h301d063a743;
    stim[32] = 44'h40015e1e0a9;
    stim[33] = 44'h693efb62320;
    stim[34] = 44'h79d46ccb7f4;
    stim[35] = 44'h68025c5fe28;
    stim[36] = 44'h41d6a22c2b3;
    stim[37] = 44'h3819021e51c;
    stim[38] = 44'h1d770f580bb;
    stim[39] = 44'h192e6f36750;
    stim[40] = 44'h3be0494e020;
    stim[41] = 44'h558dd962835;
    stim[42] = 44'h1f51f1a595f;
    stim[43] = 44'h7a321fd6e09;
    stim[44] = 44'hea9faae8e34;
    stim[45] = 44'h7e925e28717;
    stim[46] = 44'h3ad5e909fca;
    stim[47] = 44'h3d45825e30c;
    stim[48] = 44'h5612d3ed4a6;
    stim[49] = 44'h27bfb662fd4;
    stim[50] = 44'h79103251703;
    stim[51] = 44'h37d6d90447f;
    stim[52] = 44'h3f8f61d243b;
    stim[53] = 44'h0c4f62073f3;
    stim[54] = 44'h7a8bc316807;
    stim[55] = 44'h0b881fc765b;
    stim[56] = 44'h40baf263802;
    stim[57] = 44'h257f477af6d;
    stim[58] = 44'h57b1a571fd7;
    stim[59] = 44'h531ce58b4cd;
    stim[60] = 44'h1f809d9ccf6;
    stim[61] = 44'h2c18bf495da;
    stim[62] = 44'h736feb9e681;
    stim[63] = 44'h787f014a212;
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
      expv[0] = 20'h000f0;
      expv[1] = 20'h000f0;
      expv[2] = 20'h000f0;
      expv[3] = 20'h800f0;
      expv[4] = 20'h800f0;
      expv[5] = 20'h800f0;
      expv[6] = 20'h800f0;
      expv[7] = 20'h000c2;
      expv[8] = 20'h000ca;
      expv[9] = 20'h000ca;
      expv[10] = 20'h000ca;
      expv[11] = 20'h000ca;
      expv[12] = 20'h000ca;
      expv[13] = 20'h000ca;
      expv[14] = 20'h000ca;
      expv[15] = 20'h000ca;
      expv[16] = 20'h000c8;
      expv[17] = 20'h000c8;
      expv[18] = 20'h000c8;
      expv[19] = 20'h000c8;
      expv[20] = 20'h000c8;
      expv[21] = 20'h000c8;
      expv[22] = 20'h000c8;
      expv[23] = 20'h000c8;
      expv[24] = 20'h000c8;
      expv[25] = 20'h000c8;
      expv[26] = 20'h000c8;
      expv[27] = 20'h000c8;
      expv[28] = 20'h000c8;
      expv[29] = 20'h000c8;
      expv[30] = 20'h000ca;
      expv[31] = 20'h000c8;
      expv[32] = 20'h000c8;
      expv[33] = 20'h000c8;
      expv[34] = 20'h000c8;
      expv[35] = 20'h000c8;
      expv[36] = 20'h000ca;
      expv[37] = 20'h000ca;
      expv[38] = 20'h000ca;
      expv[39] = 20'h000ca;
      expv[40] = 20'h000ca;
      expv[41] = 20'h000ca;
      expv[42] = 20'h000ca;
      expv[43] = 20'h000c8;
      expv[44] = 20'h000c8;
      expv[45] = 20'h000f0;
      expv[46] = 20'h800f0;
      expv[47] = 20'h800f0;
      expv[48] = 20'h000c0;
      expv[49] = 20'h000c8;
      expv[50] = 20'h000c8;
      expv[51] = 20'h000c8;
      expv[52] = 20'h000ca;
      expv[53] = 20'h000ca;
      expv[54] = 20'h000ca;
      expv[55] = 20'h000ca;
      expv[56] = 20'h000ca;
      expv[57] = 20'h000ca;
      expv[58] = 20'h000c8;
      expv[59] = 20'h000c8;
      expv[60] = 20'h000c8;
      expv[61] = 20'h000c8;
      expv[62] = 20'h000c8;
      expv[63] = 20'h000c8;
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
