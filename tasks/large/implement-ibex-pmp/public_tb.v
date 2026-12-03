// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 278;
  localparam OW = 3;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_pmp dut (
    .csr_pmp_cfg_i(in_vec[277:254]),
    .csr_pmp_addr_i(in_vec[253:118]),
    .csr_pmp_mseccfg_i(in_vec[117:115]),
    .debug_mode_i(in_vec[114:114]),
    .priv_mode_i(in_vec[113:108]),
    .pmp_req_addr_i(in_vec[107:6]),
    .pmp_req_type_i(in_vec[5:0]),
    .pmp_req_err_o(out_vec[2:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 278'h0d479fec04d2a867c3e36bb1a0fb4df292ee168bde4bfe0a0a9b52c92cbfe974e6177a;
    stim[1] = 278'h22446ae0f84173540139c431eafccd03bd40c085df1d235a0bfe2d7bd594c9bc63a2ce;
    stim[2] = 278'h2e667251e74dd2a3d86578c96872d7214631ccb5410a613d42029d9f61745b17f0fd60;
    stim[3] = 278'h18af4739111435ab79e9433493a29fd4f76c00ea198353471a75660c1bfd60b7f09c71;
    stim[4] = 278'h0c06cc9310f4795c70bdac31173632b1ef57725a6a1b7943692b1cbbf8454999f6f399;
    stim[5] = 278'h2162dd184cc9325603308d4fa6bdb630d492c00213c4f84d3eeb89fed5f74e22ba4135;
    stim[6] = 278'h2131b913e19e330bec3f48d2565a8facb53fc72fb04985973376d596a7f67c7e92c383;
    stim[7] = 278'h1ec64db01c8268863377c6e42943fb1547a041f92a8f140b6d25404f5eb6acdb0ce8ad;
    stim[8] = 278'h3e159eb80a49a34e8069578807764ad12b7f3f09d462c87cdc386c00648fae75532656;
    stim[9] = 278'h02fb3d439810eca6d2d87e3409fbe6e0513ce8e201516ef3778a59b0170126cb4c8d5a;
    stim[10] = 278'h0bf08e8d95ad64dcaa00f2cf6b4653c70ee8c1876a9caa6e340d51ff0d0c44c2abb65c;
    stim[11] = 278'h2c981d467ccb6b87331e8e9b4f2ad4f6d9aa237c9d46d7c89319e12f36867a3b064ce9;
    stim[12] = 278'h373fb15e450f95842531889386436acfe9735f8f603bbc73057814330d1339991cbe80;
    stim[13] = 278'h138df8485eb44c429c20645a7513cd81372a6d93c951128b30353acac2114f202bc1c3;
    stim[14] = 278'h1849ef408d97823e472e50447bf57eb55dfd9c3e0efea06a5b9ad41e4ee78252ac42dd;
    stim[15] = 278'h1d3b97a30ec2e8013f30c291fb4aa945d3e67a7d437554151562cbe52ffadce526b17b;
    stim[16] = 278'h144be8ef2276751b793a4014fb4b7d0884783c5b8d5ade6fabe1cfe2692a36d35fc0d2;
    stim[17] = 278'h003d7484d911cce117b30515234d7ddc3992ddd6c9efdda2d9dc084e84e4b8e3b4bb11;
    stim[18] = 278'h3cc5358d8dfc44dc18dd35d899ef33366b74b24b03a0d1941fa04801ffc61ddd080513;
    stim[19] = 278'h04ebefafb879c8103344350086f7ebb3520e504c5a9ca638383c8c9a1ebb6eaeadcaa3;
    stim[20] = 278'h307ce7ed1730ca6721befc05e4a0f9636c8ad55b0b9f20c1a58402feb251944dddcd94;
    stim[21] = 278'h33bca1aa10627547bc40b61bf2d223a688ece4091e11c27ed0469ef01d8f3e3d6df8b3;
    stim[22] = 278'h1fbfa62b9b38d218c4af2d0e8adc8e624bbf5b7ecb27fe010d18f5ff959e24ae6e3e42;
    stim[23] = 278'h1f1db0ba79da31b111e6fff34ae54000b65574469706c873f135126a792b3f923c9b7e;
    stim[24] = 278'h373714a084eed759b24d140ba8edb19d517d553c37d84d13f92388b6c9c44562e95e27;
    stim[25] = 278'h1fa1870c37abc24aa870f07c403a85dfe96b4638a8369c30c497b745e579c880108333;
    stim[26] = 278'h3e2eafb24084726b724e90069c8b3b004aa3b856dedfd7083522a0ec1fce65e5b80482;
    stim[27] = 278'h21698c9c28e674bc25fa52b5acbc6fabcfce19cf1098933f765952f28426475fa1e0bc;
    stim[28] = 278'h2675612e88f0a2f30f884c65cb4e0656645c6f20a7e8ff235c4d3e4a21d97bf01c6488;
    stim[29] = 278'h0196355c51527d11ebb57fb9fb9b02d82a41892c9ae7b568443e287b79016c7a93bba2;
    stim[30] = 278'h0ba95a33dd0cd2fc26b01949de76f790596961e041c131d2bc42ef70aacb5dd0730df5;
    stim[31] = 278'h168661213f1dd12c2a666f1cb7770e7629c2a6f42a19e7e19e55540bd0bd9fccd3d618;
    stim[32] = 278'h104deb3c3b664aae4bb81ec6f9a9f0c5885bbfed1cb1f6997ed2f0c8cf4e5f52b99239;
    stim[33] = 278'h065d8fc689eb571d3454af4939e0ad510f78d9cffd8c9d433b405b17a1cc1398f91ac8;
    stim[34] = 278'h372ddfc57e335f2dd5a0b41022929e7b77e9d4ccbcd1ec513ca3608a5a00627183a3c2;
    stim[35] = 278'h2813f534d1bd5a3a98283053e255ba13a9ddc2eb0fe3c0e38e4e97c72ee8e80a524fd1;
    stim[36] = 278'h34e2f858a4d831f4821f7ceb95dda4b29f00e123fdc662cf2b1c0e8b03ffd1845e49ed;
    stim[37] = 278'h256bd86408d91a1db91f4a0309569e3ef7bfaefffeff025a54ac73e860764d381be3db;
    stim[38] = 278'h1cb133d3f98c43a70ac4ccbeb9cfe26b3a42da9433d8b2697228c095de836d93cdc3db;
    stim[39] = 278'h00bef1cac62b7427cbfedb05d54fbf18a7f57eab240f3e1006aa43b5406cf7c92d1e0c;
    stim[40] = 278'h195ced8afcfd6507ddce72c82ced1da5d292e02198e4472e237b089494d52150cad9c1;
    stim[41] = 278'h1ffe934c71a5f4a4abb729fc0e9ff8db31b3d692cc00890df81939abe1748d4501fd6c;
    stim[42] = 278'h3a3496867d7bbc1b9b486ac67f36083298f532bdcd741b8b97d2a6dcf2773ea5f312f1;
    stim[43] = 278'h3ed78e0188c1f9697eedc984ef3fd4dae57ec2ab7fdb642c1271969054a73f8129ce35;
    stim[44] = 278'h0b36f0c62da3853e89c6bbf31c69ac8c2187bf931aa760a07391c07f2cff6e1066242b;
    stim[45] = 278'h1bf04139d9753c4f0ba9e0aff3f4eed2faa487c4ebb1b321f2159e7befdb93cc129d35;
    stim[46] = 278'h0675b83b973f1c93e6f22c134b1c085fbc7ab00d780b166aeb0c266efaf49c3a59eb16;
    stim[47] = 278'h1a0759dba8ec2dbb0e111041a135b2a2afa969e201056b4ca8fbe7a2c3366e8e8ea6e7;
    stim[48] = 278'h087bb022d261bf11f7e389bb2dd2c75d7c0d0e0eac76c3c2cae036672b5e6d8a2784b1;
    stim[49] = 278'h2eba67abf2ae4625e9555496cfc2d6eb3b612f6a7fc9c6e4a093f77ba7697bc9badab5;
    stim[50] = 278'h37fe94c9b1195b3cec85cd8f21f8b14fb103f0ee9f4dc3d53a8cbaec6020fa84b5427a;
    stim[51] = 278'h3d3fbe6ef9da9ba37ac399cbabd10b761f6e63dd5658777fad5c2f636d123761dbbf16;
    stim[52] = 278'h35d6ccf31cb7e9efa8ed642f2648ba11c3c1bfd4858b7d8aa7e310384dbf1856293c32;
    stim[53] = 278'h28fc5bfae5ae04381e57d76d1ecae26701e51627aeee81d52e2c95159043d3de69ecc5;
    stim[54] = 278'h1e8542b1d9a86155fc62683f814c14a2343bb82d55c4c0fd1f876a1159b4415edfe93b;
    stim[55] = 278'h08866428a75becfbf1dd25639a6a2d3d4c18ef522042d91e139da81b97cd8f850b877d;
    stim[56] = 278'h1f4e9bac1eed8f69c87350873055e26030dc9abb77b2fefb201b788986ba28cb0a94ea;
    stim[57] = 278'h2f38624e2493c7d8b1725399d991c5579c88d6bf542e1b470ed45a80f36bcab7bfe5d4;
    stim[58] = 278'h13e2106a688c1cca1029ba2cb6d131c5fa78f92deedbb0054eeccfd939e1d79d6e1ce3;
    stim[59] = 278'h392e6f91518b6e4620b1c1174c92a142da6451c6effc6f8572b6172a0f9f86506bcff2;
    stim[60] = 278'h0161d3d046166724ac5e2ff0eb4c8faab2f3d8fad314d979608f3a78d5156e9955aa2c;
    stim[61] = 278'h225e75473692b9a60b3e112671db266a4a5e681ee039e585368eb55bf9720557100c67;
    stim[62] = 278'h28c05312235255bd1dfd20fa5e141571c29559954b02d86991332f7246615f0398fb8e;
    stim[63] = 278'h16505857a3074b296f894606008b9431bbed2f41ad1e56fc5f07836f755f83f511f598;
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
      expv[0] = 3'h7;
      expv[1] = 3'h7;
      expv[2] = 3'h7;
      expv[3] = 3'h7;
      expv[4] = 3'h7;
      expv[5] = 3'h7;
      expv[6] = 3'h1;
      expv[7] = 3'h7;
      expv[8] = 3'h7;
      expv[9] = 3'h7;
      expv[10] = 3'h7;
      expv[11] = 3'h7;
      expv[12] = 3'h6;
      expv[13] = 3'h7;
      expv[14] = 3'h4;
      expv[15] = 3'h2;
      expv[16] = 3'h7;
      expv[17] = 3'h7;
      expv[18] = 3'h3;
      expv[19] = 3'h7;
      expv[20] = 3'h3;
      expv[21] = 3'h7;
      expv[22] = 3'h7;
      expv[23] = 3'h7;
      expv[24] = 3'h3;
      expv[25] = 3'h6;
      expv[26] = 3'h7;
      expv[27] = 3'h7;
      expv[28] = 3'h1;
      expv[29] = 3'h7;
      expv[30] = 3'h4;
      expv[31] = 3'h7;
      expv[32] = 3'h7;
      expv[33] = 3'h7;
      expv[34] = 3'h6;
      expv[35] = 3'h7;
      expv[36] = 3'h3;
      expv[37] = 3'h7;
      expv[38] = 3'h7;
      expv[39] = 3'h7;
      expv[40] = 3'h7;
      expv[41] = 3'h3;
      expv[42] = 3'h5;
      expv[43] = 3'h7;
      expv[44] = 3'h1;
      expv[45] = 3'h2;
      expv[46] = 3'h7;
      expv[47] = 3'h7;
      expv[48] = 3'h7;
      expv[49] = 3'h7;
      expv[50] = 3'h7;
      expv[51] = 3'h7;
      expv[52] = 3'h7;
      expv[53] = 3'h7;
      expv[54] = 3'h7;
      expv[55] = 3'h7;
      expv[56] = 3'h7;
      expv[57] = 3'h5;
      expv[58] = 3'h7;
      expv[59] = 3'h2;
      expv[60] = 3'h2;
      expv[61] = 3'h6;
      expv[62] = 3'h7;
      expv[63] = 3'h7;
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
