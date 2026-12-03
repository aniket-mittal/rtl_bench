// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 279;
  localparam OW = 168;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  ibex_ex_block dut (
    .clk_i(clk),
    .rst_ni(in_vec[278:278]),
    .alu_operator_i(in_vec[277:271]),
    .alu_operand_a_i(in_vec[270:239]),
    .alu_operand_b_i(in_vec[238:207]),
    .alu_instr_first_cycle_i(in_vec[206:206]),
    .bt_a_operand_i(in_vec[205:174]),
    .bt_b_operand_i(in_vec[173:142]),
    .multdiv_operator_i(in_vec[141:140]),
    .mult_en_i(in_vec[139:139]),
    .div_en_i(in_vec[138:138]),
    .mult_sel_i(in_vec[137:137]),
    .div_sel_i(in_vec[136:136]),
    .multdiv_signed_mode_i(in_vec[135:134]),
    .multdiv_operand_a_i(in_vec[133:102]),
    .multdiv_operand_b_i(in_vec[101:70]),
    .multdiv_ready_id_i(in_vec[69:69]),
    .data_ind_timing_i(in_vec[68:68]),
    .imd_val_q_i(in_vec[67:0]),
    .imd_val_we_o(out_vec[167:166]),
    .imd_val_d_o(out_vec[165:98]),
    .alu_adder_result_ex_o(out_vec[97:66]),
    .result_ex_o(out_vec[65:34]),
    .branch_target_o(out_vec[33:2]),
    .branch_decision_o(out_vec[1:1]),
    .ex_valid_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 279'h1306d2a556bd43071339827fb7255b16b81a6910a03c1b075494249864b6c6d8234948;
    stim[1] = 279'h01f3b47c7fc941f053ad55584d8f9d61340a84ab18b3777d59f11410c6f488a67968b6;
    stim[2] = 279'h657f27a0c3d72ba2ab14c5aff5ca10329e3b1156a78e9c9c0e2ff3b02941f30f2dd7f7;
    stim[3] = 279'h41ec6e204281a799e1546136baf4dd8e786f1c9db81c946620e0234092239dbcb005e6;
    stim[4] = 279'h4a409da8263bc1341cd6af57806da654587119e2069bc288be64577f46d6001760114b;
    stim[5] = 279'h76cbf40b2a1f0bd4e94570b5eea1f047a2ee6e546357a5a0b7ebaf3df36d8c38d14028;
    stim[6] = 279'h67f71ba2f58cb7a64f7a6bea126501971a8e5f526335c0eba35283b715c2f099cc0470;
    stim[7] = 279'h7f3170a59f27a8caa6e069be6d4ea43e571115521564efb265f6a63ad301228e95df66;
    stim[8] = 279'h50352b33c1cdb3f7f07f024824cb09bfc6801dca452a1724b4ae2b74f5ffc637fc6bd3;
    stim[9] = 279'h56360f509de7310d6c3a1fa5e56ec151983d8dbac5ccb345d0d3154f8accd18cfe5915;
    stim[10] = 279'h6a1a330b0cc9a9f8bbd993c95c941dbd0f76972689280ad654068b2bfca97d682185d4;
    stim[11] = 279'h6d6f9003478fbe679970a5be08615d7859e13892d83b11ebac1200a86dc82052b9cbda;
    stim[12] = 279'h67b44fafea4741889a0742cbb53e72aa40d15307e9f0def738f2085e2e96fe498cb4e1;
    stim[13] = 279'h6e04c90ed73f603227cf62df2f94cc851aa4610f2e81be6cbe0870232b5b6e992d37fb;
    stim[14] = 279'h508d56162814bf8d874dad52f63b1662c129080241740c27b731040feff0826db2466f;
    stim[15] = 279'h5d47b823ee20e5e9c7ad334538030c26975cc9e90375345ddd4769320f4b26a0b808ba;
    stim[16] = 279'h5a404cc540797079337a7eae73bb5d1b122edb3d4a46cad1591a41f8f3a6923cbe6156;
    stim[17] = 279'h604ed27405a07a19c2bf61b00d61fad733ad0031f3489203104e4f758fc7b2ba9946a0;
    stim[18] = 279'h50d1d82ffd6589e10d3c6bbad324542fd8e8002f1d3ff5b70f936870adccc7347342c2;
    stim[19] = 279'h61856c0e7c431b9532d7a08a03b19e29b6595198e5a2060dedd85f381283e0f619abcc;
    stim[20] = 279'h61168341f748a36593a90cfa69ca50199deb90397bbc3094d0e2113767d0af603602cd;
    stim[21] = 279'h5ca387e18b3071075c9119d782f8751ba094244e9446de02d2c3538fe6e13e19890bc1;
    stim[22] = 279'h7b7c1dbc57a2d309d47f97e144fbce6a117d26ba7821050383213249d51700ec44e6ed;
    stim[23] = 279'h7c9a15941af8fd9d0e2fa5b832875ea0b55d032c0b692eb0b95619ff779ee089b11d0a;
    stim[24] = 279'h46125829c75e193e9bf32af5b5a5f189ddb408072115910118838a1152659d862af9fb;
    stim[25] = 279'h73fa3ec7030c71047cc0b058dc904f97e9e839c16a3a8f3f7875a6512985341d2abf5b;
    stim[26] = 279'h36df259d1e6a0d420d991fb39bc896693de863238f79d9dc3c626f22d8eb5768ae8999;
    stim[27] = 279'h7ee65452ef2f00b41059242db54359b33967049794edab07de96cc5b13d7223de85136;
    stim[28] = 279'h5f2b81bd575067eb6b0b6d2fa9f6bd09438f8d5d3f0f07859813485a217b568b4663ee;
    stim[29] = 279'h4787d7b345b4bd6d2bd6b781113b3be960661a2a51737a2c7e49fe2954f4d3f9bf581f;
    stim[30] = 279'h7b37eebc6a64e1f2f7e3859eb26abc5181f7233e4f648a8538b354c42592dc81c5ea88;
    stim[31] = 279'h7a31dcfc7e6856e9475629dd0496d825a792ca1a8f5eccd3131b5fb64bbff11d715466;
    stim[32] = 279'h5dc5088af2a4d487f33daabc14a51f7d4152786b0f4628a254743126ec1f812b954bb7;
    stim[33] = 279'h4d0350d61dfc873425895242410f7a9429947c1708bf489f322631fb090d88f31f500f;
    stim[34] = 279'h6939554c233ae2d60db548c41bc0f47164f804b5b2b4a2299c64ff17f85ced9ddd499b;
    stim[35] = 279'h5d0945c3e9f795b6257a1c18dbbbebf9f14d8e99a9eb3861e914e05564f4bcd322f500;
    stim[36] = 279'h4991bfd967c0c3615640260c8a14eaf1cdd830c77405d63cd56ccdc1188c986e7b9c0c;
    stim[37] = 279'h5eca055daf4b1577c067b6d73a3dd1285b3e6a769824e9ca23124fa66453b5900ef482;
    stim[38] = 279'h70514cfa96b340c1578aabd8bb20fcfe1b2b7bf697f8c52df2887bcdf033afba6d045e;
    stim[39] = 279'h452f6a549e78b4632b18144ff54300cf7673a2869cf623731dba5bb77ce5a4fb2b1eb8;
    stim[40] = 279'h6c1954f2a59381073578d007694b92a3d37a04e4364069b72ed24c9550ae30752724a8;
    stim[41] = 279'h600b72aad4f6d15a232c4c0bd2080273dfec09a85b7e40d444a1051883d162d4110dc9;
    stim[42] = 279'h4fd5efd784f11020864a417a10a0fa54040c63a17a0c62fd4c05f4686a859a8e4e9edf;
    stim[43] = 279'h76652ef0905af7fca00ae53d98a3232f3d8154835878ad25178e2323e709b3634734a5;
    stim[44] = 279'h7370d93c06bacf302cac6572da3dd5b8f7a9100f982761d00324402d42f0fc6fb75347;
    stim[45] = 279'h6506f8d472a52e914d3bd4da0cd9b47ce2c7cbca3790fe3c019cfc6f3c7e39093a89af;
    stim[46] = 279'h444c562f7ab9b8382a5658660112f5e18b86223246b8dd7ceb4c15c0b018a8ce5c72e6;
    stim[47] = 279'h63eb4d53d5da0427933e7ad27f3dd46d7f1ecc564212eb280a4c7ea9273b9e7ceab533;
    stim[48] = 279'h6212071bd295535dad826e93146844883602e3a5110bdcccebbf4f068a28e50a0fdc00;
    stim[49] = 279'h7de41540cb1634bb0d0c88ea673a9b759670b9226aa762fd29678c03f6eefd5ab3676e;
    stim[50] = 279'h72fad023280e8683cc5df30033c936ed13fc5e3cf3b8eddf26ca57fa33c27d6da7708c;
    stim[51] = 279'h4171ca1fff04630d2693600c96f90e76920ee924cdd62996760fc514379d036957a033;
    stim[52] = 279'h5cf4acce3818cde4e4af7979490c1dae1c2a7b63e1b7a20b0e0cbc679c5a2f499e9528;
    stim[53] = 279'h5e2310a04b0a4072e2d02cbec22b09fe9ef4eeee6b150c1c0e7cab5e4548645186116a;
    stim[54] = 279'h52e553c337bada5e3802bbceecbf61017aafcf51cb3af7c0e86d81912748d0a7ba587f;
    stim[55] = 279'h632a5fa99ae3a3d3aa0d66bfde8282be760559088946e96e06280ea74d67c488b12016;
    stim[56] = 279'h6c97f173194007df7fa730f2069829257c837a2d9c3c8db0afa14e08207a63fbbc1a00;
    stim[57] = 279'h7f55ff3cf37e3c26ae995554c3c0bc750884a266673563b0f403ccc506fff95035ea49;
    stim[58] = 279'h4447e0f58442f2a879f19d3c1226fa4153c40fa6faaee2e2815a4b9410a95d949edc24;
    stim[59] = 279'h5613e182692eb4178ac3863bda863661fa713587df8ad76f8260e806573602a0972328;
    stim[60] = 279'h4b0491961f7c9ae5f68cb96e346600d06d9b7d9647de002badd33f7886bf0b9a1b8efd;
    stim[61] = 279'h4e39a659acc17f85cfa6f4ab75107006de80d4a442bd821bae76a7de30a09fae9a92da;
    stim[62] = 279'h73ac54e0dc928d1980fbbd2e50213c00ea811e557d5739033b10dd89cd0b3bb1264a52;
    stim[63] = 279'h5fec1999d63e546f44dcb570682f4a06444c6040bb009ceb4eb3731967853c56c8f7e6;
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
      expv[0] = 168'hd800000003608d25204c325b609864b6c5edd966f0;
      expv[1] = 168'hd00000000299e5a2d808637a4410c6f48bcf2b9818;
      expv[2] = 168'hc455a9e3a03cb75fde363f1d046c7e3a09ed5e293c;
      expv[3] = 168'hcd02488e71c9db81ca36247e3b4092239c93ec5330;
      expv[4] = 168'h40000000005d80452fd77419bfaee83378455abd88;
      expv[5] = 168'hc000000000e34500a1a5f4814b3df36d8e760fd914;
      expv[6] = 168'hdedc570bc2673011c3db8ae17bb715c2f1f6d812cc;
      expv[7] = 168'h5475a602423a577d991d6980923ad30122f0dfcc44;
      expv[8] = 168'h06a5667830000000033bb9de8da9599e0ca0c07eb7;
      expv[9] = 168'hc114286ba233f9645422850d754f8accd28e0f77d6;
      expv[10] = 168'hcff7b75101a0861751fef6ea232bfca97edb1866bc;
      expv[11] = 168'h45436e41014ae72f6b7b6808c6f6d0118920336620;
      expv[12] = 168'h4bbc5d2df12632d386ef174b7dde2e96fc5b575f5c;
      expv[13] = 168'h009921dae000000002214a07f40000000242f644a1;
      expv[14] = 168'hc07f7f8411b6c919bee2ea3125c5d462488c3b5b70;
      expv[15] = 168'h08f7047dc00000000344f06dac0000000303f6bcf5;
      expv[16] = 168'hc65f6f39b0f2f98558cbede735f8f3a6935dbc9858;
      expv[17] = 168'hd2445042b2ea651a82488a0857758fc7b215c8740c;
      expv[18] = 168'h0a3b05ffa000000003627277832c4f086a0bfeaabd;
      expv[19] = 168'hd9d02507c3d866af32740941f0e81283e093eb3b9c;
      expv[20] = 168'hc50727880180d80b34a0e4f10141c9e20335d14078;
      expv[21] = 168'h0470fc3160000000029fc7473c0000000098ef3235;
      expv[22] = 168'hcd9a91bab3b1139bb5b352375649d51703b664b560;
      expv[23] = 168'hcf6aef3dc226c4742bdabbcf71ff779ee370458e7c;
      expv[24] = 168'h024b0538e000000003838b43140000012591c7f931;
      expv[25] = 168'h0f47d8e06000000000357e5bfc000000010fff0c65;
      expv[26] = 168'h0be4b3a3c0000000024996f95c000000021b61cd99;
      expv[27] = 168'hdffffffff0f7a144d94f8216945b13d721c7de0ee8;
      expv[28] = 168'hc16885ed50d5d3f0f22d10bda85a217b5422a38ed4;
      expv[29] = 168'hc000000013e6fd607c5d381b662954f4d11f36a714;
      expv[30] = 168'hc6212c96e20717aa21215dae40c42592dce41f0340;
      expv[31] = 168'h576c977fe075c55199db25dffbb64bbff2d0202ac0;
      expv[32] = 168'h4a4dd83f00ae552ede93760fc126ec1f822ca3955c;
      expv[33] = 168'h006a1ac3b000000000364d0fc0000000058ccd66ab;
      expv[34] = 168'h072aa9846000000003a1c111840000000363d35809;
      expv[35] = 168'hd15593d2f34c8bd4022ab27a5c5564f4bf60812ccc;
      expv[36] = 168'h0237fb2cf0000000029419d5ec00000001510fe57d;
      expv[37] = 168'hcea8030b52403bd209d500616ba66453b6587ff950;
      expv[38] = 168'hcfe4620b12e9b41179fc8c4163f91882c2ba8d6d60;
      expv[39] = 168'h4f30c79ac3ecac7ae1e618f35bcc31e6b1b151f6b8;
      expv[40] = 168'hc4aa857191d49c92a2c3ecbbe587d977c8462ab3c8;
      expv[41] = 168'h016e555a9000000000122027bc0000000344e7fb1d;
      expv[42] = 168'h0abdfaf0900000000326fdb7f6af7ebc26b3bce14b;
      expv[43] = 168'h5f8f9c26c18d1cd297f1f384dbe3e709b2e086cd60;
      expv[44] = 168'hc16a1787f1bedd4d1e5bdefeb0b7bdfd62a3b2bd18;
      expv[45] = 168'hc4bcf1f8e024ea26bc979e3f1c6f3c7e3958956ef8;
      expv[46] = 168'hcd02c062a33971cb99a0580c55c0b018aa94e478c8;
      expv[47] = 168'hd5524e7731f3aad4cd54939dcea9273b9fc4f3ffe0;
      expv[48] = 168'h4c1a28a390283f700183451473068a28e6ab31b4a4;
      expv[49] = 168'h0c82a8196000000003d24fdec0000000007245ffd5;
      expv[50] = 168'h0f5a046500000000004ab537a000000002729ed479;
      expv[51] = 168'hc450de7401a55e80cc8a1bce8114379d00c6e8328c;
      expv[52] = 168'hc25430d851267a54a04a861b08950c3613b9727650;
      expv[53] = 168'h0462140960000000016a88996c00000003b36bd60d;
      expv[54] = 168'hcba0884d729ee961fd741109ad912748d021cd0670;
      expv[55] = 168'hc2a0359f1222c480585406b3e2a74d67c4fe97e548;
      expv[56] = 168'h482081e983eef0680104103d3208207a63f5a17830;
      expv[57] = 168'h0abfe79e6000000002a1db1d0c00000001a11c9cc5;
      expv[58] = 168'h08fc1eb08000000000569cefefffffc7e18977d65d;
      expv[59] = 168'h4032b9b012825c8ca3f7cc1673ef982ce09bc9dd4e;
      expv[60] = 168'hd6f10d7e12686e3bf5bc435f877886bf0b2ba3ea1c;
      expv[61] = 168'h0734cb359000000003c1369ee800000003764b2539;
      expv[62] = 168'h4627342ce2c4992948c4e6859d89cd0b39cf92f3a8;
      expv[63] = 168'h0d83333ac000000001537048d400000000bff76ac5;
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
