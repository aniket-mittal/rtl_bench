// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 112;
  localparam OW = 111;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_obi_interface dut (
    .clk(clk),
    .rst_n(in_vec[111:111]),
    .trans_valid_i(in_vec[110:110]),
    .trans_addr_i(in_vec[109:78]),
    .trans_we_i(in_vec[77:77]),
    .trans_be_i(in_vec[76:73]),
    .trans_wdata_i(in_vec[72:41]),
    .trans_atop_i(in_vec[40:35]),
    .obi_gnt_i(in_vec[34:34]),
    .obi_rdata_i(in_vec[33:2]),
    .obi_rvalid_i(in_vec[1:1]),
    .obi_err_i(in_vec[0:0]),
    .trans_ready_o(out_vec[110:110]),
    .resp_valid_o(out_vec[109:109]),
    .resp_rdata_o(out_vec[108:77]),
    .resp_err_o(out_vec[76:76]),
    .obi_req_o(out_vec[75:75]),
    .obi_addr_o(out_vec[74:43]),
    .obi_we_o(out_vec[42:42]),
    .obi_be_o(out_vec[41:38]),
    .obi_wdata_o(out_vec[37:6]),
    .obi_atop_o(out_vec[5:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 112'h499f093a55cfe78495d06578f8cb;
    stim[1] = 112'h4de1e5646e0b0900958bd9522b12;
    stim[2] = 112'h9e7d26395389ae5447ebdd01b474;
    stim[3] = 112'h474d0d18459b54244e1c3d6075ea;
    stim[4] = 112'hae00da87c252961c9730f67813cc;
    stim[5] = 112'h8348237b96051ddeb59607ca4fd2;
    stim[6] = 112'h916caf4f44720717f3705add599a;
    stim[7] = 112'hdb2d3399ddace295dd0a6c643827;
    stim[8] = 112'ha44798de55d4a9b0c8f3349b317f;
    stim[9] = 112'hce396d32610e8215810ad6291a56;
    stim[10] = 112'h964d255562f9a2ae113af3137950;
    stim[11] = 112'he76d643d3ad9eb58d961497fc722;
    stim[12] = 112'h3d3a1bec76be6dcb953d61f5f6f7;
    stim[13] = 112'hcdc03e4820a9bfb12d2a6f9633ee;
    stim[14] = 112'hcae043a3353322c3788e9167c365;
    stim[15] = 112'h89cfac0863ae3d4c57863e1f249b;
    stim[16] = 112'hda4cd4e2b73f045256b76c21abb5;
    stim[17] = 112'hf72f96759dce866d2c572bd57400;
    stim[18] = 112'ha3a72119d4a32fd95f1dff4192b9;
    stim[19] = 112'hcedf2d421c3f8d6a11d0aaa6d18c;
    stim[20] = 112'hc2968fc1b298df2da5ece3180e3e;
    stim[21] = 112'h8ec7dca7d391ff953f4726b330c3;
    stim[22] = 112'h974a65ef28c46e43f7c7775e624e;
    stim[23] = 112'hb808e663cc50930177d3ae38bca5;
    stim[24] = 112'he794386eae954485a7ce9ead2b3a;
    stim[25] = 112'hd6704ed7e95ea62d53806127ecec;
    stim[26] = 112'haaca8f599f8763b8e353096bf48a;
    stim[27] = 112'hea70b5ffcb379dab8fad43426122;
    stim[28] = 112'he29606188f61550d883ebb93a644;
    stim[29] = 112'hd63fd1868f8d3e3e97cbbec408ea;
    stim[30] = 112'he337e56843b18cebf0154dabd4c8;
    stim[31] = 112'hb8f6f952c7d40c727f63f65bd042;
    stim[32] = 112'h9b71c376fc221ee406fbd40630d3;
    stim[33] = 112'hcf97354f09be3301f9fe245e62ed;
    stim[34] = 112'hb5b3225068045059a0530601a699;
    stim[35] = 112'hc840f81b007e3646a326f4377b73;
    stim[36] = 112'hfce2d094d0b2a9ae4e88355a10f1;
    stim[37] = 112'hde76e4903d9d13df05438a452081;
    stim[38] = 112'h94c729c4f103fbdc190eb15dc323;
    stim[39] = 112'h838aa8ee460c85dfd548ad024de3;
    stim[40] = 112'h99bb973d61193e9ee18b85b3eef6;
    stim[41] = 112'hbe66ad6d4906a446f1b329fd46b5;
    stim[42] = 112'hd98bb269278ea69b55da22414de5;
    stim[43] = 112'h92ef8b19015f8e0c6a4bf76bd781;
    stim[44] = 112'haa6bdccb7e3b4908d04bf496cad3;
    stim[45] = 112'he32ae21abcc36aa8dfb82707df1a;
    stim[46] = 112'hbd3ced4925bc2984094c842b13cf;
    stim[47] = 112'hd8a59fb96123f00bc22757290c8a;
    stim[48] = 112'hef637f6670fbe0da43c819a934f9;
    stim[49] = 112'h9b4c8a26cfbf0477136993b97d3b;
    stim[50] = 112'hdf9ea23c96cbbe2a8b6b136d64ad;
    stim[51] = 112'hdb4daea66900c23c1589ec7249cf;
    stim[52] = 112'hf57e7d2be02fed57b31fe60f1ed8;
    stim[53] = 112'h94749a2d1bcc62772e776c781d73;
    stim[54] = 112'he0979cfca5778cf7d76225d461ed;
    stim[55] = 112'h8538dfe2f57d9853d9e1292381fb;
    stim[56] = 112'h850bd0dc58a77c528e5d707fe096;
    stim[57] = 112'hbeacfd74f301df4cece95ed99a43;
    stim[58] = 112'h8bcf599364b9c5867a3a09bc7db2;
    stim[59] = 112'hdc9b25cbf86ea9eb89bbf40c8862;
    stim[60] = 112'h9953cc805239428307f5f0f222a4;
    stim[61] = 112'he8a5cf5acf1ce6ea6260ab8fbd56;
    stim[62] = 112'hb9c97024a3dd91b2cf0a689bd2b6;
    stim[63] = 112'h983d9ed0fa1f6779514ecbf8e471;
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
      expv[0] = 111'h632bc7c65933e1274ab9fcf092ba;
      expv[1] = 111'h7eca915889bc3cac8dc1612012b1;
      expv[2] = 111'h5ee80da3a3cfa4c72a7135ca88fd;
      expv[3] = 111'h61eb03af48e9a1a308b36a8489c3;
      expv[4] = 111'h47b3c09e65c01b50f84a52c392e6;
      expv[5] = 111'h703e527e8069046f72c0a3bbd6b2;
      expv[6] = 111'h62d6eaccc22d95e9e88e40e2fe6e;
      expv[7] = 111'h736321c13b65a6733bb59c52bba1;
      expv[8] = 111'h39a4d98bfb65a6733bb59c52bba1;
      expv[9] = 111'h36b148d2ab65a6733bb59c52bba1;
      expv[10] = 111'h17989bca8b65a6733bb59c52bba1;
      expv[11] = 111'h2a4bfe390b65a6733bb59c52bba1;
      expv[12] = 111'h6b0fafb7b7a7437d8ed7cdb972a7;
      expv[13] = 111'h737cb19f69b807c9041537f625a5;
      expv[14] = 111'h148b3e1b39b807c9041537f625a5;
      expv[15] = 111'h71f0f924d139f5810c75c7a98af0;
      expv[16] = 111'h5b610d5dbb499a9c56e7e08a4ad6;
      expv[17] = 111'h595eaba00ee5f2ceb3b9d0cda58a;
      expv[18] = 111'h4ffa0c95d474e4233a9465fb2be3;
      expv[19] = 111'h4555368c69dbe5a84387f1ad423a;
      expv[20] = 111'h2718c071e9dbe5a84387f1ad423a;
      expv[21] = 111'h7935998611d8fb94fa723ff2a7e8;
      expv[22] = 111'h7bbaf31262e94cbde5188dc87ef8;
      expv[23] = 111'h5d71c5e537011ccc798a12602efa;
      expv[24] = 111'h74f56959ccf2870dd5d2a890b4f9;
      expv[25] = 111'h43093f676ace09dafd2bd4c5aa70;
      expv[26] = 111'h384b5fa44ace09dafd2bd4c5aa70;
      expv[27] = 111'h2a1a13090ace09dafd2bd4c5aa70;
      expv[28] = 111'h55dc9d322c52c0c311ec2aa1b107;
      expv[29] = 111'h7df620474ac7fa30d1f1a7c7d2f9;
      expv[30] = 111'h0a6d5ea64ac7fa30d1f1a7c7d2f9;
      expv[31] = 111'h7fb2de82071edf2a58fa818e4fec;
      expv[32] = 111'h7ea03186936e386edf8443dc80df;
      expv[33] = 111'h5122f31779f2e6a9e137c6603f3f;
      expv[34] = 111'h58300d34d6b6644a0d008a0b340a;
      expv[35] = 111'h77a1bbdb99081f03600fc6c8d464;
      expv[36] = 111'h41aad0879f9c5a129a165535c9d1;
      expv[37] = 111'h1c5229041f9c5a129a165535c9d1;
      expv[38] = 111'h358aee191f9c5a129a165535c9d1;
      expv[39] = 111'h6568126f1071551dc8c190bbfaa9;
      expv[40] = 111'h7c2d9f77a33772e7ac2327d3dc31;
      expv[41] = 111'h594fea35b7ccd5ada920d488de36;
      expv[42] = 111'h51120a6f3b31764d24f1d4d36abb;
      expv[43] = 111'h1fbb5ebc1b31764d24f1d4d36abb;
      expv[44] = 111'h3fa4b6569b31764d24f1d4d36abb;
      expv[45] = 111'h21383ef8cb31764d24f1d4d36abb;
      expv[46] = 111'h2421589e7b31764d24f1d4d36abb;
      expv[47] = 111'h7ab948644b14b3f72c247e017844;
      expv[48] = 111'h40cd49a7ddec6fecce1f7c1b4879;
      expv[49] = 111'h2c9dcbe9ddec6fecce1f7c1b4879;
      expv[50] = 111'h189b6b257dec6fecce1f7c1b4879;
      expv[51] = 111'h2f63924e7dec6fecce1f7c1b4879;
      expv[52] = 111'h1f3078f6cdec6fecce1f7c1b4879;
      expv[53] = 111'h7b63c0eb928e9345a3798c4ee5ce;
      expv[54] = 111'h512ea30f7c12f39f94aef19efaec;
      expv[55] = 111'h29491c0fdc12f39f94aef19efaec;
      expv[56] = 111'h2b83ff04ac12f39f94aef19efaec;
      expv[57] = 111'h6af6ccd217d59fae9e603be99d9d;
      expv[58] = 111'h704de3ed8179eb326c9738b0cf47;
      expv[59] = 111'h7fa064430b9364b97f0dd53d7137;
      expv[60] = 111'h0f8791152b9364b97f0dd53d7137;
      expv[61] = 111'h655c7deaad14b9eb59e39cdd4c4c;
      expv[62] = 111'h3344de95ad14b9eb59e39cdd4c4c;
      expv[63] = 111'h165fc7239d14b9eb59e39cdd4c4c;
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
