// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 58;
  localparam OW = 45;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  i2c_master_axil dut (
    .clk(clk),
    .rst(in_vec[57:57]),
    .s_axil_awaddr(in_vec[56:53]),
    .s_axil_awprot(in_vec[52:50]),
    .s_axil_awvalid(in_vec[49:49]),
    .s_axil_wdata(in_vec[48:17]),
    .s_axil_wstrb(in_vec[16:13]),
    .s_axil_wvalid(in_vec[12:12]),
    .s_axil_bready(in_vec[11:11]),
    .s_axil_araddr(in_vec[10:7]),
    .s_axil_arprot(in_vec[6:4]),
    .s_axil_arvalid(in_vec[3:3]),
    .s_axil_rready(in_vec[2:2]),
    .i2c_scl_i(in_vec[1:1]),
    .i2c_sda_i(in_vec[0:0]),
    .s_axil_awready(out_vec[44:44]),
    .s_axil_wready(out_vec[43:43]),
    .s_axil_bresp(out_vec[42:41]),
    .s_axil_bvalid(out_vec[40:40]),
    .s_axil_arready(out_vec[39:39]),
    .s_axil_rdata(out_vec[38:7]),
    .s_axil_rresp(out_vec[6:5]),
    .s_axil_rvalid(out_vec[4:4]),
    .i2c_scl_o(out_vec[3:3]),
    .i2c_scl_t(out_vec[2:2]),
    .i2c_sda_o(out_vec[1:1]),
    .i2c_sda_t(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 58'h2f2fd9d2d84bd53;
    stim[1] = 58'h33bd811192f89b0;
    stim[2] = 58'h047869a69634bc1;
    stim[3] = 58'h0dada825780b95b;
    stim[4] = 58'h12aa71dc7d9fed8;
    stim[5] = 58'h1c2cd837c06415e;
    stim[6] = 58'h16336a4c217993a;
    stim[7] = 58'h0d0195f79824f9c;
    stim[8] = 58'h0c4b600b67bebbd;
    stim[9] = 58'h1fe49d24f9396e1;
    stim[10] = 58'h185384647cc447a;
    stim[11] = 58'h15629e87e20a436;
    stim[12] = 58'h0fe72cb14920b9b;
    stim[13] = 58'h08786e87597a12e;
    stim[14] = 58'h17b10d2b29ca3f7;
    stim[15] = 58'h193ba768f6a43ec;
    stim[16] = 58'h097bf0788dbd4a4;
    stim[17] = 58'h049b1b4bf643f9e;
    stim[18] = 58'h1756922296ccd27;
    stim[19] = 58'h0eb9731c8e36c00;
    stim[20] = 58'h09219b2444df975;
    stim[21] = 58'h0f56a2387d7a368;
    stim[22] = 58'h1d341f48212aca6;
    stim[23] = 58'h1768dc8ddef51a7;
    stim[24] = 58'h0ec5cba445b7548;
    stim[25] = 58'h1b1f93771105e3b;
    stim[26] = 58'h1b9996b678b561b;
    stim[27] = 58'h1800714f6a60931;
    stim[28] = 58'h1869593de84425e;
    stim[29] = 58'h1da820bfa0fc05d;
    stim[30] = 58'h0f908a0afe1a5ba;
    stim[31] = 58'h154db509843838b;
    stim[32] = 58'h1e6136e70b15034;
    stim[33] = 58'h163e491903f0d85;
    stim[34] = 58'h095dcf71431253c;
    stim[35] = 58'h0cd7113c33f64b5;
    stim[36] = 58'h1fd69c22c8f18fc;
    stim[37] = 58'h18bb0af91b73f0f;
    stim[38] = 58'h191e28ff2e71d9e;
    stim[39] = 58'h13ad70166b15588;
    stim[40] = 58'h05921e11bea56e2;
    stim[41] = 58'h0948a3101624719;
    stim[42] = 58'h09bce1b9d01247d;
    stim[43] = 58'h0d7111b400ab69c;
    stim[44] = 58'h0b56254e088a773;
    stim[45] = 58'h0d2a3ea0033e934;
    stim[46] = 58'h09fc9a85e50e860;
    stim[47] = 58'h0caf0f1bd2c068e;
    stim[48] = 58'h094294e4e6241b5;
    stim[49] = 58'h014c28e640866a7;
    stim[50] = 58'h01c8d31932a0dd7;
    stim[51] = 58'h0e854c6b255946e;
    stim[52] = 58'h114ee27848087ef;
    stim[53] = 58'h18714246b962d0f;
    stim[54] = 58'h1a461ffb41f792b;
    stim[55] = 58'h08166c514dad1df;
    stim[56] = 58'h04535e8bc6635dd;
    stim[57] = 58'h195b8bca2272ce8;
    stim[58] = 58'h18e2fc829f14344;
    stim[59] = 58'h0096f0aa634d24d;
    stim[60] = 58'h147a500eca48f5f;
    stim[61] = 58'h082e9c780965356;
    stim[62] = 58'h0593e622b6f825d;
    stim[63] = 58'h109878629faeeca;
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
      expv[0] = 45'h00000000000f;
      expv[1] = 45'h00000000000f;
      expv[2] = 45'h00000000000f;
      expv[3] = 45'h00000000000f;
      expv[4] = 45'h19800024801f;
      expv[5] = 45'h00000024801f;
      expv[6] = 45'h00000024800f;
      expv[7] = 45'h19800024801f;
      expv[8] = 45'h00000024800f;
      expv[9] = 45'h00800000201f;
      expv[10] = 45'h19000000201f;
      expv[11] = 45'h01000000201f;
      expv[12] = 45'h01000000200f;
      expv[13] = 45'h00800000201f;
      expv[14] = 45'h00000000200f;
      expv[15] = 45'h00000000200f;
      expv[16] = 45'h00800000201f;
      expv[17] = 45'h19000000200f;
      expv[18] = 45'h00800000009f;
      expv[19] = 45'h00000000008f;
      expv[20] = 45'h00000000008f;
      expv[21] = 45'h19000000008c;
      expv[22] = 45'h01800001131c;
      expv[23] = 45'h000000011300;
      expv[24] = 45'h190000011300;
      expv[25] = 45'h0180000xxxx0;
      expv[26] = 45'h0000000xxxx3;
      expv[27] = 45'h0000000xxxx3;
      expv[28] = 45'h0000000xxxxf;
      expv[29] = 45'h0000000xxxxf;
      expv[30] = 45'h00800024019f;
      expv[31] = 45'h00000024019f;
      expv[32] = 45'h00000024019f;
      expv[33] = 45'h190000240183;
      expv[34] = 45'h000000240183;
      expv[35] = 45'h0080000xxxx3;
      expv[36] = 45'h0000000xxxx0;
      expv[37] = 45'h008000240190;
      expv[38] = 45'h190000240180;
      expv[39] = 45'h0080000xxxx0;
      expv[40] = 45'h1900000xxxx0;
      expv[41] = 45'h0100000xxxx0;
      expv[42] = 45'h0100000xxxx0;
      expv[43] = 45'h0100000xxxx0;
      expv[44] = 45'h0180001c6d90;
      expv[45] = 45'h0100001c6d90;
      expv[46] = 45'h0000001c6d80;
      expv[47] = 45'h0000001c6d80;
      expv[48] = 45'h0080001c6d90;
      expv[49] = 45'h0000001c6d80;
      expv[50] = 45'h0000001c6d80;
      expv[51] = 45'h0000001c6d80;
      expv[52] = 45'h0080000xxxx0;
      expv[53] = 45'h0000000xxxx0;
      expv[54] = 45'h0080000xxxx0;
      expv[55] = 45'h0000000xxxx0;
      expv[56] = 45'h0000000xxxx0;
      expv[57] = 45'h0080000xxxx0;
      expv[58] = 45'h0000000xxxx0;
      expv[59] = 45'h0000000xxxx0;
      expv[60] = 45'h008000011310;
      expv[61] = 45'h000000011300;
      expv[62] = 45'h190000011300;
      expv[63] = 45'h018000001310;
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
