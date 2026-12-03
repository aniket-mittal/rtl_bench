// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 106;
  localparam OW = 145;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_load_store_unit dut (
    .clk_i(clk),
    .rst_ni(in_vec[105:105]),
    .data_gnt_i(in_vec[104:104]),
    .data_rvalid_i(in_vec[103:103]),
    .data_bus_err_i(in_vec[102:102]),
    .data_pmp_err_i(in_vec[101:101]),
    .data_rdata_i(in_vec[100:69]),
    .lsu_we_i(in_vec[68:68]),
    .lsu_type_i(in_vec[67:66]),
    .lsu_wdata_i(in_vec[65:34]),
    .lsu_sign_ext_i(in_vec[33:33]),
    .lsu_req_i(in_vec[32:32]),
    .adder_result_ex_i(in_vec[31:0]),
    .data_req_o(out_vec[144:144]),
    .data_addr_o(out_vec[143:112]),
    .data_we_o(out_vec[111:111]),
    .data_be_o(out_vec[110:107]),
    .data_wdata_o(out_vec[106:75]),
    .lsu_rdata_o(out_vec[74:43]),
    .lsu_rdata_valid_o(out_vec[42:42]),
    .addr_incr_req_o(out_vec[41:41]),
    .addr_last_o(out_vec[40:9]),
    .lsu_req_done_o(out_vec[8:8]),
    .lsu_resp_valid_o(out_vec[7:7]),
    .load_err_o(out_vec[6:6]),
    .load_resp_intg_err_o(out_vec[5:5]),
    .store_err_o(out_vec[4:4]),
    .store_resp_intg_err_o(out_vec[3:3]),
    .busy_o(out_vec[2:2]),
    .perf_load_o(out_vec[1:1]),
    .perf_store_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 106'h11c7ad7162c83ecd6b870976181;
    stim[1] = 106'h03f235b5f28b1d528653f052339;
    stim[2] = 106'h35675190b4c6d6cff0873d8bc5a;
    stim[3] = 106'h264e1bc2484ced1fc600af14d79;
    stim[4] = 106'h1d41b488fb25feddbed312c135c;
    stim[5] = 106'h262133322a1fe6bf01484b6f628;
    stim[6] = 106'h3bb7bb5c97670e9012f22a068e5;
    stim[7] = 106'h3e2967b666ee113f70ac3b87b3d;
    stim[8] = 106'h27b67d3cbb3df9c5c2ab60ad7f1;
    stim[9] = 106'h25ce9098149950fc8be8543c78b;
    stim[10] = 106'h3b3c9959de28f577b2aa8dd4231;
    stim[11] = 106'h222d6a4d21fee00efe415522a20;
    stim[12] = 106'h3922ad7c441941acc8c5b80af44;
    stim[13] = 106'h1b1c6b92b304220ec9cd9cfe6ca;
    stim[14] = 106'h33d5ce66b002fb25c97715a277c;
    stim[15] = 106'h371ca6ba9c5b6aad1361848e046;
    stim[16] = 106'h2f2bdc3e7c46b17d00f90f25af0;
    stim[17] = 106'h2ce61b9c837712bba6d460d639e;
    stim[18] = 106'h280014201b7a1488830b3223c67;
    stim[19] = 106'h3271c106f259efe6a3f297f0236;
    stim[20] = 106'h3d52cf07e3ecef7025581dbbaad;
    stim[21] = 106'h35c67c6ee1ce0ba467ffc85b069;
    stim[22] = 106'h32be7ffcfedd4e44200f46a5443;
    stim[23] = 106'h2964eda804733f247fae3570d0b;
    stim[24] = 106'h3c9f63ab4e0e11ac51a07c7267a;
    stim[25] = 106'h25203f83d019dba98367f712b66;
    stim[26] = 106'h364f7b09f35399bfaa05392f384;
    stim[27] = 106'h39be72052b6b17edd8803b79d29;
    stim[28] = 106'h20734b61c6b39a4abb6b6dae73a;
    stim[29] = 106'h3891ff3cf7501159a87da700571;
    stim[30] = 106'h31f9fea8910f6c61ab58e5613cb;
    stim[31] = 106'h04ad0d5006f093537b45f4b5bfa;
    stim[32] = 106'h37205646d87a4cfe2461735dfe3;
    stim[33] = 106'h2684fe72efa06e6389d63619aef;
    stim[34] = 106'h3d9593abb91736f2dd90f6864ba;
    stim[35] = 106'h395ad7606e40c89ae781763ada8;
    stim[36] = 106'h31a8b192cc3dcdead81cac6271d;
    stim[37] = 106'h3187ef0811e6795ffde9912067c;
    stim[38] = 106'h2e7733215f07c7eccc82f6f3b4e;
    stim[39] = 106'h361e593e04f4b7d693df7494dc3;
    stim[40] = 106'h2a1f8d0039f73c029c984a26006;
    stim[41] = 106'h2358ea235b251ef31423d9f565a;
    stim[42] = 106'h202b9d68acf8d66e7d70552e7eb;
    stim[43] = 106'h2f501730c38886a31002750cc49;
    stim[44] = 106'h257be8b7a5486b34ce71bc8c99c;
    stim[45] = 106'h2ac194819920176141e94dbdaba;
    stim[46] = 106'h2cd7e87a103ac1cf4cec84df2ae;
    stim[47] = 106'h3dd4694fcf97f35acf3be6f624b;
    stim[48] = 106'h2e19edea99850073e70138358c3;
    stim[49] = 106'h26926ddd19a7b362dc5956e0d69;
    stim[50] = 106'h261e25db27f1334b3a9b02ab4d6;
    stim[51] = 106'h3e60d0a417cfd2d5949a371b3b5;
    stim[52] = 106'h2b0900f92451f42c7dca5392457;
    stim[53] = 106'h333f883079fbc3f1e9a226c133d;
    stim[54] = 106'h28e35815e9e641238b739849a33;
    stim[55] = 106'h399a98156bf044f975385b15c44;
    stim[56] = 106'h30c2d478d58ddc894cf82c40a29;
    stim[57] = 106'h2b3dc803b9d51add812b2b8086f;
    stim[58] = 106'h2b6b6181efb7f4b2700d97e65bb;
    stim[59] = 106'h222d3985b1c8f98af2dd6154d3d;
    stim[60] = 106'h2fab6c57007c903f43bf670319b;
    stim[61] = 106'h3cd4a3bbf837b047b3cdeb49df0;
    stim[62] = 106'h24a6c03adff1cd0fe3af1cfb171;
    stim[63] = 106'h2e5aff3bced8a05593dd8917ff5;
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
      expv[0] = 145'h07097618017d9ad71071eb5c5880000000000;
      expv[1] = 145'h13f05233813aa50c967c8d6d7c80000000002;
      expv[2] = 145'h073d8bc5821fe10dadd9d4642d00000000000;
      expv[3] = 145'h00af14d7835a3f8c199386f09200000000000;
      expv[4] = 145'h1312c135cfcbfdbb7dd06d223e800000001c1;
      expv[5] = 145'h084b6f6287bfcd7e02884ccc8a80000000000;
      expv[6] = 145'h122a068e4b1d2025ce6deed725c0000000181;
      expv[7] = 145'h0c3b87b3c1227ee15c7fffd9ed84540d1ca90;
      expv[8] = 145'h0b60ad7f0f738b857b80001f4f04540d1ca00;
      expv[9] = 145'h08543c788417b2a1f90000242604540d1ca00;
      expv[10] = 145'h0a8dd423076aef65518000265604540d1ca80;
      expv[11] = 145'h015522a208fdc01dfcffffda9304540d1ca00;
      expv[12] = 145'h05b80af447b283599180002b5f04540d1ca80;
      expv[13] = 145'h0d9cfe6c8e1d938844471ae4acc0000000080;
      expv[14] = 145'h1715a277c785f64b92f57399ac00000000102;
      expv[15] = 145'h01848e04465a26b6d54729aea70e2b44ef8c0;
      expv[16] = 145'h190f25af018d62fa01caf70f9f0e2b44ef8c2;
      expv[17] = 145'h1460d639ce774dee253986e7208e2b44ef904;
      expv[18] = 145'h0b3223c64c067429110000000508c1ac73c90;
      expv[19] = 145'h1297f023464d47b3df80001c7008c1ac73d02;
      expv[20] = 145'h181dbbaac95ee04ad9ffffd4b3852fe046dc1;
      expv[21] = 145'h1fc85b06891748cf9c0000001b903b7755b01;
      expv[22] = 145'h0f46a54404403a9c887fffffff1f90b60d200;
      expv[23] = 145'h0e3570d0847f667e48ffffffea1f90b60d280;
      expv[24] = 145'h007c72678658a31c237fffffea9f90b60d290;
      expv[25] = 145'h07f712b6465306b3b77fffffe09f90b60d200;
      expv[26] = 145'h05392f3849a7337f547fffffc21f90b60d200;
      expv[27] = 145'h003b79d28b2fdbb156000000011f90b60d280;
      expv[28] = 145'h0b6dae73821576e734ffffffd81f90b60d200;
      expv[29] = 145'h1da700570b22b350a07fffffcf1f90b60d381;
      expv[30] = 145'h18e5613c8c569ed8c37fffffaa1b4e00ae201;
      expv[31] = 145'h05f4b5bf8226f6e126ab43540180000000000;
      expv[32] = 145'h01735dfe0448f499fc481591b600000000000;
      expv[33] = 145'h163619aecc13c0dcc7213f9cbb80000000001;
      expv[34] = 145'h10f6864b8e65bb2e6de564eaee00000000104;
      expv[35] = 145'h01763ada81819135cf581b800001ed0c97490;
      expv[36] = 145'h1cac6271c71bd5b07be4b3000001ed0c97402;
      expv[37] = 145'h19912067c8ccf2bffb840000003958c4e3a04;
      expv[38] = 145'h02f6f3b4ce59990f8fd78000003958c4e3b04;
      expv[39] = 145'h1f7494dc0427e96fad011dccc81958c4e3bc2;
      expv[40] = 145'h184a26004a05396e78000000079ee929b86c1;
      expv[41] = 145'h13d9f5658e66284a3d800000561ee929b8704;
      expv[42] = 145'h10552e7e847af1acdcda2b1dcc87b3eacb492;
      expv[43] = 145'h12750cc4890d4620114c309dcc87b3eacb404;
      expv[44] = 145'h11bc8c99c990d6699cade91dcc87b3eacb404;
      expv[45] = 145'h194dbdab8e4283c02ea0661dcc87b3eacb404;
      expv[46] = 145'h1c84df2ac61e99f5839e841dcc87b3eacb404;
      expv[47] = 145'h1be6f6248c1e2fe6b5d3f39dcc87b3eacb504;
      expv[48] = 145'h0138358c0c4e0a00e78000000617cdec49690;
      expv[49] = 145'h1956e0d68966c5b8cf0000002497cdec49601;
      expv[50] = 145'h1b02ab4d4a167562668000000797cdec49704;
      expv[51] = 145'h1a371b3b4925ab291f800000341605569ad91;
      expv[52] = 145'h0a539245447ba3e8588000003e146e3676a90;
      expv[53] = 145'h0226c133c907e3d3778000000c146e3676a00;
      expv[54] = 145'h139849a30c16cc824700000005146e3676a81;
      expv[55] = 145'h185b15c448e089f2ea00000005146e3676b04;
      expv[56] = 145'h182c40a2893912999b8000003510b62b88901;
      expv[57] = 145'h0b2b8086cc022a35bb0000000090588145280;
      expv[58] = 145'h0d97e65b8c606fe964ffffffe010588145280;
      expv[59] = 145'h1d6154d3c97315e591ffffffe110588145201;
      expv[60] = 145'h1f670319840779207e8000001590588145304;
      expv[61] = 145'h0deb49df07ef608f67fffffe1d9ece06336c0;
      expv[62] = 145'h0f1cfb17091a1fc7638000379d9ece0633600;
      expv[63] = 145'h1d8917ff4140ab27b17ffff39d9ece06336c2;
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
