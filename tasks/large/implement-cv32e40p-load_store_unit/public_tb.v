// Public tests: 64 cycles with the expected outputs written in. Generated; do not edit.
// Run: iverilog -g2012 -s tb -o sim public_tb.v <your .v files> && vvp sim
// Prints PASS N/N cycles, or MISMATCH lines (inputs/expected/got, packed in interface order) and FAIL.
// One stimulus word per cycle (inputs packed MSB-first, interface order); one expected word per cycle
// (outputs packed MSB-first). 'x' digits in expected.hex are don't care.
`timescale 1ns/1ps
module tb;
  localparam N = 64;
  localparam IW = 150;
  localparam OW = 114;
  reg [IW-1:0] stim [0:N-1];
  reg [OW-1:0] expv [0:N-1];
  reg [OW-1:0] act [0:N-1];
  reg [IW-1:0] in_vec;
  wire [OW-1:0] out_vec;
  reg clk;
  reg [8*1024-1:0] stim_file, exp_file, act_file;
  integer c, b, fd, mismatches, shown, bad;

  cv32e40p_load_store_unit dut (
    .clk(clk),
    .rst_n(in_vec[149:149]),
    .data_gnt_i(in_vec[148:148]),
    .data_rvalid_i(in_vec[147:147]),
    .data_err_i(in_vec[146:146]),
    .data_err_pmp_i(in_vec[145:145]),
    .data_rdata_i(in_vec[144:113]),
    .data_we_ex_i(in_vec[112:112]),
    .data_type_ex_i(in_vec[111:110]),
    .data_wdata_ex_i(in_vec[109:78]),
    .data_reg_offset_ex_i(in_vec[77:76]),
    .data_load_event_ex_i(in_vec[75:75]),
    .data_sign_ext_ex_i(in_vec[74:73]),
    .data_req_ex_i(in_vec[72:72]),
    .operand_a_ex_i(in_vec[71:40]),
    .operand_b_ex_i(in_vec[39:8]),
    .addr_useincr_ex_i(in_vec[7:7]),
    .data_misaligned_ex_i(in_vec[6:6]),
    .data_atop_ex_i(in_vec[5:0]),
    .data_req_o(out_vec[113:113]),
    .data_addr_o(out_vec[112:81]),
    .data_we_o(out_vec[80:80]),
    .data_be_o(out_vec[79:76]),
    .data_wdata_o(out_vec[75:44]),
    .data_rdata_ex_o(out_vec[43:12]),
    .data_misaligned_o(out_vec[11:11]),
    .data_atop_o(out_vec[10:5]),
    .p_elw_start_o(out_vec[4:4]),
    .p_elw_finish_o(out_vec[3:3]),
    .lsu_ready_ex_o(out_vec[2:2]),
    .lsu_ready_wb_o(out_vec[1:1]),
    .busy_o(out_vec[0:0])
  );

  task sample;
    begin
      act[c] = out_vec;
    end
  endtask

  initial begin
    clk = 1'b0;
    in_vec = {IW{1'b0}};
    stim[0] = 150'h0f7cc72fc8e5b1264b3da5b0135b0f1e994cdf;
    stim[1] = 150'h0d1f8fa50e35869aba6a9ffb46ba6c68c9ec94;
    stim[2] = 150'h2f2bf19d4361fde80d0c176af26d49df4d6c0a;
    stim[3] = 150'h385f5ce900dfd06859c6f030ea3d45f9c67bdb;
    stim[4] = 150'h3a99690d70f7b2b483de1a5129c79d760ffb2b;
    stim[5] = 150'h2455e0b98914cbb658bc76891042599ca23f21;
    stim[6] = 150'h28bd4625fabff904cc03b46987631906045d3a;
    stim[7] = 150'h2e6a371d895f9e14c0086bef38b276a5d38546;
    stim[8] = 150'h3f5d193241bdf128b1eb352eb0f13fac365d23;
    stim[9] = 150'h23dd0aa297dba6513fa54eda0761d0451617ee;
    stim[10] = 150'h29608a9983a5d4b22f44decfdce2ba3d5f9ae4;
    stim[11] = 150'h380095905d3e424bbd787793dcaada2b5c0ef8;
    stim[12] = 150'h32099d4296c1fa972f806689fc9e1931b50b8b;
    stim[13] = 150'h3f440dec362e35d6c6a96d67d435a25c585f97;
    stim[14] = 150'h34e31931d1b38200cf6f0c7415e4ef3f328bb6;
    stim[15] = 150'h3868573aa587c0476af566c727b0504b16f2d5;
    stim[16] = 150'h214c9bdecc4873ffcca785e35c433d5092220b;
    stim[17] = 150'h24e2400c85ec8bab937458edd8964ee9ab8602;
    stim[18] = 150'h23eb4f844734db66f24a4d48273a1d9598c64c;
    stim[19] = 150'h2387ca43bf6a2b106f1a03f747a7463334b612;
    stim[20] = 150'h2e3f0987fdbe4c1effc84743fcbde3bbe20b86;
    stim[21] = 150'h2d8b391eac4b91ebd1430dc565574a71a5d0f7;
    stim[22] = 150'h3b0d19bc1725537cf4bf158f3cca843a84b506;
    stim[23] = 150'h3703a838d5956b949db01fef4b73a887c38edd;
    stim[24] = 150'h3c21d6ac45d018038c5a3246cc060df31f9515;
    stim[25] = 150'h2b4892a79d9a65d372e82bbf095c2a515cf928;
    stim[26] = 150'h229b2ebcc179101c5de0fa26086cf3af649fb4;
    stim[27] = 150'h24b91679355861ba3ec6a28f017bae274053bf;
    stim[28] = 150'h3408ff3ed1bd32010d1b10ab1c6e36b21ea8c3;
    stim[29] = 150'h356cabccfc327d5ae5beccae4013adfde691a5;
    stim[30] = 150'h29f9bdc1a77304a2504aa786e2c174edee16c2;
    stim[31] = 150'h365694d8de16c8c6b47d6fbe9530f9cfdb087c;
    stim[32] = 150'h284677fc3f126ac3acdde25bf6dd4f1de50e16;
    stim[33] = 150'h3da09f086db95285a85364e1063ec110a82906;
    stim[34] = 150'h368f57a496602bd343b4bdcfa63166f432f69f;
    stim[35] = 150'h390b3d01bed116dfc92edd1f7844c294d50de9;
    stim[36] = 150'h2e10f47a5d942d9be6a77118ff50da39cd6fb6;
    stim[37] = 150'h3d8cdaeb3af9818e6fda6e8120a50b9eebed51;
    stim[38] = 150'h39cf3f3723ea483af10f5c6853b409f7b03a00;
    stim[39] = 150'h39cb9c48f4abf3a5417a4861dedc5cf4dbc660;
    stim[40] = 150'h2831942b23a4a4be4ff591e681748946aed639;
    stim[41] = 150'h38191fb55a596157993e73784f48148a5faa80;
    stim[42] = 150'h28889384283ddbad9c5448f44411e068fef8b6;
    stim[43] = 150'h2935f7e5245c75ba755307e4ab8f4f8554a57f;
    stim[44] = 150'h3b77288b05ad139d1d94f1ecb1f00df195ad4a;
    stim[45] = 150'h36357807987b4684cfe01852a3828148b46dbc;
    stim[46] = 150'h3289549449d6bfb1e930196d2c4a4534b5b047;
    stim[47] = 150'h26b3a9ea9452fd1b6a2bd7fa2e2f20855caaa4;
    stim[48] = 150'h2f86ca2bd4747422a94238a2076c24a06e47ed;
    stim[49] = 150'h365f1c75d275a6d834051a6c804e6b41eb64fd;
    stim[50] = 150'h277c7c7b2e8d7836b0bd6a0d04918848f0713d;
    stim[51] = 150'h23da1ce85937055046641f5038138b68922059;
    stim[52] = 150'h2561d299b38b24ce89c19d81a66d5ba9a528de;
    stim[53] = 150'h3f3f8af07a034b6dadcdd5823fa891e8e704a7;
    stim[54] = 150'h2d2a011439cff86fc1e9038b91bb02b8278c3a;
    stim[55] = 150'h3398456529757cca1216c82d09baf2b00ecb13;
    stim[56] = 150'h2e887846c1decc0b03d1bb818e8e1f83741597;
    stim[57] = 150'h24606ee48f1b78b8150541aadd8bb400436c4b;
    stim[58] = 150'h2164ed9bd52dfeddf8dc6997ee02f609149ac7;
    stim[59] = 150'h301b0bf6da5542f958f748a40133860ee2e9a3;
    stim[60] = 150'h2782b699801c0e5a28171ea14195224dfa0d0a;
    stim[61] = 150'h2607e15550caa686d8f68fab3dc8ca4b7a3908;
    stim[62] = 150'h333e18c22da458784c04abfca5eb9b80059c71;
    stim[63] = 150'h2aa2d6c87ff67cbe1637396cbda6cf08ba5abb;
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
      expv[0] = 114'h3699d5948896c4992cbe6397e43f3;
      expv[1] = 114'h018c8214ccd61a6ae98fc7d287286;
      expv[2] = 114'h02ed5e4db6f7a0348795f8cea1146;
      expv[3] = 114'h06c55617017f41a1672fae7480367;
      expv[4] = 114'h034a2538e8d20fdeca4cb486b8567;
      expv[5] = 114'h0ed122085c62532ed94cb486b8425;
      expv[6] = 114'h368d30ec6830ffe4135ea312fd743;
      expv[7] = 114'h0d7de7161153007e78351b8ec40c6;
      expv[8] = 114'h06a5d61e32c7f7c4a2ae8c9920467;
      expv[9] = 114'h03e3e3af1144fe6e99ae8c99205c1;
      expv[10] = 114'h1321a78f919752c8bd0000004c487;
      expv[11] = 114'h0a37e71710092ef5f9ffffffc8707;
      expv[12] = 114'h0ff7763522ea5cbe07ae8c9920166;
      expv[13] = 114'h21f885928f5b1ab8d7fffffff62ff;
      expv[14] = 114'h3f76690df808033dceae8c99206d7;
      expv[15] = 114'h36e247d414ab1f011d000000342a7;
      expv[16] = 114'h30bc6b8868cfff3221ae8c9920961;
      expv[17] = 114'h0b1dbb12d44db22eaeae8c9920045;
      expv[18] = 114'h09a904e7139bc9d36dae8c9920185;
      expv[19] = 114'h007ee8f4f841bca8acae8c9920245;
      expv[20] = 114'h055ffbd911f9307bffffffff840c7;
      expv[21] = 114'h2b06e16481452e47afffffff9c6e3;
      expv[22] = 114'h02b1e7995cd2954df3ffffff8c8c7;
      expv[23] = 114'h190ee1e012527655aeae8c99203a5;
      expv[24] = 114'h0648d980d4600e31405622ae8c2af;
      expv[25] = 114'h0577e12b914dcb699753ceae8c50f;
      expv[26] = 114'h1dbaada178407177e4ae8c9920686;
      expv[27] = 114'h0a16c839dce8fb6186ae8c99207e6;
      expv[28] = 114'h28eba76294c80434f4ae8c9920077;
      expv[29] = 114'h0f5584d48ff56b96c9ae8c99204a5;
      expv[30] = 114'h038e9a1a9141cc1289ffffffde047;
      expv[31] = 114'h2df7d2a600231ad15bae8c9920797;
      expv[32] = 114'h3c4b7edbbe49ab0eb3233bfe1fadb;
      expv[33] = 114'h2c9c20c7d44a16a1e5d04f84360cf;
      expv[34] = 114'h04987b24e880af4d0ed04f84363e6;
      expv[35] = 114'h13f689aa0224445b7fffffff9e526;
      expv[36] = 114'h096a5997f8b66f9a500000007a6c7;
      expv[37] = 114'h0dd0241482e60639bfffffffc6227;
      expv[38] = 114'h2b8d0a7691a920ebc4ffffffe7017;
      expv[39] = 114'h090c3bdb81ce9505af0000007a407;
      expv[40] = 114'h323cd02e9192f93f92ffffff9172b;
      expv[41] = 114'h110055de4c6465855effffffad00f;
      expv[42] = 114'h052ba8612ef76eb671000000146cf;
      expv[43] = 114'h20fc957181e9d571d6ffffff927e3;
      expv[44] = 114'h1e3d963e1176b44e74ffffff82146;
      expv[45] = 114'h13336afde81a133fedd04f8436785;
      expv[46] = 114'h032da58914a45afec7d04f84360e5;
      expv[47] = 114'h1f0ff15b26a84bf46dd04f8436481;
      expv[48] = 114'h0ba84eb601a5d1d08affffffea5a7;
      expv[49] = 114'h10b5cd760160d0d69bd04f84367a1;
      expv[50] = 114'h0d41a09222dac235e0d04f84367a1;
      expv[51] = 114'h03ea070217154119dcd04f8436325;
      expv[52] = 114'h1f25697292933a272cd04f84363c1;
      expv[53] = 114'h0ced64d58f0d2db6b70000003d4ef;
      expv[54] = 114'h2071723778e1bf073f95008a1c75b;
      expv[55] = 114'h1905a1375cf32848d595008a1c266;
      expv[56] = 114'h3b60a054782c0f7b30443c23602eb;
      expv[57] = 114'h08355bb117546de2e0443c2360161;
      expv[58] = 114'h0bf4205390e3b7fb77443c23600e5;
      expv[59] = 114'h19d65c83830be56355443c2360461;
      expv[60] = 114'h03d42832ae703968a0443c2360941;
      expv[61] = 114'h11f567b9019a1b632a443c2360105;
      expv[62] = 114'h157f94bd18309161e1443c2360625;
      expv[63] = 114'h010eaf0011f2f858d9516b643f76f;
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
